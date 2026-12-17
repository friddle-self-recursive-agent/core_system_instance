---
name: agent-release-design
docType: WorkflowDesign
scope: devops
ownerRefs: [{kind: Workflow, name: agent-release}]
tags: [domain:devops, workflow:agent-release]
---
# agent-release 功能设计总览

> 声明权威 = workflow `agent-release` YAML（scope=global，resourceVersion 7）。本文只写功能设计：目的、背景、流程与要点，不复制声明字段。

## 1. 目的

agent-release 是「AI 研发的 agent 产物发版」workflow：把部署侧仓里处于 draft 状态的待发布构建，走一遍构建检查 → 发版裁决 → 审批 → 构建 → 验证 → 灰度上线路径，最后归档发版报告。它解决的问题是：developer-system 持续产出代码与文档之后，「什么时候算一个可以发的版本、发了之后怎么确认安全」缺一条自动化的发布主干。

## 2. 背景

- **定位（声明层模具）**：`enabled: false`、`undeletable: false`——声明层先立模具，实例化后按需启用，不抢占内置主干 workflow。
- **双入口设计动因**：① 事件入口 `DocApplied`（docTypes=ImplDoc/VerifyDoc）——业务 agent 相关代码合并/文档入库即触发构建检查，发布紧跟研发节奏；② 定时入口 `timer 6h`（cron `0 */6 * * *`）+ logSource collector（connectops-gh `release-list`，query `repo:<部署侧仓> draft:true`）——定期巡检是否有滞留的 draft release，漏检的由 `autoDevelopOnMissing` 兜底拉出处理任务。
- **模型分层**：release-judge 与 approval-gate 用 reasoning-tier（高智商裁决），plan 用 standard-tier，build-check/build/verify/rollout/report-archive 均降为 flash-tier——发版判断贵、执行动作便宜。
- **规则**：globalRuleRefs=[rule/rule_eng, rule/rule_doc, rule/rule_pub]，发布面向公开发布规范。

## 3. 大致流程

相位链（按 nodeMapping 中节点顺序，节点名与声明一致）：

```
入口（DocApplied 事件 / 6h timer 巡检 draft release）
  → build-check（Idle 进：检查待发布构建是否就绪，flash-tier 轻检）
  → release-judge（裁决是否值得发版/是否可发）
  → approval-gate（mode=agent 审批闸）
  → plan（standard-tier 制定发布计划）
  → build（flash-tier 执行构建）
  → verify（flash-tier 发布后验证）
  → rollout（灰度上线，deploy-system 参与）
  → report-archive（发版报告归档）
```

每相位一句人话：

- **build-check**：DocApplied 入库或定时巡检命中后，先轻量确认「有没有一个待发布的构建」。
- **release-judge**：reasoning-tier 判这个 draft 构建值不值得发、能不能发。
- **approval-gate**：`approval.mode=agent` 审批闸，发布是高风险动作，不放无闸直发。
- **plan**：拟发布计划（版本、范围、灰度步骤）。
- **build / verify / rollout**：构建 → 验证 → 灰度上线，执行段全部 flash-tier，服务面 involved=[developer-system, deploy-system]。
- **report-archive**：发版报告落档收尾。

### 引用关系

```
developer-system（研发产物：DocApplied / TaskStateChanged 日志源）
        ↓ 触发 / 巡检
agent-release（发布主干）→ deploy-system（rollout 落地）
```

本 workflow 与 builtin-devops-core 平级互补：builtin-devops-core 管「修一件事」的开发流程本体，agent-release 管「把攒好的产物发出去」；不内联引用开发流程本体，发布链自持。

## 4. 要点

- **触发面**：双入口——事件 `DocApplied`（minLevel=info，docTypes=[ImplDoc, VerifyDoc]，entryPoint 落在 build-check/Idle）+ 定时 `6h` 巡检（triggers.timer 与 logSource.timer 同参，双声明）。日志源只订阅 developer-system 的 DocApplied/TaskStateChanged，keywordMatch="agent-release"。
- **审批**：`approval.mode=agent`（agent 自动审批），approval-gate 节点用 high tier——发版裁决与审批同权重。
- **幂等/去重**：`ingest.dedup.window=15m`——同仓短窗口内的重复事件合并；`ingest.group.by=repo, max=10`——按仓分组批量处理，避免逐提交反复走发版链。
- **失败路径**：巡检发现 connector/骨架缺失时 `autoDevelopOnMissing: true` 拉出开发任务兜底（自愈入口）；声明中未见独立 retry 回路，失败承接依赖引擎既有 onFailed/backoff 机制，启用实例化时需确认。
- **引用关系**：connector=connectops-gh（GitHub/部署侧仓交互）；services involved=[developer-system, deploy-system] mode=act；上游是研发产物面（developer-system），下游是部署面（deploy-system），与 builtin-devops-core、core-system-developer-loop 无直接引用边。
- **已知坑**：① 当前 `enabled: false`，一切流程描述均为模板态，未实例化验证；② collector query 中 `<部署侧仓>` 为占位符，实例化时须填实；③ 双定时声明（triggers.timer 与 logSource.timer）语义一致但需实例化后确认不双触发。
