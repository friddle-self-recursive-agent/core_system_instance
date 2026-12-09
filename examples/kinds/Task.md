# Task 示例（最小合法实例）

来源：scheme.yaml `kind: Task` 注册项（YAML 与 markdown-frontmatter 双形态）。

```yaml
apiVersion: core/v1
kind: Task
metadata:
  name: fix-issue-277
  scope: global
spec:
  title: "修复 #277 设计文档缺口"          # 必填（人话标题）
  summary: "补齐 missing kind 的设计文档与示例"
  source: manual                          # proposal|event|drift|manual|loop
  sourceRef: "Repository/core_system_workservice#277"
  scopeRef: systems/develop-system
  touches:
    repos: [core_design]
    exclusive: [docs/core_design]
  priority: normal                        # low|normal|high|critical
  agent: agent/developer-exec
  workspace: {mode: worktree, base: main, branch: fix-277}
  permissionMode: default-dsh-agent/v1
  limits: {maxConcurrent: 1, timeout: 2h}  # 单任务覆写（只收紧）
status:
  phase: queued   # queued|ready|blocked|running|verifying|done|failed|canceled
  attempts: 0
```

## 反例

```yaml
# ✗ title 缺失——必填（!string）
# ✗ dependsOn 未完成即 running——依赖 DAG 未闭合=blocked
# ✗ limits.maxConcurrent 放大超全局上限——覆写只收紧
```
