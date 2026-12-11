# ServiceInstance 示例（最小合法实例）

来源：scheme.yaml `kind: ServiceInstance` 注册项（spec 为空：v1 跟随 owner Desc，字段住 fields/status）。

```yaml
apiVersion: core/v1
kind: ServiceInstance
metadata:
  name: deploy-prod
  scope: systems/deploy-system/instances
spec: {}                    # v1 跟随 owner ServiceDesc，不重复声明
fields:
  agentRefs: [agent/deploy-exec]
  docs:
    impl: systems/deploy-system/instances/deploy-prod/docs/impl.md
    verify: systems/deploy-system/instances/deploy-prod/docs/verify.md
  metricsInfo:
    store: ref/metrics-store
    queries: {errorRate: "..."}
status:                     # 由控制器/workflow 回写
  observedGeneration: 1
  phase: InSync             # InSync|Drifting|Remediating|Failed|Escalated
  conditions: []
```

## 反例

```yaml
# ✗ 在 instance 里手写 status.phase=Done——闭合枚举外词形，scheme 闸拒绝
# ✗ 实例目录脱离 systems/<s>/instances/<name>/——目录即对象，级联失效（A51）
```
