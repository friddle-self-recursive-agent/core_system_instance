# Provider · 构建平台只读账号

同一个平台可以使用不同账号。示例的 [查询连接器](ConnectorOps.md) 引用这份只读配置。Secret 需另行提供。

```yaml
apiVersion: core/v1
kind: Provider
metadata:
  name: build-reader
  scope: global
spec:
  kind: generic
  trustLevel: trusted
  auth:
    scheme: bearer
    account: build-reader
    secret: {source: "secret:build-reader-key"}
```

## 核对结果

核对 auth.secret.source 的引用、接入实现及外部账号权限。连接成功后还要检查目标构建的可见性。另见[模型来源配置](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/docs/model-providers.md)。

[概念和边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/provider.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L283-L300) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/model_pool.go) · [示例目录](../README.md)
