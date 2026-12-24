# ChatModeScheme · 对话策略

[概念](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/chatmodescheme.md) → [字段定义](../../schemes/ChatModeScheme.yaml) → [代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionpolicy/policy.go)

决定一次对话能使用哪些模式、怎样产出回答或草稿，以及提交设计变更时是否确认。单个模式的工具和说明由 [ChatMode](ChatMode.md) 提供。

## 定义和校验

modes 至少一项，designApply 取 confirm 或 direct。动作依次为 assemble、draft、reconcile。S1 的输出必须恰为 ContextPack，S3 要包含 SessionWriteback。对话不能承接工作节点的必需输入输出。

## 出厂对象

- [ChatModeScheme/global/default](../../examples/schemes/ChatModeScheme-default.yaml)

[组合、选择与验证](../session-policy.md) · [初始化代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/builtin.go)

## 定义来源

字段来自 [session.yaml](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/scheme_define/session.yaml) 中的 ChatModeScheme。生成的 [Go 类型](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/schemelib/session_gen.go) 由会话策略包使用。变更时先更新职责与声明，再生成类型，最后核对该类型的校验分支和默认对象。
