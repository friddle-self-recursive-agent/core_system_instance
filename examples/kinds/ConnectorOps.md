# ConnectorOps · 只读构建查询

查询构建结果只需要 build.status。示例引用 [构建平台](WorkService.md) 和 [只读账号](Provider.md)。

```yaml
apiVersion: core/v1
kind: ConnectorOps
metadata:
  name: build-reader
  scope: global
spec:
  workservice: workservice/build
  mode: http
  provider: provider/build-reader
  ops: [build.status]
```

## 核对结果

核对 workservice 引用、tools 清单、调用实现和有效权限。查询完成但返回 running 时，应继续等待构建结果。

[概念和边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/connector.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L172-L188) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/connectors/opsconnector.go) · [示例目录](../README.md)
