# Runtime — 飞书通知接线（workflow → connectops-feishu，cli 模式）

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
- **推送白名单**：cored 送达面默认白名单为空=
  任何事件都不外发。要让 workflow 人注意事件真正走飞书，部署侧须显式设
  `CORE_SYSTEM_NOTIFY_PUSH_EVENTS=ApprovalNeeded,NeedsHuman,Escalate,HeartbeatLost,SessionStalled`
  （与 `Notification/global/workflow-im.spec.on.events` 对齐）。未配置=链路在位但按
  不打扰（这是缺省，不是断链）；出站桥/连接器本身仍可用 `notify-send`/`outbound` 直接验证。

## 2. ConnectorOps op 集

| op | 语义 | 关键返回 |
|---|---|---|
| `contact-resolve` | email/mobile/name/userId → 飞书账号 | `{openId, userId, unionId, name, mobile…}` |
| `notify-send` | 文本消息直达（`to` 显式优先；缺省 `config.defaultTo`） | `{messageId, receiveIdType, receiveId, at}` |
| `user-bind` | 解析账号并写回 `User.spec.feishuAccountId/feishuAccountType`（走既有 Apply 管线） | `{user, feishuAccountId, feishuAccountType, resourceVersion, action}` |

`user-bind` 不直接写库：读对象原文 → 改 spec 两字段 → `POST /v1/apply`（权限/乐观锁/事件留痕
全部由 cored 写面判定）。写面归因键由调用方给 `fieldManager`（任务落地= `task:<scope>/<name>`）。

## 验收条件

通过授权绑定解析收件人。先校验目的与内容，再按操作返回值判断投递结果。回执不得暴露密钥、真实收件人或部署参数。投递失败保留错误与幂等键，重试前核对是否已经送达。
## 验收条件

通过授权绑定解析收件人。先校验目的与内容，再按操作返回值判断投递结果。回执不得暴露密钥、真实收件人或部署参数。投递失败保留错误与幂等键，重试前核对是否已经送达。
