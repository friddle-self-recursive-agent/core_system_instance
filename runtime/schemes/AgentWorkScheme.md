# AgentWorkScheme · 节点工作方案

[概念](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/agentworkscheme.md) → [字段定义](../../schemes/AgentWorkScheme.yaml) → [代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionpolicy/policy.go)

定义交给 Agent 的工作目标、可用工具、资料和产物。Workflow 中 agentRef 选择执行者，agentWorkRef 选择工作要求。两者可独立复用。

## 定义和校验

type 用 agentwork，兼容 agent。prompt 不能空，providerRefs 限 Provider。阶段依次 assemble、execute、record。S2 产物键非空、唯一、无首尾空白且不超过 128 字节，S3 含 SessionWriteback。

## 出厂对象

- [AgentWorkScheme/global/default](../../examples/schemes/AgentWorkScheme-default.yaml)

[组合、选择与验证](../session-policy.md) · [初始化代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/builtin.go)

## 定义来源

字段来自 [session.yaml](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/scheme_define/session.yaml) 中的 AgentWorkScheme。生成的 [Go 类型](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/schemelib/session_gen.go) 由会话策略包使用。变更时先更新职责与声明，再生成类型，最后核对该类型的校验分支和默认对象。
