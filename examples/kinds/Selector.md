# Selector · 按用途和健康状态轮转

与 [review-models](Pool.md) 搭配，筛选 purpose 为 review 的健康账号。用途标签属于池成员。Agent 的 selections.purpose 则要写 model，表示选择模型账号。

```yaml
apiVersion: core/v1
kind: Selector
metadata:
  name: review-models
  scope: global
spec:
  target: provider
  filter:
    healthyOnly: true
    matchLabels: {purpose: review}
  strategy: roundRobin
  weights: from-pool
```

## 核对结果

候选按 A、B 排列且都可用，轮次 0、1、2 对应 A、A、B。将标签改为不存在的用途应得到空候选。模型账号路径会拒绝不支持的策略，不能依赖忽略条件后的默认行为。

[概念说明](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/selector.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L316-L327) · [模型账号装配](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/model_pool.go) · [轮转实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflow/nodepool.go) · [示例目录](../README.md)
