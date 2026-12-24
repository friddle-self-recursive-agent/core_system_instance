# nodeExecute · 执行 NodeExecuteOps 声明的操作

[职责](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/workflow-nodes/node-execute.md) → [NodeExecuteNode](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/schemes/node-execute.yaml) → [NodeExecuteAdapter](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/node_execute.go)

## 严格契约

注册键为 `nodeExecute/v1`。下表是离线类型的 spec 字段。实际内联节点按 [Workflow 定义](../../schemes/Workflow.yaml) 和运行时准入校验。

| 字段 | 声明 |
| --- | --- |
| nodeExecute | `!ref` |
| op | `!string` |
| inputs | `?map` |
| outputs | `!map` |

## 交接

按引用和 op 找到执行动作。判断节点返回分支值，目标相位由流程决定。

[节点示例](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/examples/nodes.yaml) · [适配器与运行边界](../workflow-runtime.md)
