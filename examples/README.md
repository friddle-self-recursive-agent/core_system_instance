# 从声明到执行的示例

[概念索引](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/README.md) · [会话定义与校验](../runtime/session-policy.md) · [流程与迁移表](../runtime/workflow.md) · [对象目录](kinds/)

下表按问题组织示例。示例中的角色、工具、账号和外部引用用于说明关系，实例需要自行提供对应依赖。可直接用于离线流程检查的样例见[代码仓](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/README.md)。

| 问题 | 按顺序查看 | 核对结果 |
| --- | --- | --- |
| 怎样核对一项服务承诺 | [系统](kinds/ServiceDesc.md) → [实例](kinds/ServiceInstance.md) → [接口](kinds/Interface.md) | 同一个承诺怎样落实到不同对象 |
| 怎样限定字段和适用范围 | [Scheme](kinds/Scheme.md) · [文档类型](kinds/DocType.md) · [域](kinds/Scope.md) | 区分对象作用域、域注册和存储路径 |
| 怎样接入构建查询 | [服务](kinds/WorkService.md) → [连接器](kinds/ConnectorOps.md) → [账号](kinds/Provider.md) → [工具经验](kinds/Skill.md) | build.status 可以查询哪些内容 |
| 同一模型怎样在两个账号间选择 | [候选池](kinds/Pool.md) → [选择规则](kinds/Selector.md) | 比较两者健康、单个可用和无候选三种结果 |
| 工作要读什么，由谁执行 | [代码引用](kinds/Ref.md) · [执行者](kinds/Agent.md) · [节点动作](kinds/NodeExecuteOps.md) | 引用能否解析、动作能否执行、输出是否满足下游 |
| 怎样从请求走到结果 | [提案](kinds/Proposal.md) · [审查意见](kinds/DocumentDiff.md) · [批次计划](kinds/WorkflowPlan.md) · [报告](kinds/VerifyReport.md) | 批准、派发和验证各自需要什么记录 |
| 怎样区分计划与实际执行 | [任务方案](kinds/TaskScheme.md) · [任务](kinds/Task.md) · [流程](kinds/Workflow.md) · [原始交互](kinds/SessionLog.md) | 一次运行的输入、状态和证据 |
| 复核员可以批准哪些变更 | [身份绑定](kinds/UserBinding.md) → [用户](kinds/User.md) → [组](kinds/Group.md) → [角色](kinds/Role.md) | 对比同域的 read、approve 和 write |
| 谁应该收到提醒 | [关注条件](kinds/Concern.md) · [通知](kinds/Notification.md) · [个人偏好](kinds/NotificationPreference.md) | 分别核对触发、收件人和时段 |

## 出厂会话对象

[对话策略](schemes/ChatModeScheme-default.yaml)和[工作方案](schemes/AgentWorkScheme-default.yaml)都引用[共享会话](schemes/SessionScheme-default.yaml)。共享会话选择[默认规则](schemes/RuleScheme-default.yaml)与 [full 记忆](schemes/MemoryScheme-full.yaml)。同名 default 并不总是实际使用的对象，比较[短记忆](schemes/MemoryScheme-default.yaml)即可看到两套预算。

[文档规则](schemes/RuleScheme-system_doc_scheme.yaml)还有按文档类别列出的检查项。已有的[兼容对话策略](schemes/ChatScheme-default.yaml)和[兼容工作方案](schemes/WorkScheme-default.yaml)各自显式导入依赖。单轮模式和初始化绑定见[六种模式的对照表](../runtime/chat-modes-instance.md)。
