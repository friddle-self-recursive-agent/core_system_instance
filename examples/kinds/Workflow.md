# Workflow 示例（最小合法实例）

来源：scheme.yaml `kind: Workflow` 注册项（内置 builtinSet：core-system-developer-loop / default-task）。

```yaml
apiVersion: core/v1
kind: Workflow
metadata:
  name: default-task
  scope: global
spec:
  enabled: false                          # 内置主干出厂默认不启动
  immutableNodes: false                   # 节点拓扑可改（draft→apply）
  undeletable: true                       # 内置 workflow 恒 true
  services: {involved: [workservice/gitlab], mode: observe}
  llm: {provider: provider/openai-default, tier: standard}
  triggers:
    events: {types: [ExternalChanged], minLevel: warn}
    timer: {enabled: true, interval: 10m}
  connector: connector-ops/gitlab-issue-ops   # 缺省同名 ConnectorOps
  phases:                                  # 线性主线；Failed/Paused 属侧轨态禁放末尾
    - {name: listen, unit: connectops, op: issue.list}
    - {name: judge, unit: agent, modelTier: high}
    - {name: fix, unit: workflow}
    - {name: verify, unit: agent}
  transitions:
    - {from: judge, on: worth_fixing, to: fix}
    - {from: judge, on: ignore, to: verify}
  approval: {mode: human}
  brakes: {cooldown: 2m, maxMutationsPerTick: 10}   # 可收紧不可关闭
  circuitBreaker: {maxConsecutiveFailures: 3, action: escalate}
  regression: {statusWriteback: true, bugDocPolicy: invalidate, targetPhaseOnConverge: InSync}
```

## 反例

```yaml
# ✗ phases 末尾放 Paused/Failed——侧轨态禁止放在线性 phases 末尾
# ✗ brakes.cooldown 设 0——强制默认可收紧不可关闭
# ✗ 把 run.history 写进 transitions——迁移表=静态 FSM 规则，严禁混运行期轨迹
```
