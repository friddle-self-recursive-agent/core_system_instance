# Role 示例（最小合法实例）

来源：scheme.yaml `kind: Role` 注册项（builtinSet：global/admin）。

```yaml
apiVersion: core/v1
kind: Role
metadata:
  name: role-deploy-operator
  scope: global
spec:
  on:
    - systems/deploy-system
  permissions:                            # 条目 scope/actions 均必填（!后缀）
    - scope: "systems/deploy-system/*"
      actions: [read, write, call]
    - scope: "global"
      actions: [read]
    - scope: "core/*"
      actions: [read, write, publish]     # publish=事件发布域（与 write 分立，event.md 规则 8）
status:                                   # user-system 投影，不手写
  holders: [user/builtin-user]
```

## 反例

```yaml
# ✗ permissions: [{actions: [read]}]——缺 scope（子字段必填），checker 拒绝
# ✗ 删除 role/global-admin——内置全权限不可删
```
