# Provider 示例（最小合法实例）

来源：scheme.yaml `kind: Provider` 注册项（builtinSet：openai-default）。

```yaml
apiVersion: core/v1
kind: Provider
metadata:
  name: openai-default
  scope: global
spec:
  kind: openai                            # llm|openai|im|email|cloud|network|generic
  trustLevel: trusted
  auth:                                   # 明文禁——引用式取值四前缀（provider.md 规则 2）
    scheme: bearer
    account: friddle
    secret:
      source: "secret:openai-key"         # secret:|vault:|env:|keychain:
      rotation: 90d
  config:
    baseUrl: https://api.example.com/v1
    defaultModel: model-standard
    models: [model-standard, model-small]
    modelTiers: {low: model-small, standard: model-standard, high: model-standard}
    taskModelMapping: {triage: model-small}
  connector: connector-ops/gitlab-issue-ops   # 可为空
```

## 反例

```yaml
# ✗ auth.secret.source 直接写明文 key——明文禁，准入拒绝
# ✗ secret.source 用裸文件路径——只收 secret:|vault:|env:|keychain: 四前缀
```
