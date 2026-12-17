---
name: gh-issue-trigger-design
docType: WorkflowDesign
scope: devops
ownerRefs: [{kind: Workflow, name: gh-issue-trigger}]
tags: [domain:devops, workflow:gh-issue-trigger]
---
# gh-issue-trigger 设计文档

> 权威 YAML：`I/examples/workflows/gh-issue-trigger.yaml`（本文档只描述设计，不替代声明）。
> 开发流程本体契约：`systems/devops/docs/builtin-devops-core-workflow-contract.md`。

## 1. 目的

gh-issue-trigger 是 GitHub Issue 的**批量研判→派发修复→聚合汇总回帖**闭环：定时/事件驱动的入口把未 close 的 Issue 拉成一批，一次研判产出 fix/defer 计划，派发多条修复子流程（每条引用开发流程本体实际执行），最后逐 Issue 回帖、把修复分支聚合汇总提交。它只保留 issue 特有的触发面与回帖面，开发/验收/发版不重复声明。

## 2. 背景

- **2026-12-03 重构（用户裁决）**：「builtin-devops-core 是开发流程。然后 gh-issue-trigger 依赖它。然后 core-system-developer-loop 依赖它。」执行段整体引用 builtin-devops-core，不再逐节点声明。
- **judge 防重复派发（issue #40）**：batch-judge 的 briefing 由执行面注入「处理状态清单」——判据为修复链回帖标记与在途派发锚 `fanout:<parent>:<issue>`。双层闸：①展示层 handled 项默认 defer；②机械层 judge 仍判 fix 但理由无 re-fix 形态 → 收敛回 defer。防止同一 Issue 被反复派发修复。
- **2026-11-28 用户裁定**：builtin workflow 自动审批缺省（规则 23）；全链已运行落地（enabled: true）。
- **用户明示**：Issue 修完**不自动关闭**——只回帖留痕，保持 open；Issue 重开=处理状态清零。

## 3. 大致流程

父流程 + 子流程两段拓扑：

```
父流程：
  Idle(gh-issue-fetch 拉取批次) → Analyzing(batch-judge 研判)
    → AwaitingApproval(approval-gate 自动审批) → Planning(fanout-fixes 派发多个子流程)
    → Reporting(merge-results 聚合汇总) → [release 判断边] → Releasing(repo-push)
子流程（每计划项一 run，从 doc-apply 受理，parentRun 锚回填父 run）：
  Idle(受理 sub:plan-item) → Planning(doc-apply 写入)
    → Executing(dev-flow 引用 builtin-devops-core)   [defer 项从 Planning 直达]
    → Feedback(issue-feedback 逐 Issue 回帖)
```

- **Idle / gh-issue-fetch**：connectops-gh `issue-list` 全量拉 open Issue（entryEvents: GhIssueEvent，watch 桥自产，一事件一 run）。
- **Analyzing / batch-judge**：一次分析全部 Issue → 执行计划 WorkflowPlan（fix/defer 项），判据含 rule/issue-judge；`ignore` 边=整批不做≠沉默，全部 defer 项仍派发子流程逐个回帖后由 merge 归档。
- **AwaitingApproval / approval-gate**：mode=agent 自动审批 + DocumentDiff 留痕；Issue 分类明确、修复只涉文档或非破坏性代码且测试全绿时自动批准；删库/权限/生产配置转人工；Rejected → Failed。
- **Planning / fanout-fixes**：unit=workflow 自派发（fanout from plan, key items），每计划项一子 run，join: all——父 run 等全部子流程终态。
- **Reporting / merge-results**：即时查询子流程终态 → 汇总草稿；decision=release 才入发版分支。
- **Releasing / repo-push**：`agent/*` 修复分支并入基线 push（仅 release 判断边可达）。
- **子流程 doc-apply**：计划项写入——fix=修复要点、defer=不做原因。
- **子流程 dev-flow**：**内联引用 builtin-devops-core，entryNode: developer-system**。子流程自己已用 doc-apply 写入，故子 run 从 Executing 切入：开发 → 验收 → 设计图像认证 → 发版 → 收尾。
- **子流程 Feedback / issue-feedback**：实际发送 issue-comment——做了/不做原因都有反馈；无 advance 出边=有意设计，回帖发完即收束（子流程闭环终点）。

## 4. 要点

**触发面**
- 事件：GhIssueEvent（connectops-gh watch 桥自产，新开/重开 Issue 即时进入，一事件一 run）。
- timer：每 1h（cron `0 * * * *`）批量全量扫描未 close Issue；logSource collector `issue-list`（query `state:open label:needs-triage`），缺失时 autoDevelopOnMissing 自举。
- 无独立手动入口；LoopRequested 不订阅（避免 CLI 自循环误触发）。

**publish 路由（R-ENG-23 硬约束——2026-12-09 用户令：文档 publish 必须落对仓库，不再混）**
- 修复产出先判面再 publish：讲「是什么/该是什么」→ push `core_system`；「怎么做/做到没有」→ push `core_system_instance`；可执行代码 → push `core_system_workservice`。
- 一句改动跨两面：拆两份、各进对应仓、互留指针、形态同源（同 commit 窗口跟改）。
- 运行时数据（事件锚/实例绑定/巡检判例/缓存/内网值）不进任何公开仓；用法型驱动与业务实例只进私域 SCM。
- push 前本地门：目标仓 `tools/docs-lint`（概念/实例仓）或 `go test`（workservice）全绿；commit 信息带 issue 锚。

**审批模式**：mode=agent + autoCriteria（maxRiskLevel=low），超险转人工；onEscalate: pause + notify bind-role。

**幂等与去重**：ingest dedup 窗口 10m，按 issue 分组（max 50）；judge 防重复派发双层闸（见 §2，锚 `fanout:<parent>:<issue>`）；brakes：cooldown 5m、maxMutationsPerTick 8、avoidRepeatFix。

**失败路径与重试**：onFailed backoff `30s*2^n`、maxAttempts 3、rollbackPolicy by-step、escalate to root；子流程 Executing 有 `advance → Feedback` 兜底边（子 run 缺席时机械前进不卡死）。verification 三条 required（lint-rules / gh-ci-green GitHub CI 全绿 / design-image 设计图像认证），onFail: retry-develop。外部 GitHub 内容先过 trustGate（code 模式，onReject: ask）。

**与其他 workflow 的引用关系**
- 子流程 dev-flow 节点 → **builtin-devops-core**（entryNode: developer-system，从 Executing 切入）。
- 与 core-system-developer-loop 平级，两者都依赖 builtin-devops-core（其注释记录了这条依赖链）。
- systemBindings（developerSystem/deploySystem）在此处只留档供页面展示，实际执行在 builtin-devops-core，不重复执行。

**已知坑**
- 防重复派发依赖执行面注入处理状态清单；清单缺失时 judge 可能重复判 fix，靠「理由无 re-fix 形态收敛回 defer」兜底。
- 修完不自动关闭 Issue 是用户明示行为，勿「顺手」加自动 close。
- Releasing 仅在 merge-results 判 release 时可达；全部 defer 的批次不会产生 push。
