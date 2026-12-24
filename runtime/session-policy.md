# 会话策略的定义、初始化和校验

[概念](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/session.md) → [注册字段](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionpolicy/policy.go) → [出厂值](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionpolicy/defaults.yaml) → [写入缺失对象](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/cored/builtin.go) → [组合](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionpolicy/compose.go) → [单轮路由](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/sessionchat/modeadapter.go)

## 八种策略与九个出厂对象

下表各名称位于 global。逐类型页面列出独立字段定义、语义校验和对象 YAML。ChatMode 单独列出，不计入策略数。

| 类型 | 职责 | 出厂名称 |
| --- | --- | --- |
| [SessionScheme](schemes/SessionScheme.md) | 共享会话方案 | default |
| [ChatModeScheme](schemes/ChatModeScheme.md) | 对话策略 | default |
| [ChatScheme](schemes/ChatScheme.md) | 兼容对话策略 | default |
| [AgentWorkScheme](schemes/AgentWorkScheme.md) | 节点工作方案 | default |
| [WorkScheme](schemes/WorkScheme.md) | 兼容工作方案 | default |
| [MemoryMode](schemes/MemoryMode.md) | 记忆选择 | 无独立对象 |
| [MemoryScheme](schemes/MemoryScheme.md) | 记忆方案 | default, full |
| [RuleScheme](schemes/RuleScheme.md) | 规则方案 | default, system_doc_scheme |
| [ChatMode](schemes/ChatMode.md) | 单轮对话模式 | 见模式表 |

`schemes/*.yaml` 是注册表的一条 Kind 定义。`examples/schemes/*.yaml` 是带 metadata 和 spec 的对象。前者供核对字段，后者可交给对象校验器。运行时注册会跳过已经存在的类型。初始化仅补缺，配置过的同名对象可能与这里不同。

## 选择和装配

1. 提供 ref 时解析指定方案。未指定对话引用时先查当前 scope，再查 global 的 default。同一层先查 ChatModeScheme，再查 ChatScheme。global 内置原值延后采用，防止新初始化的对象遮住定制的兼容方案。禁用、跨域或非法方案会报错。
2. ChatModeScheme 和 AgentWorkScheme 省略共享引用时补 `SessionScheme/global/default`。旧 ChatScheme 和 WorkScheme 不隐式补共享层。用 sessionSchemeRef 或 imports 指向至多一份共享方案，共享方案不能继续引用自身类型。
3. 默认共享方案引入 `MemoryScheme/global/full`、`RuleScheme/global/default` 和 `DesignDoc/cored-builtin/concepts/session-context.md`。合并共享和调用方资料，去重，取较小的非零预算。规则优先，拒绝多份记忆或越域导入。
4. 默认对话走 assemble → draft → reconcile，默认工作走 assemble → execute → record。新策略 S1 只产出 ContextPack，S3 包含 SessionWriteback。工作节点 S2 根据声明校验产物，阻塞结论优先。对话按[模式表](chat-modes-instance.md)选择本轮工具。

| 记忆对象 | historyTurns | maxChars | ttlMinutes | maxLessons | 其他限制 |
| --- | ---: | ---: | ---: | ---: | --- |
| default | 6 | 5000 | 10080 | 5 | 写回开启 |
| full | 10 | 12000 | 43200 | 10 | maxDocs 12，minRelevance 35，写回开启 |

## 可复验的行为

- 在代码仓运行 `go test ./internal/sessionpolicy ./internal/sessionchat`。先用 scheme.ValidateDoc 检查声明，再用 sessionpolicy.Validator 进行严格字段解码、类型检查和引用组合。将默认 ChatModeScheme 的 modes 清空、将 S1 改成 Answer 或向 SessionScheme 添加 prompt 都应失败。
- 读取 `GET /v1/session-policy?scope=global` 检查 effective 的引用与版本。用 `ref=ChatScheme/global/default` 对比兼容对象。默认兼容对话仅导入 full 记忆，没有共享层默认的规则和文档。有效策略与本轮实际读到的资料应分别核对。
- 默认工作方案为 AgentWorkScheme/global/default。兼容 WorkScheme/global/default 在自身 imports 中声明 full 和默认规则。RuleScheme/global/system_doc_scheme 负责项目文档检查，不会自动取代对话默认规则。

## 从定义生成代码

[scheme_define/session.yaml](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/scheme_define/session.yaml) 同时供运行时注册与 [schemegen](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/cmd/schemegen/main.go) 读取。八个 Kind 分别声明，兼容类型可共享字段。实例仓的单类型文件是对应条目的展开结果。默认对象另从 defaults.yaml 读取。

在代码仓运行 `make scheme` 生成 [session_gen.go](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/schemelib/session_gen.go) 和 [strict_gen.go](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/schemelib/strict_gen.go)，运行 `make scheme-check` 检查生成物并执行生成器测试。类型生成只负责结构，作用域、引用、阶段和输出的业务约束仍由各自的校验器处理。
