# Group · 复核组

用组关联 [复核角色](Role.md)。外部目录同步时可以另外记录来源和直接成员。

```yaml
apiVersion: core/v1
kind: Group
metadata:
  name: release-reviewers
  scope: global
spec:
  roles: [role/release-reviewer]
```

## 核对结果

将 [reviewer](User.md) 加入这组后，查看该主体展开的角色。permissions 必须定义在角色上，直接写入 Group 会导致装载失败。

[概念与边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/Group.md) · [字段定义](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L389-L394) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/permission/objects.go) · [示例目录](../README.md)
