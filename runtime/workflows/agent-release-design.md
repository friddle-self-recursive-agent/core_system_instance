# agent-release

准备制品，审批后交付并复核版本。失败以回滚结果和验证记录为准。

## 实例示例的相位移动

[示例声明](../../examples/workflows/agent-release.yaml)。表中空栏表示未显式声明该字段。审批与子流程汇聚都要等对应回执。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | build-check | connectops | — | — |
| Analyzing | release-judge | agent | — | — |
| AwaitingApproval | approval-gate | gate | — | — |
| Planning | plan | agent | — | — |
| Executing | build | connectops | — | — |
| Verifying | verify | connectops | — | — |
| Deploying | rollout | connectops | — | — |
| Reporting | report-archive | agent | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Analyzing |
| Idle | entry:DocApplied | Planning |
| Analyzing | advance | AwaitingApproval |
| Analyzing | worth_fixing | AwaitingApproval |
| Analyzing | ignore | Reporting |
| AwaitingApproval | advance | Planning |
| AwaitingApproval | ApprovalGranted | Planning |
| AwaitingApproval | ApprovalRejected | Failed |
| Planning | advance | Executing |
| Executing | advance | Verifying |
| Verifying | advance | Deploying |
| Verifying | retry-develop | Executing |
| Deploying | advance | Reporting |

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
