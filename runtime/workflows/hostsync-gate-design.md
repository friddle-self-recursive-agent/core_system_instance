# hostsync-gate

检查主机同步前提与执行结果，按闸门信号决定后续动作。

## 实例示例的相位移动

[示例声明](../../examples/workflows/hostsync_gate.yaml)。表中空栏表示未显式声明该字段。审批与子流程汇聚都要等对应回执。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | hostsync-probe | gate | — | — |
| Planning | hostsync-fetch | gate | — | — |
| Executing | hostsync-apply | gate | — | — |
| Verifying | hostsync-readback | gate | — | — |
| Reporting | hostsync-finish | gate | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Planning |
| Idle | entry:ReconcileTick | Planning |
| Planning | ok | Executing |
| Planning | drift | Reporting |
| Executing | applied | Verifying |
| Executing | skipped | Verifying |
| Verifying | ok | Reporting |
| Verifying | mismatch | Reporting |

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
