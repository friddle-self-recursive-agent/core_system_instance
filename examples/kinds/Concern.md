# Concern 示例（最小合法实例）

来源：scheme.yaml `kind: Concern` 注册项（domains=[business]；只声明不执行）。

```yaml
apiVersion: core/v1
kind: Concern
metadata:
  name: issue-backlog-watch
  scope: business/bug-management
spec:
  target:                                 # 引用 WorkService.data 面，不复制
    system: bug-management
    entity: issue
    ref: ref/gitlab-issue-store
  watch:                                  # 只引用既有指标/事件
    metrics: [issueBacklog]
    events: [ExternalChanged]
  condition:
    op: gt
    limit: 50
    window: 1h
    consecutive: 3
    drift: false
  action:                                 # 闭合集 notify|draft-report|workflow|task
    - {kind: notify, target: role/issue-triage, mode: im}
    - {kind: workflow, target: workflow/issue-triage}
  gate: human                             # 高危必审缺省
  owner: agent/issue-triage-agent
  brakes: {cooldown: 2h, maxFiresPerWindow: 5}   # 复用 workflow brakes 强制默认
status:
  phase: watching   # declared|validating|approved|watching|fired|retired
  hitCount: 0
```

## 反例

```yaml
# ✗ action[].kind: webhook——闭合集外，checker 拒绝
# ✗ watch.metrics 新造指标名——只引用既有 Metrics，不复制不新建
# ✗ 在 Concern 里写执行逻辑——只声明不执行，执行落 workflow
```
