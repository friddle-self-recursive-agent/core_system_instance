# UserBinding 示例（最小合法实例）

来源：scheme.yaml `kind: UserBinding` 注册项。

```yaml
apiVersion: core/v1
kind: UserBinding
metadata:
  name: binding-dsh-token
  scope: global
spec:
  user: user/builtin-user                 # 必填
  kind: dsh-token                         # dsh-token|ldap|sso|web-session
  ref: "secret:dsh-gate-token"            # dsh-token=secret: 引用词；凭据零明文
  boundBy: igniter                        # igniter/console/agent——审计留痕
status:
  active: true
  boundAt: "2026-12-06T08:00:00Z"
  revokedAt: null                         # 撤销置时间戳，不删行（审计回链）
```

## 反例

```yaml
# ✗ 同 user 再建一条 kind=dsh-token——一个渠道一种绑定，显式拒绝
# ✗ kind: oidc——枚举闭合集外，checker 拒绝
```
