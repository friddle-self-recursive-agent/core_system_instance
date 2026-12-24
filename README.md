# Core System · 实例与执行契约

从[概念仓](https://github.com/friddle-self-recursive-agent/core_system/blob/main/README.md)进入各个类型，再从这里检查字段、默认对象、验证行为和代码。

| 主题 | 设计与校验 | 声明与实现 |
| --- | --- | --- |
| 会话 | [八种策略与九个初始化对象](runtime/session-policy.md) | [类型定义](schemes/) · [完整对象](examples/schemes/) · [组合规则](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionpolicy/compose.go) |
| 对话 | [六种单轮模式与四种默认模式](runtime/chat-modes-instance.md) | [默认策略](examples/schemes/ChatModeScheme-default.yaml) · [模式路由](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionchat/modeadapter.go) |
| 工作流 | [选表与交接](runtime/workflow-runtime.md) · [九项清单与实例相位表](runtime/workflow.md) | [内联定义](schemes/Workflow.yaml) · [离线契约](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/README.md) |
| 自身循环 | [控制面](impl/self-recursive-core.md) · [版本一致性](runtime/docs.md) | [开发循环](runtime/workflows/core-system-developer-loop-design.md) · [内置帮助](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/apiserver/builtin_docs/README.md) |

`runtime/` 说明实现行为，`impl/` 说明系统分工。`examples/` 中的实例可独立配置，不能仅凭同名示例推断当前启用状态。`acceptance/` 保存可重复的验证条件。
