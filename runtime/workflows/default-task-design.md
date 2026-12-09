---
name: default-task-design
docType: WorkflowDesign
scope: devops
ownerRefs: [{kind: Workflow, name: default-task}]
tags: [domain:devops, workflow:default-task]
---
# default-task 设计文档

> 权威 YAML：`I/examples/workflows/default-task`（builtin 声明；本文档只描述设计，不替代声明）。

## 1. 目的

default-task 是引擎的**内置默认任务 workflow**：任何进入引擎的任务请求（TaskStateChanged / ProposalApproved 事件）都由它承接，走一条最通用的「分析 → 规划 → 审批 → 执行 → 验证 → 归档」直线链。它是 builtin 注册面（core/origin: builtin，undeletable: true，出厂 enabled: true），也是其他自定义 workflow 之外的兜底执行通道。

## 2. 背景

- **定位**：engine 内置面（metadata.tags: workflow/kind + engine/surface，importance 60），不做特定领域假设——不像 gh-issue-trigger（Issue 闭环）或 daily-page-audit（页面审计）那样绑定触发源与产物形状。
- **审批兜底**：自带 mode=agent 自审批（autoCriteria「任务验收条件满足且单测全绿时自动放行」、maxRiskLevel=low），使单条任务链无需外挂审批闸即可独立收敛。
- **执行面**：services.involved=[self-recursive-core]（引擎自身递归面），mode=act；connector: connector-ops/default-task。所有相位 unit=agent/connectops，executor=inner 由引擎内置 agent 真执行。

## 3. 大致流程

单链直线，无扇出、无子链（7 相位）：

```
Idle(task-idle 待命) → Analyzing(task-analyze) → Planning(task-plan)
  → AwaitingApproval(task-approval 闸) → Executing(task-execute)
  → Verifying(task-verify) → Reporting(task-report 总结归档)
```

- **Idle / task-idle**：任务待命，等 TaskStateChanged / ProposalApproved 事件进入。
- **Analyzing / task-analyze**：需求与上下文分析（modelTier=high，规则 rule/rule_ctx、rule/rule_doc）。
- **Planning / task-plan**：方案规划（modelTier=high，规则 rule/rule_eng、rule/rule_doc）。
- **AwaitingApproval / task-approval**：审批闸（unit=gate，modelTier=high）；ApprovalGranted → Executing，ApprovalRejected → Failed。
- **Executing / task-execute**：任务执行（modelTier=standard，规则 rule/rule_eng、rule/rule_ux、rule/rule_pub）。
- **Verifying / task-verify**：规则与测试验证——unit=connectops（connectops-code-audit / op: audit），机器审核而非 agent 自述。
- **Reporting / task-report**：总结归档（modelTier=low）。

## 4. 要点

**触发面**
- 事件：TaskStateChanged / ProposalApproved（minLevel=info）。
- timer：声明存在但出厂 `enabled: false`（不做定时重扫；任务驱动的事件足矣）。
- 手动：经引擎任务接口创建任务后由 TaskStateChanged 接入。

**审批模式**：mode=agent + autoCriteria「任务验收条件满足且单测全绿时自动放行」，maxRiskLevel=low；超险按 onEscalate: pause + notify bind-role 转人工。

**幂等与去重**：ingest dedup 窗口 2m，按 task 分组（max 10）；filterLevels: info/warn/error/fatal。

**失败路径与重试**：ApprovalRejected → Failed 终点；onFailed 段与家族其他 workflow 同形（backoff + maxAttempts + escalate to root），失败升级通知 bind-role。

**与其他 workflow 的引用关系**
- **不引用 builtin-devops-core**：default-task 是通用任务链，不是开发流程触发面；「开发流程触发面」一角由 core-system-developer-loop / gh-issue-trigger / daily-page-audit 承担，它们才内联引用 builtin-devops-core。
- scheme.yaml `runtime.workflows.builtin` 注册面包含 default-task（与 core-system-developer-loop 同列）；作为引擎默认通道，可被其他任务面引用或回落。

**已知坑**
- timer 默认关：若指望它定时兜底扫描未完任务，需显式置 enabled。
- Verifying 用的是 connectops-code-audit 机器审核，不含活体探针/设计图像认证——需要完整验收证据链的任务应走 builtin-devops-core 引用链，而非本链。
- 任务驱动型单链，没有 fanout/join 语义；批量并行需求应在上游扇出多个任务，而不是改本声明。
