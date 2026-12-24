# ChatMode · 单轮对话模式

[概念](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/chat-modes.md) → [字段定义](../../schemes/ChatMode.yaml) → [代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionchat/modeadapter.go)

描述一次交互的提示、工具、能力和可引用的资料或工作流。对话策略先限制可选范围，路由再确定这一轮用哪个模式。

## 定义和校验

mode 为六个枚举值之一，enable 控制可用性。route 可选 prompt 或 fixed。工具受策略、模式和规则共同约束。

## 出厂对象

[六种模式的装配表](../chat-modes-instance.md)

[组合、选择与验证](../session-policy.md) · [初始化代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/builtin.go)
