# Notification 示例（最小合法实例）

来源：scheme.yaml `kind: Notification` 注册项（一 Scheme 一 Instance）。

```yaml
apiVersion: core/v1
kind: Notification
metadata:
  name: approval-notify
  scope: global
spec:
  channel:
    kind: im                              # im|email|webhook
    provider: provider/lark               # 引用账号包
  on:
    events: [ApprovalNeeded, Escalate]
    levels: [warn, error]
  route:
    to: role-holders                      # 解析到人后按 NotificationPreference 裁剪
    dedup: {window: 10m}                  # 窗口内同 dedupKey 至多一封
    minLevel: info                        # 等级下限（低于零受理，filtered 计数可见）
  template:
    ref: template/approval-notify-text    # 文案模板=引用包装对象
status:
  delivered: {last24h: 3, failed: 0}      # 控制器回写
```

## 反例

```yaml
# ✗ route.minLevel 低于用户偏好 minLevel 仍投递——用户级偏好裁剪生效
# ✗ apply 写入触发用户通知——通知只由相位终态事实触发（notification.md 规则 5）
```
