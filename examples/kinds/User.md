# User 示例（最小合法实例）

来源：scheme.yaml `kind: User` 注册项（builtinSet：builtin-user）。

```yaml
apiVersion: core/v1
kind: User
metadata:
  name: builtin-user
  scope: global
spec:
  display: "Friddle"                      # 必填
  auth:
    mode: token                           # builtin 唯一授权方式；idp=ldap/sso 落地轮
    tokenRefs: ["secret:dsh-gate-token"]  # secretstore 引用清单——凭据零明文
  contact: {im: {provider: lark, userId: "u-1"}, email: <user-email>}   # builtin 阶段休眠
  feishuAccountId: "ou-abc123"
  feishuAccountType: open_id              # open_id|user_id|email；发送时映射 receive_id_type
  feishuNotify: true                      # false=只登记不发
  roles: [role/global-admin]
  groups: []                              # builtin 阶段恒空
status:
  lastSeen: "2026-12-06T08:00:00Z"
```

## 反例

```yaml
# ✗ tokenRefs 写明文 token——值只进不出，准入拒绝
# ✗ 删除 builtin-user——内置单用户不可删（防锁死）
```
