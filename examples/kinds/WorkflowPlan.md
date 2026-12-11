# WorkflowPlan 示例（最小合法实例）

来源：scheme.yaml `kind: WorkflowPlan` 注册项（batch-judge 产出；fanout launcher 读源）。

```yaml
apiVersion: core/v1
kind: WorkflowPlan
metadata:
  name: plan-run42
  scope: global
spec:
  workflow: default-task                  # 产出 workflow 锚名
  run: 42                                 # 幂等锚 plan-run42
  node: batch-judge
  decision: worth_fixing                  # worth_fixing|ignore（分叉边同词汇）
  summary: "3 个 issue 需修复，1 个重复报告建议 defer"
  items:
    - key: "277"
      title: "补齐设计文档缺口"
      action: fix                         # fix|defer 闭合集
      reason: "缺 13 个 kind 设计文档，阻塞 designRef 回填"
      risk: low
      involved: "Repository/core_system_workservice#277"   # 子 run 溯源锚
    - key: "276"
      title: "SessionLog 重复上报"
      action: defer
      reason: "与 #270 迁移重复，待 #270 落地后复验"
      involved: "Repository/core_system_workservice#276"
status: {}
```

## 反例

```yaml
# ✗ items[].action: maybe——fix|defer 闭合集外，checker 拒绝
# ✗ items[].key 缺失——launcher 不可寻址，apply 拒绝
```
