# NotificationPreference · 复核员的个人接收条件

下面的偏好属于 [reviewer](User.md)。阅读时与[复核提醒](Notification.md)对照。

```yaml
apiVersion: core/v1
kind: NotificationPreference
metadata:
  name: reviewer-prefs
  scope: global
spec:
  user: user/reviewer
  channels: [{kind: im}]
  minLevel: warn
  quietHours: {from: "23:00", to: "07:00"}
```

## 核对结果

白天的 warn 可在 im 渠道放行，凌晨的 warn 被过滤，凌晨的 error 仍可放行。未启用的 email 不参与投递。

[概念与边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/NotificationPreference.md) · [字段定义](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L379-L387) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/usersys/usersys.go) · [示例目录](../README.md)
