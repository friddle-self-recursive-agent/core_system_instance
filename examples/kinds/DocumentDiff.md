# DocumentDiff 示例（最小合法实例）

来源：scheme.yaml `kind: DocumentDiff` 注册项。

```yaml
apiVersion: core/v1
kind: DocumentDiff
metadata:
  name: docdiff-run42-system-yaml
  scope: global
spec:
  target: ServiceDesc/systems/deploy-system/system.yaml   # 必填：审批对象键
  run: 42                                 # 触发 run 序号
  agent: ops_core_inner_agent             # 缺省同款判决小 agent
  provider: provider/openai-default       # low 档模型
  changed: "+18/-6 行；新增 1 个 kind 注册"
  verdict: >-                             # 人话判决正文（非裸 diff 原文）
    本次改动为 deploy-system 增加一个 rollback 声明：
    影响面限于部署步骤失败链；风险低；建议批准。
status: {}
```

## 反例

```yaml
# ✗ target 缺失——必填，apply 400
# ✗ verdict 内嵌百行 diff 原文——原文留痕归 SessionLog，判决是人话整理
```
