# TaskScheme · 检出后构建

以下方案需要提供 repo.checkout 和 image.build 的实现。示例固定同一个版本作为检出输入和制品标签。

```yaml
apiVersion: core/v1
kind: TaskScheme
metadata:
  name: build
  scope: deploy-system
spec:
  aspect: build
  params: [revision]
  steps:
    - id: checkout
      connector: connector-ops/source
      op: repo.checkout
      args: {revision: demo-v7}
    - id: package
      connector: connector-ops/builder
      op: image.build
      args: {tag: demo-v7}
  onFailure: {retry: 2, backoff: 30s, rollbackPolicy: by-step, then: escalate}
```

## 核对结果

确认被调用的两个连接器分别暴露所需操作。前一步失败时不得把之前的工作区误当作当前输入。重复构建前核对是否已经产生目标制品。

[概念和边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/task-scheme.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L416-L425) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/scheme/validate.go) · [示例目录](../README.md)
