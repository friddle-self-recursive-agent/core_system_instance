# workflow-design-loop

按设计核对计划进度与验收证据。每轮记录缺口、受阻原因或结果，下一次调度重新检查。单次报告不能替代验收。

## 出厂对象的相位移动

出厂状态为停用。下表用于核对本次选中的定义。实例有独立版本时，按 Run 保存的表和实际回执判断。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | tick | gate | — | — |
| Analyzing | reconcile | nodeExecute | — | result |
| Reporting | report | gate | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Analyzing |
| Analyzing | advance | Reporting |
| Analyzing | blocked | Failed |

[声明来源](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/builtins/workflow-design-loop.yaml)

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
