# Pool · 同一模型的两个账号

通过 Agent 的 selections 选择这份模型池，并使用 [Selector](Selector.md) 过滤成员。两个示例引用需要替换成已授权、可解析、已保存且使用相同模型的全局 Provider。

```yaml
apiVersion: core/v1
kind: Pool
metadata:
  name: review-models
  scope: global
spec:
  type: provider
  members:
    - {ref: Provider/global/a, weight: 2, labels: {purpose: review}}
    - {ref: Provider/global/b, weight: 1, labels: {purpose: review}}
  fallback: empty
```

## 核对结果

假定账号 A、B 配置合规且启用。权重为 2 和 1，过滤掉 A 后只剩 B。模型池路径仅接受 Provider 和空池停止策略。新加一个未授权账号会在账号检查处失败。

[概念说明](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/pool.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L302-L314) · [模型账号装配](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/model_pool.go) · [轮转实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflow/nodepool.go) · [示例目录](../README.md)
