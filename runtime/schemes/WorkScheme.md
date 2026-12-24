# WorkScheme · 兼容工作方案

[概念](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/workscheme.md) → [字段定义](../../schemes/WorkScheme.yaml) → [代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionpolicy/policy.go)

已有工作引用可以继续绑定 WorkScheme。其职责是规定工作输入、指令、工具和产物。新增工作方案使用 [AgentWorkScheme](AgentWorkScheme.md)。

## 定义和校验

要求非空 prompt、合法工作类型和 assemble、execute、record 三个阶段。禁止 modes 与 designApply。检查导入的工具禁用项。

## 出厂对象

- [WorkScheme/global/default](../../examples/schemes/WorkScheme-default.yaml)

[组合、选择与验证](../session-policy.md) · [初始化代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/builtin.go)

## 定义来源

字段来自 [session.yaml](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/scheme_define/session.yaml) 中的 WorkScheme。生成的 [Go 类型](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/schemelib/session_gen.go) 由会话策略包使用。变更时先更新职责与声明，再生成类型，最后核对该类型的校验分支和默认对象。
