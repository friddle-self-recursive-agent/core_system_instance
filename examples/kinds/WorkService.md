# WorkService · 接入构建平台

用一个合成示例展示连接、观测、数据、流程、运行和工具六个方面。包名和指标是示意值，需由接入方实际提供。

```yaml
apiVersion: core/v1
kind: WorkService
metadata:
  name: build
  scope: global
spec:
  category: developer
  connector:
    types: [ci]
    mode: http
    impl: {kind: tool, ref: ref/build-client}
    download: "pkg://build-client"
    scheme: {ops: [build.status], params: {id: string}}
    llmPrompt: 根据构建编号查询状态，核对实际提交。
  observation:
    metrics:
      - {name: pendingBuilds, query: count_pending}
  data:
    entities:
      - {name: build, store: ref/build-store, access: api}
  flows:
    - {name: inspect-build, stages: [query, compare]}
  runtime:
    probes:
      - {httpGet: /healthz, period: 60s}
  tools:
    - op: build.status
      params: {id: string}
      idempotent: true
      undo: none
      rollback: {policy: never, type: code, description: 只读查询无需撤销}
```

## 核对结果

工具声明与 [ConnectorOps](ConnectorOps.md) 的操作名应当一致。探针通过只说明服务可达，查询结果仍须与目标提交比对。

[概念和边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/workservice.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L133-L159) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workservice/workservice.go) · [示例目录](../README.md)
