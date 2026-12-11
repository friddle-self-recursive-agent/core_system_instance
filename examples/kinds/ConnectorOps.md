# ConnectorOps 示例（最小合法实例）

来源：scheme.yaml `kind: ConnectorOps` 注册项。

```yaml
apiVersion: core/v1
kind: ConnectorOps
metadata:
  name: gitlab-issue-ops
  scope: global
spec:
  workservice: workservice/gitlab          # 必填
  workflow: core-system-developer-loop
  mode: cli                                # cli|http|both
  trustLevel: trusted                      # 外部系统显式设 external
  provider: provider/openai-default
  llm: {tier: low}                         # 重复性算子用低档模型
  implements: [systems/builtin/connector/interfaces/git]
  ops: [issue.list, issue.comment]         # ⊆ WorkService.tools（Lint）
  flow:
    nodes:
      - {name: fetch-issues, unit: connectops, op: issue.list}
      - {name: triage, unit: agent, provider: provider/openai-default, modelTier: standard,
         refDocs: [ref/gitlab-playbook], tools: [gh]}
      - {name: dispatch-fix, unit: service, service: develop-system,
         contextPassing: {previousRound: true}}
      - {name: approve, unit: gate}        # gate=控制节点非执行单元
```

## 反例

```yaml
# ✗ workservice 缺失——必填（!ref），准入拒绝
# ✗ ops 含 WorkService.tools 未声明的 op——Lint 拒绝
# ✗ flow 节点缺 name——apply 400（checker）
```
