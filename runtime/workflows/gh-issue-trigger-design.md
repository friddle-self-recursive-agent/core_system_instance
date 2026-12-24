# gh-issue-trigger

处理外部缺陷事件，判断是否需要执行后续工作并汇总回执。

## 实例示例的相位移动

[示例声明](../../examples/workflows/gh-issue-trigger.yaml)。表中空栏表示未显式声明该字段。审批与子流程汇聚都要等对应回执。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | gh-issue-fetch | connectops | — | — |
| Analyzing | batch-judge | agent | — | — |
| AwaitingApproval | approval-gate | gate | — | — |
| Planning | fanout-fixes | workflow | — | — |
| Reporting | merge-results | agent | — | — |
| Releasing | repo-push | connectops | — | — |
| Planning | doc-apply | agent | — | — |
| Executing | dev-flow | workflow | — | — |
| Feedback | issue-feedback | connectops | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Analyzing |
| Idle | entry:GhIssueEvent | Analyzing |
| Analyzing | advance | AwaitingApproval |
| Analyzing | worth_fixing | AwaitingApproval |
| Analyzing | ignore | Planning |
| AwaitingApproval | advance | Planning |
| AwaitingApproval | ApprovalGranted | Planning |
| AwaitingApproval | ApprovalRejected | Failed |
| Planning | fanout-complete | Reporting |
| Reporting | release | Releasing |
| Idle | entry:sub:plan-item | Planning |
| Planning | advance | Executing |
| Planning | defer | Feedback |
| Executing | fanout-complete | Feedback |
| Executing | advance | Feedback |

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
