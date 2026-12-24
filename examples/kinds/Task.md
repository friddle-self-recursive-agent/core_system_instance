# Task · 可调度的一次文档复核

任务声明预计访问的仓库和互斥键。调度演练时可以再加入一个使用相同互斥键的任务。

```yaml
apiVersion: core/v1
kind: Task
metadata:
  name: check-release-docs
  scope: global
spec:
  title: 核对发布说明的验收条件
  summary: 检查发布与恢复步骤是否都有可复验的结果
  source: manual
  scopeRef: develop
  touches:
    repos: [release-docs]
    exclusive: [release-docs/verification]
  priority: normal
  agent: agent/reviewer
  workspace: {mode: worktree, base: main, branch: verify-release}
  limits: {maxConcurrent: 1, timeout: 2h}
```

## 核对结果

观察两项任务是否被串行安排。再换成不重叠的仓库和互斥键，并检查全局与服务并发上限。

[概念和边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/task-scheduler.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L221-L245) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/scheduler/plan.go) · [示例目录](../README.md)
