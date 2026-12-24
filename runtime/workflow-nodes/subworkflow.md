# workflow · 启动并汇聚子流程

[职责](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/workflow-nodes/subworkflow.md) → [SubWorkflowNode](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/schemes/subworkflow.yaml) → [SubWorkflowAdapter](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/subworkflow.go)

## 严格契约

注册键为 `workflow/v1`。下表是离线类型的 spec 字段。实际内联节点按 [Workflow 定义](../../schemes/Workflow.yaml) 和运行时准入校验。

| 字段 | 声明 |
| --- | --- |
| workflow | `!ref` |
| mode | `!single\|fanout` |
| join | `!allSucceeded\|allTerminal` |
| inputs | `?map` |
| outputs | `!map` |

## 交接

父 Run 保留当前位置，按子流程结果和汇聚条件消费 fanout-complete。子流程有独立的相位。

[节点示例](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/examples/nodes.yaml) · [适配器与运行边界](../workflow-runtime.md)
