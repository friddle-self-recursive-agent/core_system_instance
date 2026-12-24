# self-upgrade

按实例声明升级服务并核对变更结果。

## 实例示例的相位移动

[示例声明](../../examples/workflows/self-upgrade.yaml)。表中空栏表示未显式声明该字段。审批与子流程汇聚都要等对应回执。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | fire | gate | — | — |
| Deploying | release | service | — | — |
| Upgrading | watch | service | — | — |
| Reporting | archive | agent | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Deploying |
| Idle | entry:ManualRun | Deploying |
| Idle | entry:TimerTick | Deploying |
| Deploying | advance | Upgrading |
| Upgrading | watch-ok | Reporting |
| Upgrading | watch-fail | Deploying |
| Upgrading | escalate | Failed |

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
