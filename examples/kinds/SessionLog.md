# SessionLog · 保留原始行边界

这里用两条合成消息展示归档字段。YAML 使用字面量块保留换行，避免把 JSONL 两行折成一行。

```yaml
apiVersion: core/v1
kind: SessionLog
metadata:
  name: session-raw-run42-develop
  scope: global
spec:
  run: 42
  workflow: delivery
  node: develop
  phase: Developing
  sessionId: demo-session-42
  sourcePath: transcripts/run42/develop.jsonl
  capturedAt: "2000-01-01T00:00:00Z"
  format: raw
  raw: |
    {"role":"user","content":"核对本次提交"}
    {"role":"assistant","content":"尚缺本次构建结果"}
```

## 核对结果

捕获到原文或转录时记为 raw。均未捕获时标为 metadata，保留关联信息，不能用摘要填充原文。

[概念和边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/SessionLog.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L485-L505) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/session_raw_archive.go) · [示例目录](../README.md)
