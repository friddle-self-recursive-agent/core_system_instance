# Skill 示例（最小合法实例）

来源：scheme.yaml `kind: Skill` 注册项（工具使用缓存；提示词语义归位 Provider.promptTemplates，skill.md）。

```yaml
apiVersion: core/v1
kind: Skill
metadata:
  name: gitlab-issue-triage
  scope: systems/develop-system/instances/dev
spec:
  sourceOps: connector-ops/gitlab-issue-ops   # 必填
  when: {task: "分诊 GitLab issue"}
  prompt: "对每个 issue：判断 worth_fixing|ignore，输出理由与风险。"   # 必填
  examples:                                 # 脱敏（禁止真实 token/明文）
    - {op: issue.list, args: {state: open}, outcome: "3 items"}
  origin:
    sessionRef: session/abc123
    cachedAt: "2026-12-06T08:00:00Z"
  cachePolicy:
    ttl: 30d
    invalidateOn: {providerVersionChange: true}
```

## 反例

```yaml
# ✗ prompt 缺失——必填（!string）
# ✗ sourceOps 指向未注册 ConnectorOps——scheme 闸拒绝
# ✗ examples 里带真实凭据——必须脱敏
```
