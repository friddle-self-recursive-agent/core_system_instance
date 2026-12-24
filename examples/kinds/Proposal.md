# Proposal · 恢复上一版

这份提案明确目标、验收条件和可能受影响的行为，提交后仍需走相应审批与执行路径。

```yaml
apiVersion: core/v1
kind: Proposal
metadata:
  name: recover-release
  scope: global
spec:
  title: 发布失败时恢复上一版
  summary: 健康检查失败后恢复已验证版本，并保留操作记录
  acceptance:
    - 恢复后原有读取能力通过检查
    - 同一发布的重复失败信号不会造成重复恢复
  impact: 涉及发布流程与状态查询
  priority: high
  proposer: release-reviewer
  status: submitted
```

## 核对结果

删除 summary 会缺少必需字段。收到 approved 后检查派单记录，完成实施后再对照两项验收条件。

[概念和边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/proposal.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L263-L281) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/proposal/watcher.go) · [示例目录](../README.md)
