# SessionScheme · 共享会话方案

[概念](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/sessionscheme.md) → [字段定义](../../schemes/SessionScheme.yaml) → [代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionpolicy/policy.go)

提供对话与节点工作共用的记忆、规则、文档和装配模板。调用方可以追加资料或收紧预算。

## 定义和校验

只接受 session 类型或省略 type。禁止 stages、prompt、tools、providerRefs、会话嵌套和远程模板。memoryModeRef 只能选 MemoryMode 或 MemoryScheme。

## 出厂对象

- [SessionScheme/global/default](../../examples/schemes/SessionScheme-default.yaml)

[组合、选择与验证](../session-policy.md) · [初始化代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/builtin.go)

## 定义来源

字段来自 [session.yaml](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/scheme_define/session.yaml) 中的 SessionScheme。生成的 [Go 类型](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/schemelib/session_gen.go) 由会话策略包使用。变更时先更新职责与声明，再生成类型，最后核对该类型的校验分支和默认对象。
