# ChatMode · 单轮路由

[策略选择](session-policy.md)决定模式上限，[模式对象](schemes/ChatMode.md)提供单轮能力。出厂 ChatModeScheme/global/default 和兼容 ChatScheme/global/default 都允许 talk、direct、task、doc-edit，designApply 为 confirm。

| ChatMode 名称后缀 | 默认集合 | 工具 | 初始化后的用途 |
| --- | --- | --- | --- |
| talk | 包含 | context.find | 问答和资料检索 |
| direct | 包含 | context.find, credential.input | 直接交互和受控凭据输入 |
| task | 包含 | task.submit, context.find | 只绑定 Workflow/global/default-task，明确委派才提交 |
| doc-edit | 包含 | document.edit, workflow-authoring, context.find | 连续修订草稿，安装了 main-codex-development 时可引用其模板 |
| install | 可选 | context.find, credential.input | 安装引导 |
| debug | 可选 | context.find | 检查记忆及上下文装配 |

初始化对象路径为 `ChatMode/global/chat-mode-<模式>`，默认启用，route 为 prompt。先与策略允许的模式和固定路由求交，再去除规则禁止的工具。没有可用模式时返回错误。未配置持久对象时的内存模板与初始化后的绑定可不同，排查时核对实际对象。

仅选择 talk 和 debug 的定制方案可以单独保存为 ChatScheme/global/debug。它不会随九个出厂策略初始化。install 也需要策略允许。

confirm 要求确认文档差异，direct 可以在明确提交时跳过确认弹窗。两者都需校验写权限、基线和冲突。草稿、任务回执、Workflow 终态分别验证。
