# Notification · 复核提醒

这份声明选择待审批和升级事件。team-chat 是待接入的即时消息 Provider。

```yaml
apiVersion: core/v1
kind: Notification
metadata:
  name: approval-notify
  scope: global
spec:
  channel: {kind: im, provider: provider/team-chat}
  'on': {events: [ApprovalNeeded, Escalate], levels: [warn, error]}
  route:
    to: role-holders
    dedup: {window: 10m}
```

## 核对结果

先确认事件类型和等级命中，再将对象的相应角色解析到人，最后核对[个人偏好](NotificationPreference.md)和渠道回执。审批人在消息之外给出正式决定。

[概念与边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/notification.md) · [字段定义](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L339-L348) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/scheme/notifyfaces.go) · [示例目录](../README.md)
