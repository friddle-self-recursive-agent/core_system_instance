# SessionLog 示例（最小合法实例）

来源：scheme.yaml `kind: SessionLog` 注册项（#276 全留痕）。

```yaml
apiVersion: core/v1
kind: SessionLog
metadata:
  name: session-raw-run42-fix
  scope: global
spec:
  run: 42                                 # 幂等锚 session-raw-run42-fix
  workflow: default-task
  node: fix
  phase: fix
  sessionId: "sess-9f2a1c"                # headless 会话 id
  sourcePath: "transcripts/run42/fix.jsonl"
  capturedAt: "2026-12-06T08:00:00Z"
  format: jsonl                           # jsonl|text
  raw: >-                                 # 原文无损落库——不摘要不加工
    {"role":"user","content":"修复 #277 …"}
    {"role":"assistant","content":"…"}
status: {}
```

## 反例

```yaml
# ✗ raw 写摘要版——无损纪律违反；摘要在 briefing/DocumentDiff 层
# ✗ 未注册即写（历史形态）——scheme 闸拒绝，全库 0 条（#276 实证）
```
