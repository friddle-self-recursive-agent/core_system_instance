# MemoryScheme · 记忆方案

[概念](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/memoryscheme.md) → [字段定义](../../schemes/MemoryScheme.yaml) → [代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionpolicy/policy.go)

规定是否读取历史、上下文缓存和会话写回，控制长度、轮数、有效期、经验数及写回开关。

## 定义和校验

来源限 history、CtxCache、session_writeback。maxChars 为 1 到 50000，ttlMinutes 为 1 到 525600，historyTurns 为 0 到 50，maxLessons 为 0 到 20。

## 出厂对象

- [MemoryScheme/global/default](../../examples/schemes/MemoryScheme-default.yaml)
- [MemoryScheme/global/full](../../examples/schemes/MemoryScheme-full.yaml)

[组合、选择与验证](../session-policy.md) · [初始化代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/builtin.go)

## 定义来源

字段来自 [session.yaml](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/scheme_define/session.yaml) 中的 MemoryScheme。生成的 [Go 类型](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/schemelib/session_gen.go) 由会话策略包使用。变更时先更新职责与声明，再生成类型，最后核对该类型的校验分支和默认对象。
