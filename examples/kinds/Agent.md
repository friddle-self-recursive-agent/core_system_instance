# Agent 示例（最小合法实例）

来源：scheme.yaml `kind: Agent` 注册项（global/agents/<name>/agent.yaml）。

```yaml
apiVersion: core/v1
kind: Agent
metadata:
  name: session-agent
  scope: global
spec:
  runtime: dsh                          # 缺省外部运行时
  autoLevel: ask                        # ask|auto|all
  defaultProvider: provider/openai-default
  globalRuleRefs: [rule/rule_eng, rule/rule_doc, rule/rule_ux, rule/rule_ctx, rule/rule_pub]
  connectorOps:
    - {ops: connector-ops/gitlab, as: git}
  providers: [provider/openai-default]
  docsPolicy:
    read: ["systems/**"]
    onDemand: true
  eventScopes: ["systems/deploy-system/**"]   # soft 域路由过滤；hard 域 AgentScopeGate 强制
  retry:
    maxAttempts: 3
    backoff: 30s
    escalateTo: root
status:
  phase: Idle   # Idle|Analyzing|Planning|AwaitingApproval|Executing|Verifying|Reporting|Failed
```

## 反例

```yaml
# ✗ connectorOps[].ops 指向未注册 ConnectorOps——scheme/权限双闸拒绝
# ✗ eventScopes 引用未注册 scope——scope_registry 判定拒绝（hard 域零静默放行）
```
