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
- **审批兜底**：自带 mode=agent 自动审批（autoCriteria「任务验收条件满足且单测全绿时自动放行」、maxRiskLevel=low），使单条任务链无需外挂审批闸即可独立收敛。
- **执行面**：services.involved=[self-recursive-core]（引擎自身递归面），mode=act；connector: connector-ops/default-task。所有相位 unit=agent/connectops，executor=inner 由引擎内置 agent 实际执行。

## 3. 大致流程

单链直线，无派发、无子流程（7 相位）：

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
- Verifying 用的是 connectops-code-audit 机器审核，不含实际探针/设计图像认证——需要完整验收证据链的任务应走 builtin-devops-core 引用链，而非本链。
- 任务驱动型单链，没有 fanout/join 语义；批量并行需求应在上游派发多个任务，而不是改本声明。


## 5. v2 重设计（2026-12-10 用户令）：chat 直达通道——临时任务免审批

> 用户原话归纳：「default-task 就是 chat 简单对话后直接执行任务。这种没有文档可以处理，属于临时性任务，按这个设计重新设计 workflow，至少审批是避免了。」

### 5.1 触发面扩展：chat M2 直达
- chat 模式 M2（task，#443 ChatMode）判定的任务经 `workflows.onTask` 挂钩直触本链——事件形态新增 `ChatTaskSubmitted`（session 锚 + routeRecord 携带：type/tags/system/标题，见 #443 ⑬ 路由 scheme）；TaskStateChanged / ProposalApproved 既有触发保留。
- **临时任务语义**：无设计文档可处理、单会话生命周期内交付——不进 builtin-devops-core 引用链，不要求文档前置。

### 5.2 免审批：AwaitingApproval 相位退役（chat 直达路径）
- 新增相位序列 `chat-direct`：`Idle → Analyzing → Planning → Executing → Verifying → Reporting`——**无审批闸相位**。
- 免审的安全性兜底（不靠审批靠闸）：
  - brakes 照常（cooldown/maxMutationsTick）——超限 defer 不硬顶；
  - 写面（Apply/触发/审批动作）仍走各自既有闸（审批闸是写面属性，不是 run 相位属性）——免审免的是「人工放行 run」，不免写面纪律；
  - maxRiskLevel 仍声明 low；超险操作（生产数据删除/高敏权限）在工具面被拒，形态显式。
- 既有 `AwaitingApproval` 路径保留给**非 chat 入口**（TaskStateChanged 老触发）——两相位序列并存，按触发源选择：ChatTaskSubmitted→chat-direct，其余→经典链。废弃时机：chat 直达稳定后用户裁定。

### 5.3 与经典文档更新链的关系（见 6）
chat 临时任务不产文档；若会话中产出了文档（M3），走经典更新链（§6），不混用本通道。

## 6. 经典文档更新链（chat M3 必备，2026-12-10 用户令）

> 用户原话归纳：「经典 workflow 盯文档是否编辑过，编辑过自动判断是否要更新代码 [CodeDiffReport]，然后再走 builtin-devops-core——这是核心 workflow 功能。chat 也要支持经典更新文档模式；chat 中文档触发编辑界面要好好设计。」

### 6.1 链路
```
chat M3 会话改文档（doc-edits → Draft → 审批 → DocApplied Apply）
  → DocWatch（盯 DocApplied，Relevance ≥ rebuildThreshold 的关联面标记 dirty）
  → CodeDiffReport（自动判断：文档变更是否需要代码跟进——diff 面扫描 + 影响面分析，产出报告对象）
  → 需要跟进 → 内联引用 builtin-devops-core（既有核心链，不改）
  → 不需要 → 归档注记（判断依据留痕）
```
- 触发形态：DocApplied（已有）+ CodeDiffReport 对象（报告=文档↔代码影响面 diff 结论 + 建议 action 清单）。
- 「自动判断」= unit=agent 节点（modelTier=high），输入=文档 diff + 关联代码索引（contextidx）；结论两值：needs-code-update / no-code-impact，均入库可查。

### 6.2 chat 编辑界面设计要点（M3）
- 会话内改文档默认走**渲染视图**（R-UX-4）：所见=渲染成品，「编辑」显式切换源文/字段卡双态；
- Draft 产出即内联 diff 预览（±对照，折叠长上下文，长行折行已修）；
- 提交即看到：审批态 + DocApplied 后的 CodeDiffReport 进展锚（「代码影响面分析中 → 结论：需要/不需要更新代码 → builtin-devops-core 链接」）——用户在 chat 里能看到文档改动引发的下游全链；
- 免打扰边界：属性类回整自动免审（R-CTX 口径），内容级检查重+人审闸不变。
