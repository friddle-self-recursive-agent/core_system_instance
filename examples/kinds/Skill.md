# Skill · 结构化的工具经验

这是 Skill 对象的字段示例。全局技能目录采用 SKILL.md，使用方式见[概念页](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/skill.md)。

```yaml
apiVersion: core/v1
kind: Skill
metadata:
  name: check-build
  scope: delivery/canary
spec:
  sourceOps: connector-ops/build-reader
  when: {task: 复核构建}
  prompt: 先按编号查询构建，核对返回的提交与本轮期望版本，再解释构建状态。
  examples:
    - {op: build.status, args: {id: demo-42}, outcome: running}
  origin: {sessionRef: session/demo, cachedAt: "2000-01-01T00:00:00Z"}
  cachePolicy: {ttl: 30d, invalidateOn: {providerVersionChange: true}}
```

## 核对结果

sourceOps 指向[构建查询](ConnectorOps.md)。示例中 running 表明应该等待。FileStore 已停用来源为 provider-cache 的自动写入，不能依赖一次调用自动生成此对象。

[概念和边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/skill.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L535-L544) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/skill/provider_cache.go) · [示例目录](../README.md)
