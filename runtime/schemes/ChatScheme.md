# ChatScheme · 兼容对话策略

[概念](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/chatscheme.md) → [字段定义](../../schemes/ChatScheme.yaml) → [代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionpolicy/policy.go)

ChatScheme 是一种对话策略对象，规定可用模式、三段处理和文档提交确认方式。已有会话可按保存的引用继续使用。新建策略优先使用 [ChatModeScheme](ChatModeScheme.md)。

## 定义和校验

对话阶段仍须 assemble、draft、reconcile。拒绝空模式、未知模式、工作指令与工作工具。可显式引用共享方案。直接导入记忆时须避免再从共享层导入第二份。

## 出厂对象

- [ChatScheme/global/default](../../examples/schemes/ChatScheme-default.yaml)

[组合、选择与验证](../session-policy.md) · [初始化代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/builtin.go)

## 定义来源

字段来自 [session.yaml](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/scheme_define/session.yaml) 中的 ChatScheme。生成的 [Go 类型](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/schemelib/session_gen.go) 由会话策略包使用。变更时先更新职责与声明，再生成类型，最后核对该类型的校验分支和默认对象。
