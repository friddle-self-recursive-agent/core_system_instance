# wf-fio-market-issues · 实例拓扑示例

此处只展示实例节点类型和迁移关系。启用状态、操作参数和派发条件由实际 Workflow 对象决定。该实例不属于出厂清单。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| listen | — | agent | — | — |
| judge | — | agent | — | — |
| handle | — | agent | — | — |
| reply | — | agent | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| judge | worth_fixing | handle |
| judge | ignore | reply |
