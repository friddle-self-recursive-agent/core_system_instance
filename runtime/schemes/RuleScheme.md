# RuleScheme · 规则方案

[概念](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/rulescheme.md) → [字段定义](../../schemes/RuleScheme.yaml) → [代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionpolicy/policy.go)

将规则资料、必需输入输出、禁用工具和文档校验条件组成可导入策略。规则可以限制调用方，无法增加授权。

## 定义和校验

refRules 限 DesignDoc 或 Rule。校验差异引用的类型和范围。普通规则不可为空。system_doc_scheme 要求 docValidate，只有该名称支持继承。

## 出厂对象

- [RuleScheme/global/default](../../examples/schemes/RuleScheme-default.yaml)
- [RuleScheme/global/system_doc_scheme](../../examples/schemes/RuleScheme-system_doc_scheme.yaml)

[组合、选择与验证](../session-policy.md) · [初始化代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/builtin.go)

## 定义来源

字段来自 [session.yaml](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/scheme_define/session.yaml) 中的 RuleScheme。生成的 [Go 类型](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/schemelib/session_gen.go) 由会话策略包使用。变更时先更新职责与声明，再生成类型，最后核对该类型的校验分支和默认对象。
