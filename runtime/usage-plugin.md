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
