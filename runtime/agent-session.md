# Agent 工作会话

[AgentWorkScheme](schemes/AgentWorkScheme.md) 规定工作目标与输出，Agent 提供执行能力。节点可以经 agentRef 和 agentWorkRef 分别绑定这两部分。已有 WorkScheme 引用保留自身导入。

1. S1 装配授权上下文和本次输入。保留资料来源和方案版本。
2. S2 执行工作并检查产物。按回执保留结果、证据和阻塞原因。不得将阻塞判断转换为成功。
3. S3 按策略写入经验。由 [Workflow](workflow-runtime.md) 核对判断词、迁移边和本次派发的产物。暂停和等待时保留关联信息。

[会话策略](session-policy.md) · [对话模式](chat-modes-instance.md)

## 远程执行回执

SSH 通道使用实例绑定的机器身份与主机公钥。执行器支持 `sessionEvents` 时，可以先发送会话标识，再返回最终回执。旧执行器直接返回最终回执。控制面以运行、节点、相位和尝试标识核对归属，拒绝跨轮回执。连接成功与会话标识都不能代替验收。

会话正文归档为 SessionLog，执行报告按节点展示。仅返回摘要时仍保存摘要。执行器在建立会话前失败时，运行保留失败报告。需要独立检查的流程在 Scheme 中声明验收节点、证据来源和失败出口。
