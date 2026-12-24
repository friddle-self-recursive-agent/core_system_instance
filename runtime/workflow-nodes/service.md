# service · 调用服务操作或接收作业回执

[职责](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/workflow-nodes/service.md) → [ServiceNode](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/schemes/service.yaml) → [ServiceAdapter](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/service.go)

## 严格契约

注册键为 `service/v1`。下表是离线类型的 spec 字段。实际内联节点按 [Workflow 定义](../../schemes/Workflow.yaml) 和运行时准入校验。

| 字段 | 声明 |
| --- | --- |
| service | `!ref` |
| op | `!string` |
| inputs | `?map` |
| outputs | `!map` |

## 交接

核对服务与操作，等待对应作业的结束证据。提交成功只表示已受理。

[节点示例](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/examples/nodes.yaml) · [适配器与运行边界](../workflow-runtime.md)
