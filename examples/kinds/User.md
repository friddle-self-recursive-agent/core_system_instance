# User · 复核员身份

复核员通过全局用户对象关联岗位组。这里演示已有主体的授权引用，登录来源另由身份系统处理。

```yaml
apiVersion: core/v1
kind: User
metadata:
  name: reviewer
  scope: global
spec:
  display: 发布复核员
  groups: [group/release-reviewers]
```

## 核对结果

沿 [成员组](Group.md) 找到 [复核角色](Role.md)。更改 display 保留用户标识，移除组关系后应重新计算有效权限。

[概念与边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/User.md) · [字段定义](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L350-L366) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/usersys/usersys.go) · [示例目录](../README.md)
