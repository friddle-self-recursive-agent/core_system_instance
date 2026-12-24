# core-system-developer-loop

按触发证据判断开发、运维或关闭。开发交给 main-codex-development，运维交给配置的处置流程。父流程传递 trigger，等待子流程满足成功条件后汇聚。单次文档保存不能证明代码已经交付。开发审批在子流程中完成。

## 出厂对象的相位移动

出厂状态为停用。下表用于核对本次选中的定义。实例有独立版本时，按 Run 保存的表和实际回执判断。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | event | gate | — | — |
| Analyzing | judge | nodeExecute | trigger | result |
| Executing | dev-flow | workflow | trigger | — |
| Upgrading | ops-flow | workflow | trigger | — |
| Reporting | complete | gate | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Analyzing |
| Analyzing | development | Executing |
| Analyzing | operations | Upgrading |
| Analyzing | close | Reporting |
| Executing | fanout-complete | Reporting |
| Upgrading | fanout-complete | Reporting |

[声明来源](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/builtins/core-system-developer-loop.yaml)

## 实例示例的相位移动

这个示例保留判断、审批、计划和子流程汇聚。DocApplied 可以从 Idle 直接抵达 Planning。它与上面的出厂分流方案分别使用，不能把两套边拼在一起。

[示例声明](../../examples/workflows/core-system-developer-loop.yaml)。表中空栏表示未显式声明该字段。审批与子流程汇聚都要等对应回执。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | log-event | connectops | — | — |
| Analyzing | agent-judge | agent | — | — |
| AwaitingApproval | approval-gate | gate | — | — |
| Planning | doc-apply | agent | — | — |
| Executing | dev-flow | workflow | — | — |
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
| Executing | fanout-complete | Reporting |

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
