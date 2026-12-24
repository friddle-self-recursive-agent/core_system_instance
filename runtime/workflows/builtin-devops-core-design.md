# builtin-devops-core

开发、验证与交付的执行流程。Go 基础表描述通用相位。实例可以按授权调整节点和审批分支。

## Go 基础表的相位移动

下表用于核对本次选中的定义。实例有独立版本时，按 Run 保存的表和实际回执判断。

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Analyzing |
| Analyzing | advance | Planning |
| Planning | advance | AwaitingApproval |
| AwaitingApproval | advance | Executing |
| Executing | advance | Verifying |
| Verifying | advance | Reporting |
| AwaitingApproval | ApprovalGranted | Executing |
| AwaitingApproval | ApprovalRejected | Failed |

[声明来源](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflow/workflow.go)

## 实例示例的相位移动

[示例声明](../../examples/workflows/builtin-devops-core.yaml)。表中空栏表示未显式声明该字段。审批与子流程汇聚都要等对应回执。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | event-bind | gate | — | — |
| Analyzing | judge | agent | — | worth_fixing, proposal, up, close, blacklist, bind, ignore |
| Planning | doc-apply | agent | — | — |
| Designing | plan-design | agent | — | PlanDoc, ImplDoc |
| AwaitingApproval | approval-gate | gate | — | — |
| Executing | developer-system | service | judge, planItem, plan, diff, approval | — |
| InSync | converge | gate | — | — |
| Verifying | verify | service | issue, planItem, diff, verifyConditions | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Analyzing |
| Idle | entry:DocApplied | Planning |
| Idle | entry:sub:dev-request | Planning |
| Idle | entry:sub:dev-plan | Designing |
| Idle | entry:sub:dev-execute | Executing |
| Idle | entry:Escalate | Analyzing |
| Idle | entry:MetricThreshold | Analyzing |
| Idle | entry:ReconcileTick | Analyzing |
| Idle | entry:ReconcileTick | Analyzing |
| Analyzing | advance | Planning |
| Analyzing | proposal | Planning |
| Analyzing | worth_fixing | Planning |
| Analyzing | close | InSync |
| Analyzing | blacklist | InSync |
| Analyzing | bind | InSync |
| Analyzing | ignore | InSync |
| Planning | advance | Designing |
| Designing | advance | AwaitingApproval |
| AwaitingApproval | advance | Executing |
| AwaitingApproval | ApprovalGranted | Executing |
| AwaitingApproval | ApprovalRejected | Failed |
| Executing | advance | Verifying |
| Verifying | retry-develop | Executing |
| Verifying | advance | InSync |

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
