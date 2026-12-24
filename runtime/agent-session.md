# Agent 工作会话

[AgentWorkScheme](schemes/AgentWorkScheme.md) 规定工作目标与输出，Agent 提供执行能力。节点可以经 agentRef 和 agentWorkRef 分别绑定这两部分。已有 WorkScheme 引用保留自身导入。

1. S1 装配授权上下文和本次输入。保留资料来源和方案版本。
2. S2 执行工作并检查产物。按回执保留结果、证据和阻塞原因。不得将阻塞判断转换为成功。
3. S3 按策略写入经验。由 [Workflow](workflow-runtime.md) 核对判断词、迁移边和本次派发的产物。暂停和等待时保留关联信息。

[会话策略](session-policy.md) · [对话模式](chat-modes-instance.md)
