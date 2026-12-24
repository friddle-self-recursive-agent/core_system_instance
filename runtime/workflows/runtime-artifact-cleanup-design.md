# runtime-artifact-cleanup

按保留规则检查并清理过期运行产物。独立的内置能力，不在九项工作流清单内。

## Go 基础表的相位移动

下表用于核对本次选中的定义。实例有独立版本时，按 Run 保存的表和实际回执判断。

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Analyzing |
| Analyzing | advance | Executing |
| Executing | advance | Reporting |

[声明来源](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflow/workflow.go)

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
