# agent · 由 Agent 执行工作方案

[职责](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/workflow-nodes/agent.md) → [AgentNode](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/schemes/agent.yaml) → [AgentAdapter](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/agent.go)

## 严格契约

注册键为 `agent/v1`。下表是离线类型的 spec 字段。实际内联节点按 [Workflow 定义](../../schemes/Workflow.yaml) 和运行时准入校验。

| 字段 | 声明 |
| --- | --- |
| agentRef | `!ref` |
| agentWorkRef | `!ref` |
| inputs | `?map` |
| outputs | `!map` |

## 交接

agentRef 选择执行者，agentWorkRef 选择工作。校验本轮产物、证据与阻塞结论。

[节点示例](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/examples/nodes.yaml) · [适配器与运行边界](../workflow-runtime.md)
