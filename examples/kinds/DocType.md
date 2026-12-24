# DocType · 验收说明需要哪些章节

在 delivery 范围内，面向 ServiceInstance 的验收说明要列出范围、步骤和证据。下面展示一个独立 DocType 对象。

```yaml
apiVersion: core/v1
kind: DocType
metadata:
  name: verify-doc
  scope: builtin
spec:
  appliesTo:
    kinds: [ServiceInstance]
    scopes: [delivery]
  requiredSections: [scope, steps, evidence]
  writers: [verify-workflow]
  admission: strict
  mandatory: required
```

## 核对结果

appliesTo 位于 spec 下。把它移入 docTypes 数组会使本对象缺少必需字段。根 Scheme 的 docTypes 注册表有自己的结构。章节齐全后，还应核对每份证据是否属于本次检查。

[概念和边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/doctype.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L53-L61) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/scheme/validate.go) · [示例目录](../README.md)
