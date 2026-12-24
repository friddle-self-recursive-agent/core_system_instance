# workflow-session-analysis

汇总运行记录与会话证据，输出分析结果。

## 实例示例的相位移动

[示例声明](../../examples/workflows/workflow-session-analysis.yaml)。表中空栏表示未显式声明该字段。审批与子流程汇聚都要等对应回执。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | collect-runs | agent | — | PlanDoc |
| Analyzing | session-analysis | agent | planItem | VerifyReport |
| Reporting | report | agent | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Analyzing |
| Idle | entry:RunBatchDone | Analyzing |
| Idle | entry:LoopRequested | Analyzing |
| Analyzing | advance | Reporting |
| Analyzing | no-findings | Reporting |

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
