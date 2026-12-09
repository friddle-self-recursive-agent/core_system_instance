# Scope 示例（最小合法实例）

来源：scheme.yaml `kind: Scope` 注册项 + `internal/scheme/scope_registry.go`（#170 C1/C2）。

```yaml
apiVersion: core/v1
kind: Scope
metadata:
  name: develop
  scope: builtin
spec:
  name: develop           # 域 namespace 名（小写词形，与 metadata.name 同值）
  parent: ""              # 父域（空=顶层）
  system: core-scope-management-system   # 宿主 system（一 scope 至多一个；N:1 允许多 scope 同宿主）
  bindings:               # #170 C2 KindView：按 scope 绑定的 kind 字段视图
    - kind: ServiceDesc
      required: [goalRef, descRef]
      defaults: {permissionRole: role/develop-maintainer}
  isolation: soft         # soft=订阅路由+视图过滤 | hard=AgentScopeGate 双闸门
```

## 反例

```yaml
# ✗ spec.system 绑两个宿主——一 scope 至多一宿主（N:1 不是 M:N）
# ✗ scopeRef 引用未注册的 scope——admission 拒绝（未注册且非系统自有默认归 builtin）
```
