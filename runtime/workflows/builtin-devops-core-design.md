---
name: builtin-devops-core-design
docType: WorkflowDesign
scope: devops
ownerRefs: [{kind: Workflow, name: builtin-devops-core}]
tags: [domain:devops, workflow:builtin-devops-core]
---
# builtin-devops-core 功能设计总览

> 本文是「给人看的功能设计总览」：只讲目的、背景、流程与要点。声明面细节（入口事件、节点形态、校验规则、前置缺口）以 [builtin-devops-core-workflow-contract.md](builtin-devops-core-workflow-contract.md) 为权威，本文不重复。

## 1. 目的

builtin-devops-core 是 devops 域的「开发流程本体」：一条从设计 → 审批 → 开发 → 验收 → 发版的相位机主干，回答「一件事被判定值得修之后，怎么走到上线收尾」。它本身不负责「何时看、看什么」——那是各触发面 workflow 的事；它只提供可被引用的执行主干。上游判定面与下游执行面都通过子 workflow 引用（unit=workflow + entryNode）挂到这条主干上，避免每个 workflow 各自复制一套开发节点。

## 2. 背景

- **演进**：devops 域最初只有零散的 judge/开发动作；2026-11-29 落定「阶段 2 + 阶段 3」设计（`devops-service-design.md` §2.1/§2.2/§3），把开发流程收敛为一条声明面主干，契约文档同步落位。
- **用户裁决**：「builtin-devops-core 是开发流程。然后 gh-issue-trigger 依赖它。然后 core-system-developer-loop 依赖它」——执行段整体下沉到本 workflow，触发面只保留监听/判断/审批/写入，并通过 §1.4 子 workflow 引用切入。
- **定位**：devops/system.yaml 中以 `builtin-default` tier 出厂注册（enabled: true、undeletable: true、节点可配）；执行单元只用既有三型 connectops/agent/service，gate 是控制节点非执行单元、零新形态。

## 3. 大致流程

相位链（引用自契约 §3，A/B 双路）：

```
event-bind(gate, 5 entryEvents) ──→ agent-judge(judge-devops)
   ├─ [proposal/worth_fixing] A 路（修复主线）：
   │     Planning(写入/设计) → AwaitingApproval(approval-gate)
   │        ├─ ApprovalGranted → Executing(developer-system) → Verifying(verify)
   │        │     → Deploying(deploy-system) → Reporting(finish)
   │        └─ ApprovalRejected → Failed
   ├─ [up] B 路（启动主线）：
   │     Upgrading(service-up) → Watching(watch)
   │        ├─ 连续 3 次采样全 ok → Reporting(finish)
   │        ├─ watch-fail → 回灌 agent-judge（Analyzing，maxRounds=3）
   │        └─ 3 轮到顶 escalate → Failed（pause + dedup）
   ├─ [close|blacklist|bind|ignore] → Reporting(finish)
   └─ 交叉：branches.cross=true, maxParallel=2, order=[proposal, up]
```

每相位一句人话：

- **event-bind（Idle 入口 gate）**：五个入口事件（inspection-hang / ServiceAbnormal / MetricThreshold / ReconcileTick / SrePageRequested）统一落到 judge 前的控制节点。
- **agent-judge（Analyzing）**：rule/issue-judge 规则驱动，输出 proposal / up / close / blacklist / bind / ignore / worth_fixing 等分支，可两分支并行。
- **Planning**：A 路落修复提案与文档稿（计划/设计）。
- **AwaitingApproval**：复用 core-system-developer-loop 同名 approval-gate（mode=agent + DocumentDiff 留痕），提案必经审批闸，不直接入库。
- **Executing / Verifying / Deploying**：developer-system 开发、verify 验收、deploy-system 发版，三者均为 unit=service（内部 agent 执行，contextPassing 必传上一轮上下文）。
- **Upgrading / Watching**：B 路启动 devops 服务并连续采样观测。
- **Reporting**：finish 收尾归档；失败/升级统一落 Failed。

### 子流程引用关系（谁在用它）

```
gh-issue-trigger ──────────────┐
core-system-developer-loop ────┤ unit=workflow 内联引用
（entryNode 各按需切入，如 plan-design=从设计相位切入）→ builtin-devops-core
```

core-system-developer-loop 的 dev-flow 节点以 `entryNode: plan-design` 切入（子 run 从设计/规划开始，跳过重复写入与重复审批）；daily-page-audit 等审计触发面同理引用而非自建开发节点。

## 4. 要点

- **触发面**：五个入口事件同集声明于 `spec.triggers.events` / `entryPoints[].events` / `logSource.events`（契约 §2）；inspection-hang 带 10min 宽限（从 cored ready 起算）与 `dedup=<workflow>:<reason>`。
- **审批**：仅 A 路一道闸；闸是既有 approvalGate adapter（human/agent/auto + fallback）的复用，`reuseRef` 只是声明面标注。
- **幂等/去重**：事件级 dedup 键 `<workflow>:<reason>`，同因刷新不新建 run；escalate 也走同一 dedup 契约。
- **失败路径**：A 路审批拒绝 → Failed；B 路 watch 失败回灌 judge 最多 3 轮，到顶 Escalate（action=pause）；`onFailed` 由既有 backoff/rollbackPolicy 承接。
- **引用关系**：本 workflow 是被引用方，不反向依赖具体触发面；引用方通过 entryNode 选择切入点，自身已有的写入/审批节点不会被子 run 重跑（单闸原则）。
- **已知坑**（详见契约 §5/§6）：judge scheme 扩展、runner.go 硬编码、inspection-hang 等事件词注册、builtin 注册均属「声明面已备齐、实现未接线」的前置项；gate 三个名字（event-bind/approval-gate/finish）都是 unit=gate 控制节点，勿当新执行单元。
