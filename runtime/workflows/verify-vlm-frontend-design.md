# verify-vlm-frontend

核对界面证据与预期设计，保留验证结果。

## 实例示例的相位移动

[示例声明](../../examples/workflows/verify-vlm-frontend.yaml)。表中空栏表示未显式声明该字段。审批与子流程汇聚都要等对应回执。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Executing | developer-system | service | planItem, judge, issue | — |
| Verifying | verify | service | diff, verifyConditions | — |
| Reporting | report-archive | agent | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Executing | advance | Verifying |
| Verifying | advance | Reporting |
| Verifying | retry-develop | Executing |

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
