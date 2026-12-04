# Runtime — 飞书通知接线（workflow → connectops-feishu，cli 模式）

> 状态：已落地（2026-12-04）。代码=core_system_workservice `connectors/feishu` + `cmd/lark-cli`；
> 声明面=`Provider/global/feishu`、`ConnectorOps/stand-user-system/connectops-feishu`、
> `Notification/global/workflow-im`、`User/global/<user>.spec.feishuAccountId`。

## 1. 链路

```
Event（ApprovalNeeded / Escalate / NeedsHuman / HeartbeatLost / SessionStalled…）
  → scheme dispatch route=notification/*
  → 通知门链（minLevel → 相位终态门 → dedup.window）
  → DeliveryLog 受理（status=accepted，GET /v1/notifications/deliveries 可见）
  → cored --outbound-exec（exec 出站桥；信封 connectors.OutboundEnvelope 走 stdin）
  → lark-cli outbound --envelope
      → 凭据引用解析（secret:feishu/app-id|app-secret，部署侧秘密库）
      → 接收方解析（部署侧 env / User.spec.feishuAccountId / 通讯录）
      → POST /open-apis/im/v1/messages
  → 送达投影就地翻转 status=sent（失败=failed + 有界错误摘要）
```

要点：

- **同一实现两个通道**（connector.md 规则 11）：`connectops-feishu` 声明 `mode: cli`，
  cli 通道调用本机 `lark-cli`；同一 op 语义的 http 通道由 `connectors/feishu` 进程内直连
  飞书 OpenAPI（部署侧无本机 CLI 时切 `mode: http` 即可，零代码改动）。
- **出站桥与连接器同源**：`lark-cli outbound --envelope` 与 `lark-cli <op> --payload-file -`
  共用同一凭据/发送实现；通知出站不是另一套旁路。
- **声明/运行时分离**（provider.md 规则 2/6）：app_id/app_secret 只以 `secret:feishu/*`
  引用出现在对象面；真实值只存部署侧秘密库（`--secrets-db` / `env:CORE_SECRETS_DB`）。
  接收方 open_id 不进公开仓：只存部署侧 env 或 User 对象绑定字段。
- **推送白名单**（2026-12-04 03:57 用户令「默认不推送 event」）：cored 送达面默认白名单为空=
  任何事件都不外发。要让 workflow 人注意事件真正走飞书，部署侧须显式设
  `CORE_SYSTEM_NOTIFY_PUSH_EVENTS=ApprovalNeeded,NeedsHuman,Escalate,HeartbeatLost,SessionStalled`
  （与 `Notification/global/workflow-im.spec.on.events` 对齐）。未配置=链路在位但按用户令
  不打扰（这是缺省，不是断链）；出站桥/连接器本身仍可用 `notify-send`/`outbound` 直接验证。

## 2. ConnectorOps op 集

| op | 语义 | 关键返回 |
|---|---|---|
| `contact-resolve` | email/mobile/name/userId → 飞书账号 | `{openId, userId, unionId, name, mobile…}` |
| `notify-send` | 文本消息直达（`to` 显式优先；缺省 `config.defaultTo`） | `{messageId, receiveIdType, receiveId, at}` |
| `user-bind` | 解析账号并写回 `User.spec.feishuAccountId/feishuAccountType`（走既有 Apply 管线） | `{user, feishuAccountId, feishuAccountType, resourceVersion, action}` |

`user-bind` 不直接写库：读对象原文 → 改 spec 两字段 → `POST /v1/apply`（权限/乐观锁/事件留痕
全部由 cored 写面裁决）。写面归因键由调用方给 `fieldManager`（任务落地= `task:<scope>/<name>`）。

## 3. 部署装配（占位符）

| 项 | 声明面 | 部署侧运行时 |
|---|---|---|
| 应用凭据 | `secret:feishu/app-id`、`secret:feishu/app-secret` | 秘密库 `<部署侧秘密库路径>`（0600） |
| 秘密库定位 | `ConnectorOps.spec.config.secretsDb: env:CORE_SECRETS_DB` | `CORE_SECRETS_DB=<部署侧秘密库路径>` |
| cli 可执行 | `config.binary: lark-cli` + `requires: {type: cli, name: lark-cli}` | `lark-cli` 安装进 PATH（`<部署根目录>/bin` 构建产物） |
| 通知接收方 | `config.defaultTo: env:FEISHU_NOTIFY_TO` | `FEISHU_NOTIFY_TO=<飞书 open_id>`、`FEISHU_NOTIFY_TO_TYPE=open_id` |
| 出站桥 | `start-cored.sh --outbound-exec "…/lark-cli outbound --envelope"` | 同左（部署侧启动脚本；cored 不 import 连接器仓） |
| user-bind 入口 | `config.coredUrl` / payload | `CORE_SYSTEM_CORED=http://127.0.0.1:<cored 端口>` |

`ConnectorOps.spec.config` 由 cored 启动装配 `applyConnectorConfigs` 注入注册实例；cli 子进程
从 op payload 收到同一份声明值（凭据引用/秘密库/缺省接收方），不需要另读对象。

## 4. 验收证据（2026-12-04）

| 判据 | 结果 | 证据 |
|---|---|---|
| 飞书凭据可用 | ✅ | tenant token `code=0`；目录解析到 `User` 的飞书 open_id |
| `lark-cli` ops 信封真实投递 | ✅ | `notify-send` 返回 `messageId=om_x100b7e12d14aed0cb08ec4ac9509dc9`（2026-12-04T07:21Z，cored connectops 调试面；飞书侧收到） |
| `lark-cli outbound` 信封真实投递 | ✅ | 出站信封 → `messageId=om_x100b7e12ed2e9cb8cf6777437addf58`（2026-12-04T07:22Z；飞书侧收到） |
| ConnectorOps cli 通道（cored 调试面） | ✅ | `POST /v1/connectops/connectops-feishu/contact-resolve`、`/notify-send` 均返回真实结果 |
| 生产通知端到端 | ✅ | 注入 `ApprovalNeeded` → 送达投影 `delivery=936 status=sent attempts=1`（`GET /v1/notifications/deliveries`），飞书侧收到（产生于推送白名单缺省放开前；当前默认不推送，按 §1 显式配置后同链路可用） |
| 单元/构建 | ✅ | `go build ./...`、`go vet`、`go test ./connectors/feishu` 通过；全仓测试仅 2 例既有失败（`TestI36InboxDigestLocale`/`TestInboxPendingRowsInItems`，父提交同败） |

## 5. 边界与余量

- **归属（R-ENG-3 本次豁免）**：驱动与 `lark-cli` 随 `core_system_workservice` 打包（builtin
  最小驱动），未拆独立 `connectops-feishu` 仓——本次任务范围限定 workservice + instance，
  且 cli 传输面需与 cored 同编译批次演进；独立仓迁移列为后续（届时本包只留契约适配）。
- Notification 对象当前是**声明面**：引擎的送达路由以 scheme dispatch `notification/*` 为准；
  Notification 的 `on/route` 尚未被引擎逐实例解析（declared-deferred，与既有实现同口径）。
- 单接收方（部署侧 env）/ 单通道；重试、降级、静默窗口仍按 notification.md declared-deferred。
- 群聊接收方（`chat_id`）与卡片/深链模板未接；当前只发文本。
- 审批「绑定到具体用户」与无绑定显式失败属独立任务 `req-approval-bind-user-feishu`；本接线
  只提供 `user-bind` op 与发送通道。
