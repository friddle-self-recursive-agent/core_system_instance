# Concern · 监测订单积压

假设订单系统已经提供 backlog 指标，业务域希望在连续三次越线后由人确认处理。

```yaml
apiVersion: core/v1
kind: Concern
metadata:
  name: order-backlog
  scope: business/order
spec:
  target: {system: order, entity: order}
  watch: {metrics: [backlog]}
  condition: {op: gt, limit: 100, consecutive: 3}
  action:
    - {kind: workflow, target: Workflow/global/review-backlog}
  gate: human
```

## 核对结果

100 未超过阈值，连续三次 101 符合示例条件。应分别检查指标来源、判断过程、确认结果和流程受理记录。声明中的引用需要由目标系统提供。

[概念和边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/Concern.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L546-L558) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/scheme/scope_registry.go) · [示例目录](../README.md)
