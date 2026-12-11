# NotificationPreference 示例（最小合法实例）

来源：scheme.yaml `kind: NotificationPreference` 注册项。

```yaml
apiVersion: core/v1
kind: NotificationPreference
metadata:
  name: pref-builtin-user
  scope: global
spec:
  user: user/builtin-user                 # 必填
  channels:                               # 启用渠道（kind 词表同 Notification.channel.kind）
    - {kind: im, route: "feishu:builtin-user"}
    - {kind: email, route: "<user-email>"}
  minLevel: info                          # debug|info|warn|error|fatal，低于下限不投
  quietHours: {from: "23:00", to: "07:00"}   # 窗口内只留 error|fatal
status:
  updatedAt: "2026-12-06T08:00:00Z"
```

## 反例

```yaml
# ✗ channels[].kind: sms——词表闭合集外，checker 拒绝
# ✗ 同一 user 建两份偏好——账面歧义，同锚唯一
```
