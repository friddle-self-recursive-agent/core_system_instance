# daily-page-audit

对页面进行巡检，汇总异常与可复验步骤。

## 实例示例的相位移动

[示例声明](../../examples/workflows/daily-page-audit.yaml)。表中空栏表示未显式声明该字段。审批与子流程汇聚都要等对应回执。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | enumerate-pages | agent | — | PlanDoc |
| Analyzing | audit-pages | nodeExecute | — | VerifyReport |
| Planning | triage | agent | — | WorkflowPlan |
| Executing | dev-flow | workflow | — | — |
| Reporting | audit-report | agent | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Analyzing |
| Idle | entry:LoopRequested | Analyzing |
| Analyzing | advance | Planning |
| Planning | all-compliant | Reporting |
| Planning | advance | Executing |
| Executing | fanout-complete | Reporting |
| Executing | advance | Reporting |

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
