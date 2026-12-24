# MemoryMode · 记忆选择

[概念](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/memorymode.md) → [字段定义](../../schemes/MemoryMode.yaml) → [代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionpolicy/policy.go)

SessionScheme 通过 memoryModeRef 选择记忆配置。MemoryMode 是可接受的对象类型，与 [MemoryScheme](MemoryScheme.md) 共享记忆字段和校验。

## 定义和校验

沿用 CheckMemory。没有单独初始化的 MemoryMode 对象。读取全局缺失项时，default 和 full 可从内置记忆值解析。

## 出厂对象

出厂未单独创建此类型。可参考 [MemoryScheme/global/full](../../examples/schemes/MemoryScheme-full.yaml) 的字段。

[组合、选择与验证](../session-policy.md) · [初始化代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/builtin.go)

## 定义来源

字段来自 [session.yaml](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/scheme_define/session.yaml) 中的 MemoryMode。生成的 [Go 类型](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/schemelib/session_gen.go) 由会话策略包使用。变更时先更新职责与声明，再生成类型，最后核对该类型的校验分支和默认对象。
