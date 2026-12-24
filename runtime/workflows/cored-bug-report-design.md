# cored-bug-report

接收运行故障，判断是否需要上报。只有 report 分支提交，ignore 直接归档。外部操作以执行回执为准。

## 出厂对象的相位移动

出厂状态为停用。下表用于核对本次选中的定义。实例有独立版本时，按 Run 保存的表和实际回执判断。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | event | gate | — | — |
| Analyzing | judge | nodeExecute | trigger | result |
| Executing | github-issue | nodeExecute | result | result |
| Reporting | report | gate | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Analyzing |
| Analyzing | report | Executing |
| Analyzing | ignore | Reporting |
| Executing | advance | Reporting |

[声明来源](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/cored-bug-report.yaml)

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
