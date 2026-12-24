# Workflow 实例与相位表

[选表、校验与交接](workflow-runtime.md) · [出厂清单](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml) · [启动代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflow/start_run.go)

## 出厂清单

`spec.runtime.workflows.builtin` 列出九项。清单表示可安装范围，实际启用状态、对象版本和 Run 来源要分别查证。两种特殊事件有专门的入口序列。

| 名称 | 依据 | 设计目标 |
| --- | --- | --- |
| [simple-shot](workflows/simple-shot-design.md) | 对象声明 | 执行一次明确的任务，按结果报告或失败。手动 ProjectGuideSubmitted 使用 Idle → Analyzing → AwaitingApproval → Executing → Reporting 专用序列。 |
| [core-system-developer-loop](workflows/core-system-developer-loop-design.md) | 对象声明 | 按触发证据判断开发、运维或关闭。开发交给 main-codex-development，运维交给配置的处置流程。父流程传递 trigger，等待子流程满足成功条件后汇聚。单次文档保存不能证明代码已经交付。开发审批在子流程中完成。 |
| [builtin-devops-core](workflows/builtin-devops-core-design.md) | Go 基础表 | 开发、验证与交付的执行流程。Go 基础表描述通用相位。实例可以按授权调整节点和审批分支。 |
| [cored-self-update](workflows/cored-self-update-design.md) | 对象声明 | 比较运行版本与发布基线。需要升级时等待审批，版本一致或无法比较时归档。验收异常按 rollback 分支处理，只有复核版本和健康结果后才能确认恢复。 |
| [cored-bug-report](workflows/cored-bug-report-design.md) | 对象声明 | 接收运行故障，判断是否需要上报。只有 report 分支提交，ignore 直接归档。外部操作以执行回执为准。 |
| [workflow-bug-autofix](workflows/workflow-bug-autofix-design.md) | 对象声明 | 先检查失败运行及证据，再诊断、按权限处理并分轮复查。记录每轮健康检查结果，禁止盲目重放带副作用的操作。 |
| [workflow-design-loop](workflows/workflow-design-loop-design.md) | 对象声明 | 按设计核对计划进度与验收证据。每轮记录缺口、受阻原因或结果，下一次调度重新检查。单次报告不能替代验收。 |
| [main-codex-development](workflows/main-codex-development-design.md) | 对象声明 | 接收上游事件和计划项。审批通过后由 Agent 处理，阻塞或审批拒绝进入失败。提交、验证和部署分别核对各自的证据。 |
| [default-task](workflows/default-task-design.md) | Go 基础表 | 普通任务经分析、计划、审批、执行、验证后报告。只有目标为 default-task 且事件为 ChatTaskSubmitted 时才使用对话专用序列，跳过 AwaitingApproval。写权限和运行限制仍然生效。 |

另有独立的 [runtime-artifact-cleanup](workflows/runtime-artifact-cleanup-design.md)。

## 实例示例

示例按各自 YAML 逐边展开，不会随阅读或文档同步自动安装。开发循环和开发执行流程各有同名出厂说明与实例示例，按来源分节阅读。

- [agent-release](workflows/agent-release-design.md)
- [builtin-devops-core](workflows/builtin-devops-core-design.md)
- [core-system-developer-loop](workflows/core-system-developer-loop-design.md)
- [daily-page-audit](workflows/daily-page-audit-design.md)
- [forkbind-install](workflows/forkbind-install-design.md)
- [gh-issue-trigger](workflows/gh-issue-trigger-design.md)
- [hostsync-gate](workflows/hostsync-gate-design.md)
- [self-upgrade](workflows/self-upgrade-design.md)
- [verify-vlm-frontend](workflows/verify-vlm-frontend-design.md)
- [workflow-session-analysis](workflows/workflow-session-analysis-design.md)
- [fio-market-issues](workflows/fio-market-issues-design.md)
- [wf-fio-market-issues](workflows/wf-fio-market-issues-design.md)
- [chat-page-self-check](workflows/chat-page-self-check-design.md)
