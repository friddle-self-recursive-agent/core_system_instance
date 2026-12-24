# connectops · 调用连接器上的操作

[职责](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/workflow-nodes/connectops.md) → [ConnectOpsNode](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/schemes/connectops.yaml) → [ConnectOpsAdapter](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/connectops.go)

## 严格契约

注册键为 `connectops/v1`。下表是离线类型的 spec 字段。实际内联节点按 [Workflow 定义](../../schemes/Workflow.yaml) 和运行时准入校验。

| 字段 | 声明 |
| --- | --- |
| connector | `!ref` |
| op | `!string` |
| dispatch | `!interface\|cli\|http` |
| inputs | `?map` |
| outputs | `!map` |

## 交接

核对操作、参数和调用回执。结果的判断词和声明产物分别参与选边、传值。

[节点示例](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/examples/nodes.yaml) · [适配器与运行边界](../workflow-runtime.md)
