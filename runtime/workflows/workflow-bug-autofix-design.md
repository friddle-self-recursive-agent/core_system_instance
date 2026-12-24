# workflow-bug-autofix

先检查失败运行及证据，再诊断、按权限处理并分轮复查。记录每轮健康检查结果，禁止盲目重放带副作用的操作。

## 出厂对象的相位移动

出厂状态为停用。下表用于核对本次选中的定义。实例有独立版本时，按 Run 保存的表和实际回执判断。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | event | gate | — | — |
| Analyzing | inspect | connectops | — | result |
| Executing | diagnose | agent | result | planItem |
| Repairing | repair | connectops | — | result |
| Watching1 | watch-1 | connectops | — | result |
| Watching2 | watch-2 | connectops | — | result |
| Watching3 | watch-3 | connectops | — | result |
| Reporting | report | gate | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | Analyzing |
| Analyzing | advance | Executing |
| Executing | advance | Repairing |
| Executing | blocked | Repairing |
| Repairing | advance | Watching1 |
| Watching1 | advance | Watching2 |
| Watching2 | advance | Watching3 |
| Watching3 | advance | Reporting |
| Watching3 | unhealthy | Failed |

[声明来源](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/builtins/workflow-bug-autofix.yaml)

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
