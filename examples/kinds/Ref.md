# Ref · 定位仓库

该示例供全局代码引用解析器使用。它依赖一份名为 source 的 Provider，连接器为 connectops-onedev，配置包含符合要求的 webBaseUrl 或 baseUrl。

```yaml
apiVersion: core/v1
kind: Ref
metadata:
  name: release-source
  scope: global
spec:
  resolve:
    system: developer-system
    type: code
    params:
      providerRef: Provider/global/source
      project: demo/release
```

## 核对结果

项目名需包含至少两段。检查解析器是否选中了预期的 Provider。取到地址后，仍需指定要验证的提交。

[概念与边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/ref.md) · [字段定义](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L405-L414) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/refresolve/code.go) · [示例目录](../README.md)
