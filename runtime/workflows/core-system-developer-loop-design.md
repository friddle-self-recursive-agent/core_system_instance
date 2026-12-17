---
name: core-system-developer-loop-design
docType: WorkflowDesign
scope: devops
ownerRefs: [{kind: Workflow, name: core-system-developer-loop}]
tags: [domain:devops, workflow:core-system-developer-loop]
---
# core-system-developer-loop 设计文档

> 权威 YAML：`I/examples/workflows/core-system-developer-loop.yaml`（本文档只描述设计，不替代声明）。
> 开发流程本体契约：`systems/devops/docs/builtin-devops-core-workflow-contract.md`。

## 1. 目的

core-system-developer-loop 是 core_system 仓库自我迭代的**总触发面**：负责「何时看、看什么、值不值得修、谁批」，把日志/异常/文档变更等各类信号收敛成经过审批的修复要点，再交给开发流程本体执行。它本身不声明开发/验收/发版节点——执行段整体内联引用 builtin-devops-core。

## 2. 背景

- **2026-12-03 用户裁决**：「builtin-devops-core 是开发流程。然后 gh-issue-trigger 依赖它。然后 core-system-developer-loop 依赖它。」重构后本 workflow 只保留触发面，开发/验收/发版不再逐节点重复声明（此前是双份声明、双份维护）。
- **2026-11-27 裁决仍有效**：执行单元三型 connectops/agent/service（gate=控制节点非执行单元，旧 session 形态退役）；验收=developer-system 的 Agent 验收 session（op: acceptance）；节点拓扑可加删（immutableNodes: false，走 draft→apply）。
- **引用点选 plan-design 而非 doc-apply/developer-system**：本 workflow 自己的 doc-apply 节点已在 Planning 相位完成写入（入口 2 直接落在它上面），子 run 再重跑写入=同一份修复要点写两次；审批闸只要一道——事件入口已过 approval-gate，文档入口由子 run 内的 approval-gate 兜住（mode=agent 自动审批 + DocumentDiff 留痕），不会双闸。
- **出厂态**：`enabled: false`（声明层模具），core-system 实例自我迭代时显式置 true；`undeletable: true`（builtin 标记）。

## 3. 大致流程

相位链（触发面 4 节点 + 1 个开发流程引用节点 + 1 个收尾节点）：

```
Idle(log-event 监听) → Analyzing(agent-judge 判断/产出 BugDoc) → AwaitingApproval(approval-gate 审批)
  → Planning(doc-apply 写入) → Executing(dev-flow 引用 builtin-devops-core，嵌套子 run)
  → Reporting(report-archive 父级总结与状态回写)
```

- **Idle / log-event**：监听 core_system 运行期日志与事件（BugReport、MetricThreshold、ExternalChanged、ReconcileTick、LoopRequested），logSource + connectops-log-collector（collect-logs，query `level>=error`）拉取过滤；该 ConnectorOps 缺失/骨架态时 `autoDevelopOnMissing` 自动拉出代码开发任务。
- **Analyzing / agent-judge**：Agent 判断（op: judge-issue），决定 worth_fixing 或 ignore（ignore 直达 Reporting，只归档不打扰执行段）；异常可产出 BugDoc。
- **AwaitingApproval / approval-gate**：审批闸（unit=gate，op: approval-check）。mode=agent：单模块非破坏性代码或文档修改、不涉及高敏权限与生产数据删除时自动批准，其余转人工；ApprovalRejected → Failed。
- **Planning / doc-apply**：把修复要点写入（op: apply-doc）。也是入口 2 的落点（DocApplied 事件直接切入）。
- **Executing / dev-flow**：**内联引用 builtin-devops-core，entryNode: plan-design**。子 run 从 Designing 切入：计划与设计 → 审批 → 开发 → 验收 → 设计图像认证 → 发版 → 收尾；嵌套 run 带 parentRun 锚，子 run 全部终态后 fanout-complete 续行。
- **Reporting / report-archive**：子 run 已归档，本节点只做父级总结与状态回写（regression：BugDoc invalidate + ServiceInstance.status.phase = InSync）。

## 4. 要点

**触发面**
- 事件：BugReport / MetricThreshold / ExternalChanged / ReconcileTick / LoopRequested（minLevel=info）→ 入口 1（log-event，从头走判断与审批）；DocApplied（docTypes: Goal, Desc, Rule, WorkflowDesign, CodeDesign, DeployDesign, BugDoc, Workflow）→ 入口 2（doc-apply，直接写入，审批由开发流程内的闸兜住）。
- timer：10m（resync 10m），定时巡检。

**审批模式**：mode=agent + autoCriteria（非破坏性小改动自动批，maxRiskLevel=low），高敏场景转人工；onEscalate: pause + notify bind-role。

**幂等与去重**：ingest dedup 窗口 5m，按 service 分组（max 20）；brakes：cooldown 2m、maxMutationsPerTick 10、avoidRepeatFix 防重复修同一问题。

**失败路径与重试**：onFailed backoff `30s*2^n`、maxAttempts 3、rollbackPolicy by-step、escalate to root；熔断 circuitBreaker maxConsecutiveFailures=3 → escalate，cooldown 30m。验证 verification 四条 required（lint-rules / unit-tests / live-probe / design-image），onFail: retry-develop 打回开发。外部内容先过 trustGate（connectops-code-audit/verify-external，onReject: ask）。

**与其他 workflow 的引用关系**
- dev-flow 节点 → **builtin-devops-core**（entryNode: plan-design，子 run 从 Designing 切入）。
- builtin-devops-core 的声明注释把本 workflow 记为其上游依赖之一；gh-issue-trigger 与本 workflow 平级，同样依赖 builtin-devops-core。

**已知坑**
- 出厂 enabled=false，忘开则整链不跑（模板态门禁拦截 run 不落）。
- 入口 2 不设二次审批闸是刻意设计（避免双闸）；若把引用点改回 doc-apply 会导致写入重复与 planItem 上下文缺席。
- logSource collector 为骨架态时依赖 autoDevelopOnMissing 自举，首次冷启可能先跑一轮「开发采集器」。
