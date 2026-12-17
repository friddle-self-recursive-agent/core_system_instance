---
name: daily-page-audit-design
docType: WorkflowDesign
scope: devops
ownerRefs: [{kind: Workflow, name: daily-page-audit}]
tags: [domain:devops, workflow:daily-page-audit]
---
# daily-page-audit 设计文档

> 权威 YAML：`I/examples/workflows/daily-page-audit.yaml`（本文档只描述设计，不替代声明）。
> 开发流程本体契约：`systems/devops/docs/builtin-devops-core-workflow-contract.md`。

## 1. 目的

daily-page-audit 每天一次对全站功能页面做设计符合度审计：枚举页面 → 逐页截图并对照设计文档/设计图判定 → 汇总不满足项 → 引用开发流程修复并验证。它是**审计触发面**，不是开发流程本体——修复与验证一律引用 builtin-devops-core。

## 2. 背景

- **2026-12-03 用户令**：「用 timer 每天审计一次所有功能页面。其中设计不满足要求的触发 builtin-devops-core 进行修复并验证。」
- **判据来源（设计符合度不是轮脑袋）**：① 设计文档（WorkflowDesign / ImplDoc / 各 system 的 desc·goal 页面契约段）；② 设计图（文档内嵌图 / docs/**/design/ 同名屏图，R-DIM-1 配对口径）；③ 实拍（chrome-driverless 127.0.0.1:9223 逐屏截图，R-DIM-2）；④ 判定（VLM 逐项 ok|fail + 理由 + 可指认证据，R-DIM-3），fail 即「不满足要求」。
- **页面清单不手写**：来源=控制台路由表（web/src/main.js routes）+ 各 scope 声明的页面（system.yaml pages 段）并集去重——新增页面自动纳入，否则审计永远漏新页。
- **2026-12-04 执行面缺口收口**：此前 enumerate-pages/triage/audit-report 是 unit=agent+executor=dsh，引擎只执行 executor=inner，节点落点即空运行。收口后 enumerate-pages / audit-pages / triage 改为实际执行（audit-pages=引擎内置 nodeExecute 动作 page-audit，这条链自己就能跑完，不再依赖 dsh 会话）；VerifyReport 输出契约进 scheme（用户令：不再裸 JSON），形状由 kind: VerifyReport 校验。
- **触发面修正**：不再订阅 LoopRequested 以外的自循环冒烟事件——自循环冒烟不应等于一次全站审计（原声明会让每次 CLI loop 都误触发本链）。保留 LoopRequested 作人工点火通道。

## 3. 大致流程

```
Idle(enumerate-pages 枚举页面) → Analyzing(audit-pages 逐页审计→VerifyReport)
  → Planning(triage 汇总不满足项→WorkflowPlan)
      ├─ [all-compliant 判断边] → Reporting（全合规直达，不打扰开发流程）
      └─ advance → Executing(dev-flow 引用 builtin-devops-core，嵌套子 run)
                        → Reporting(audit-report 审计报告)
```

- **Idle / enumerate-pages**：枚举功能页面（控制台路由表 + 各 scope 声明页面并集去重），产出 PlanDoc。
- **Analyzing / audit-pages**：nodeExecute 内置动作 page-audit——起渲染面（CDP）→ 逐路由截图 + 量化指标 → 规则判定（白屏/溢出/裁切/小字/运行时报错）+ VLM 判定设计符合度 → 逐项 ok|fail，产出 VerifyReport（模板 VerifyReport/global/builtin-verify-report）。
- **Planning / triage**：读 VerifyReport，汇总不满足项 → 修复计划 WorkflowPlan（逐页逐项，带证据与差在哪）。
- **Executing / dev-flow**：**内联引用 builtin-devops-core，entryNode: developer-system**。子 run 从 Executing 切入：开发 → 验收 → 设计图像认证 → 发版 → 收尾。审计产物「哪几页不满足、差在哪」已等价于写入后的修复要点（triage 节点完成了 doc-apply 的活），故不从 doc-apply 切入。
- **Reporting / audit-report**：审计报告（合规页 N / 不满足页 M / 修复结果）。

## 4. 要点

**触发面**
- timer：每天 03:00（cron `0 3 * * *`，interval/resync 24h；低峰时段，与 devops 巡检 10m 轮正交）。
- 事件：LoopRequested（人工点火跑一次，入口 enumerate-pages）。

**审批模式**：审计阶段只读不批；修复批由 builtin-devops-core 的审批闸判（单模块非破坏性改动、验收证据齐全则自批，删数据/权限/生产配置转人工）。maxRiskLevel=low。

**幂等与去重**：brakes cooldown 12h（一天一趟，冷却收紧防重复点火）、maxMutationsPerTick 6、avoidRepeatFix；VerifyReport 入库走声明模板，同名幂等。

**失败路径与重试**：onFailed backoff `30s*2^n`、maxAttempts 3、rollbackPolicy by-step、escalate to root；onEscalate: pause + notify bind-role。verification 两条 required（lint-rules / design-image 设计图像认证），onFail: retry-develop 打回开发。外部内容过 trustGate（onReject: ask）。

**与其他 workflow 的引用关系**
- dev-flow 节点 → **builtin-devops-core**（entryNode: developer-system，从 Executing 切入）。
- 与 gh-issue-trigger、core-system-developer-loop 同为 builtin-devops-core 的上游触发面。
- 复用 systems/builtin/developer-system/verify-design-image.md 规则与 chrome-driverless（127.0.0.1:9223）截图设施。

**已知坑**
- 全部页面合规时走 all-compliant 判断边直达报告——审计的价值是「有问题才修」，勿删该边。
- audit-pages 的 routes 参数是「必须项兜底」，真实页面清单以 enumerate 从已渲染控制台抓到的为准。
- 旧 executor=dsh 节点形态会导致引擎空运行，勿回退。
