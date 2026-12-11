# Group 示例（最小合法实例）

来源：scheme.yaml `kind: Group` 注册项（spec 仅 roles；禁权限字段）。

```yaml
apiVersion: core/v1
kind: Group
metadata:
  name: group-devops
  scope: global
spec:
  roles: [role/deploy-operator, role/verify-reader]   # 组只绑 Role
```

## 反例

```yaml
# ✗ spec.permissions: [...]——组禁权限字段，授权面拒绝
# ✗ roles 引用不存在的 Role——Lint 对账暴露悬挂引用
```
