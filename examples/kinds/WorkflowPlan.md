# WorkflowPlan · 一项修复，一项暂缓

假设同一轮复核得到两项发现。用稳定的 key 分开记录处理方向和原因。

```yaml
apiVersion: core/v1
kind: WorkflowPlan
metadata:
  name: plan-run42
  scope: global
spec:
  run: 42
  node: batch-judge
  summary: 一个可立即修复，一个等待材料
  items:
    - {key: check-recovery, action: fix, reason: 缺少恢复后检查}
    - {key: measure-delay, action: defer, reason: 缺少时间基线}
```

## 核对结果

两行分别为 fix 和 defer。按计划键核对后续处理，不能将暂缓项计入已完成的修复。恢复时还要核对 Run 和已经派发的子项。

[概念和边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/WorkflowPlan.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L454-L464) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/approvaldiff/runner.go) · [示例目录](../README.md)
