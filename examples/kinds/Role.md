# Role · 只读与批准

这份角色供[复核组](Group.md)使用。允许范围包括交付系统和它的子范围。

```yaml
apiVersion: core/v1
kind: Role
metadata:
  name: release-reviewer
  scope: global
spec:
  permissions:
    - scope: systems/delivery/*
      actions: [read, approve]
```

## 核对结果

单看本角色，delivery/canary 下的 read 和 approve 均可匹配。write 或其他系统下的 approve 无法匹配。测试整个主体时还要检查其他直接角色和组。

[概念与边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/Role.md) · [字段定义](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L396-L403) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/permission/permission.go) · [示例目录](../README.md)
