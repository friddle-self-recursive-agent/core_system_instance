---
name: usage-plugin
docType: ImplDoc
scope: global
trace:
  implements:
    - {doc: "core_design:systems/devops/docs/usage-plugin.md"}
---
# 运行时落地 — devops usage 追踪 plugin（magpie session 统计深链）

> 设计依据：core_design `systems/devops/docs/usage-plugin.md`（devops 小 plugin，可开关，缺省关）。本篇=机读落地口径与声明终稿。

## 1. ConnectorOps 声明终稿（connectops-magpie）

> 模具=connectops-gh（R-ENG-3 小概念仓）；小概念仓 `connectops-magpie` 建仓（gh）后本 YAML 随迁至其 `objects/`，迁前此处=声明源。Apply 走 doc 通道，不发探测请求。

```yaml
# ConnectorOps connectops-magpie —— magpie 网关 session 统计只读挂载（devops usage plugin 专用）
apiVersion: core/v1
kind: ConnectorOps
metadata:
  name: connectops-magpie
  scope: global
spec:
  workservice: magpie
  workflow: builtin-devops-core          # 消费方=devops usage plugin（workflow 节点 session usage 深链）
  mode: http
  trustLevel: trusted                    # 只读统计，零外发内容（枚举=trusted|external——internal 不在枚举，Apply 实测拒绝）
  provider: openai-default               # 复用既有 Provider（baseUrl=magpie.tools.<yicoson-domain>）
  ops: [session-list, session-get, session-usage]
  config:
    baseUrl: https://magpie.tools.<yicoson-domain>
    tokenEnv: MAGPIE_GATEWAY_KEY         # 引用式取值，声明面零明文
```

op 语义：`session-list`（时间窗/agent 过滤列会话）、`session-get`（单会话详情：模型/轮次）、`session-usage`（token: prompt/completion/total + model + 耗时）。

## 2. 回填与消费链

1. developer 作业 session 落档（SessionClosed）时，若 Provider 回执携带网关 session 锚 → 引擎写 run `history[].usageRef`（=sessionId→magpie session id 映射）；
2. devops console：
   - developer 产物片=ServiceInstance 作业列表（程序名/issue/commit/状态）；
   - scope=all workflow 详情节点行 `history[].sessionId` 深链 `#/session/:id`（既有透链复用）；
   - usage 卡=plugin 开启时经 `connectops-magpie/session-usage` 渲染 token/model/耗时；`usageRef` 缺席=空态「usage 锚未回填」。

## 3. 开关实现

- 开关=`devops` ServiceDesc `pages[]: devops-usage`（`defaultOn: false`）：关=usage 卡不渲染 + connectops-magpie 不挂载 + 零 magpie 出网；产物片/节点 session 片（本系统自有数据）独立保留；
- 开=页面 `[开启 usage 追踪]` 一次 Apply（草稿→Apply 既有通道，fieldManager 留痕）。

## 4. 验收判据（机械）

| # | 判据 |
|---|---|
| V1 | plugin 关（缺省）：console 无 usage 卡；cored 出网日志零 `magpie.tools.<yicoson-domain>` 命中 |
| V2 | plugin 开：`#/wf/:name/r/:n` 节点行 sessionId 可点进会话视图；usage 卡渲染 token/model/耗时 |
| V3 | `usageRef` 缺席节点=空态文案，不伪造数值 |
| V4 | `connectops-magpie` Apply 过 scheme 准入（`checkCredentialSource` 绿）；ConnectorOps 详情运行面 tab 三 op 可读 |
| V5 | 全链零明文 secret；builtin-developer-system 契约零改动（git diff 佐证） |

## 5. 落地进度登记表（巡检，每 2h）

