# UserBinding · 绑定复核员的登录身份

用合成的外部标识说明一条单点登录关联。实际身份由接入方核验。

```yaml
apiVersion: core/v1
kind: UserBinding
metadata:
  name: reviewer-sso
  scope: global
spec:
  user: user/reviewer
  kind: sso
  ref: directory-subject-42
  boundBy: console
```

## 核对结果

[用户对象](User.md)保留主体与组。撤销绑定后应检查关联状态，若要结束存量会话，还需复核单独的登录会话记录。

[概念与边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/UserBinding.md) · [字段定义](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L368-L377) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/usersys/usersys.go) · [示例目录](../README.md)
