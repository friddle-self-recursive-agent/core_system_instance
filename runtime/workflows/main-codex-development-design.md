# main-codex-development

接收上游事件和计划项。审批通过后由 Agent 处理，阻塞或审批拒绝进入失败。提交、验证和部署分别核对各自的证据。

## 出厂对象的相位移动

出厂状态为停用。下表用于核对本次选中的定义。实例有独立版本时，按 Run 保存的表和实际回执判断。

| 相位 | 节点 | 类型 | 读取字段 | 声明输出 |
| --- | --- | --- | --- | --- |
| Idle | event-bind | gate | — | — |
| AwaitingApproval | approval-gate | gate | — | — |
| Executing | developer-system | agent | trigger, planItem | result |
| Reporting | complete | gate | — | — |

| 当前相位 | 判断或信号 | 目标相位 |
| --- | --- | --- |
| Idle | advance | AwaitingApproval |
| AwaitingApproval | ApprovalGranted | Executing |
| AwaitingApproval | advance | Executing |
| AwaitingApproval | ApprovalRejected | Failed |
| Executing | advance | Reporting |
| Executing | blocked | Failed |

[声明来源](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/builtins/main-codex-development.yaml)

[运行时如何选表和交接](../workflow-runtime.md) · [流程索引](../workflow.md)