- **2026-12-01 02:00（+08）**：issue #202 已被 loop 吃进（run 586 fanout 子流程）；developer session 三段式实证=①contextPack 装配随载荷（run=586 degraded=false）②同会话多轮工具调用（1042 行）③session 收口 `[decision:done]` 带证据报告。**代码已落 origin/main**（批次 merge 99e4665）：`web/src/screens/devops-usage.js`+`devops-usage-status.js`+`web/test/devops-usage.test.mjs`（11 例锚 V1–V5）+`internal/usageplugin/{plugin,declaration}.go`+`internal/apiserver/routes_usage.go`；plugin 缺省 `enabled:false`（pages defaultOn:false 运行镜像）；commits c35c2a0/c670e72；V5=builtin 零 diff（4950c1a..HEAD systems/builtin/ 0 文件）。
- **缺口（如实）**：①connectops-magpie ConnectorOps 对象**尚未 Apply**（cored 对象清单无此名）——V4 开；②connectops-magpie 小概念仓 gh 建仓未确认（本机 github API 间歇超时，下轮复查）；③运行面 V1（零出网）/V2（usage 卡渲染）待 console 部署后实际验证；④批次收口闸 run 595 suspended AwaitingApproval（merge 批 #194–#204 人审门）——非本链路阻塞，但 #202 入 main 已随 99e4665 落地，闸语义待下轮核对。
- **2026-12-01 06:00（+08）**：①connectops-magpie 小概念仓 **gh 建仓完成**（github.com/friddle-self-recursive-agent/connectops-magpie，private）并 push 声明首轮 `efb4a7c`（objects/connectorops-connectops-magpie.yaml=runtime §1 逐字镜像 + README 纪律）；②运行面核 `enabled:false / schemeAdmission:green` 维持、ConnectorOps 对象本体在册仍缺席（待 Apply）；③run 595 人审门仍挂；④131 ghwatch 轮失败与 curl 直连可达并存（间歇性，继续观察）。V2 仍留实际开关核验。
- **2026-12-01 04:00（+08）**：cored 重启后 **usage 运行面已上线**：`GET /v1/usage/status`→`{enabled:false, defaultOn:false, schemeAdmission:green, ops:[session-list,session-get,session-usage], connector:connectops-magpie, provider:openai-default, tokenEnv:MAGPIE_GATEWAY_KEY, trustLevel:internal}`；`GET /v1/usage/session`（关）→`{state:off, reason:"usage 追踪未开启"}` 零出网——**V1 ✓、V3 ✓**；V4=声明准入 green+三 op 可读面 ✓（ConnectorOps 对象本体仍在册缺席，继续盯）；V2 留实际开关核验（巡检不代 toggle，遵守零请求约束）。**V5 ✓ 维持**。旁证：log 内 3 处 magpie 命中均为既有 approvaldiff LLM 通路（line 84-91），非 plugin。**环境缺口**：131 出网到 api.github.com 持续超时（ghwatch 连轮失败 0 发布）——新 issue 食入链路受阻；run 595 AwaitingApproval 人审门仍挂。
- **2026-12-01 08:00（+08）**：**V4 ✓ 收口**——巡检 doc apply 把 connectops-magpie ConnectorOps 对象 Apply 入库（POST /v1/apply，fieldManager=patrol-doc-apply，DocApplied evt rv=1，对象在册 1 命中）；过程修一处声明 bug=trustLevel `internal` 不在 scheme 枚举 [trusted|external]（声明面三处同步改 trusted：本篇 §1、connectops-magpie 仓 objects/、core_design usage-plugin 设计行——枚举口径以 scheme 为准）。**V1–V5 状态：V1 ✓ V2 待实际开关（用户一句话即开）V3 ✓ V4 ✓ V5 ✓**。剩余非判据尾巴：run 595 人审门已超时转 failed（批次闸等待超时，非本链路）；131 ghwatch 间歇超时未愈。
- **2026-12-01 10:00（+08）**：三尾巴状态：①V2 仍未获用户授权（维持 off，enabled:false）；②ghwatch 连轮失败累计 17——巡检诊断已排除网络/解析（同机 curl v4/v6 均 200、无 hosts 钉扎），指向 cored 进程内 connectops-gh invoke 执行面（131 无 gh CLI 时 cli 通道降级文案误导为 http 超时），**已提 issue #205** 驱动 loop 修；③run 595 维持 failed（批次闸等待超时，需人重新批）。usage 面无变化（off/green）。调试面 probe 记录：POST /v1/connectops/{name}/{op} 对 admin 角色也 fail-closed（call on ops 权限域未授 admin）——口径待对账，附 #205 一并看。
- **2026-12-01 12:00（+08）**：**②收口**——cored 再次重启（新二进制）后 ghwatch **自愈**：本轮发布 gh-issue:core_system_workservice:208，loop 恢复食入并已产出修复（origin/main：d6f336c fix(#208-A)、ced4dc2 fix(#208)；fanout runs 625–631 在跑，628 suspended Planning 活跃）。connectops-magpie 对象跨重启持久化在册 ✓；usage/status、usage/session 路由 200 存活 ✓。余：①V2 等用户授权；③run 595 failed 待人重批。
- **2026-12-01 14:00（+08）**：cored 又经数轮重启（runs 775–790 多例 "Failed terminated"=重启误伤在途 run，属部署/滚动更新伴生现象，另案观察）。usage 面稳态复核：enabled:false / admission:green / connectops-magpie 在册=1 ✓（启动窗口内短暂 0 命中属装载未完，非丢失）。ghwatch 维持发布态（0 新增失败）。余：①V2 等授权；③595 批次需人重批。
