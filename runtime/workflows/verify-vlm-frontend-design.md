---
name: verify-vlm-frontend-design
docType: WorkflowDesign
scope: devops
ownerRefs: [{kind: Workflow, name: verify-vlm-frontend}]
tags: [domain:devops, workflow:verify-vlm-frontend]
---
# verify-vlm-frontend 功能设计总览

> 声明权威 = workflow `verify-vlm-frontend` YAML（声明模具，issue #69，2026-11-29 用户令；resourceVersion 6）。本文只写功能设计：目的、背景、流程与要点。

## 1. 目的

verify-vlm-frontend 解决「前端改动怎么验收」的问题：凡涉及前端（web/src/**、core_system/web/**、UI 文案/布局词形）的修复，其 verify 相位强制走「起渲染面 → chrome-driverless 截图 → VLM 逐条判定 → 验收报告落库」四步，用视觉证据代替「代码改了就算改了」的口头验收。它是一个声明模具：复用既有 verify（Verifying）+ report-archive（Reporting）通道，不新建相位、不抢占内置主干 workflow。

## 2. 背景

- **动因（issue #69）**：此前前端修复靠代码 review 与 lint 通过即验收，渲染层是否真的生效无人确认。2026-11-29 用户令：前端改动的 verify 相位必须「起渲染面→截图→VLM 逐条判定→验收报告落库」，判定 fail 走既有 `retry-develop` 回路回 #39 修复闭环。
- **验收报告定位裁决**：验收报告 = AcceptanceDoc **运行时临时文档**——不入 doc-apply/PlanDoc/ImplDoc 核心循环、不占 mandatory、不导出（R-VLM-9）。因此入口 docTypes 刻意不含 AcceptanceDoc，避免运行时临时文档反向触发 doc-apply 入口造成自循环。
- **边界约束**：D/core/scheme.yaml 全局禁改，本模具只声明词形；AcceptanceDoc kind 注册待主 agent 统一落位。复用 connector-ops/core-system-developer-loop，不新增连接器。
- **规则载体**：globalRuleRefs 挂 [rule/rule_eng, rule/rule_doc, rule/rule_ux] + 规则文档 `systems/builtin/developer-system/verify-vlm-frontend.md` / `verify-vlm-report.md`。

## 3. 大致流程

相位链（两个相位，复用既有通道）：

```
DocApplied（docTypes=[ImplDoc, VerifyDoc]，前端改动）
  → developer-system（Executing：修复执行）
  → verify（Verifying：验收，verification.conditions 四条 required）
       ├─ 全过 → 通过（既有 verify gate 放行）
       └─ 任一 fail → retry-develop（回 #39 修复回路，回到 developer-system）
```

verify 相位四条 required 条件（缺一即卡）：

1. **lint-rules**（kind=code）：connectops-code-audit 代码 Lint 与规则审核；
2. **vlm-screenshot**（kind=probe）：起渲染面 → chrome-driverless（127.0.0.1:9223）逐屏截图；
3. **vlm-verdict**（kind=agent）：VLM 判定改动是否真实生效，逐条 ok|fail + 理由 + 证据；
4. **vlm-acceptance-doc**（kind=agent）：验收报告落库（AcceptanceDoc runtime，同名幂等 `acceptance-run<N>`）。

每相位一句人话：

- **developer-system（Executing）**：既有修复链执行前端改动，contextPassing 必传上一轮 planItem/judge/issue 上下文。
- **verify（Verifying）**：lint 先过 → 截图取证 → VLM 对照判定 → 报告落档；任一条 fail 即 `retry-develop` 打回重修。

### 引用关系

```
core-system-developer-loop / builtin-devops-core 的前端修复链
        （前端改动经既有修复链进 verify）
verify-vlm-frontend（声明模具：改造 verify 相位语义）
        fail → retry-develop 回 #39 修复回路
```

本模具不引入新相位机：相位仍是 Executing → Verifying，只是 Verifying 的验证条件被四条 required 条件具体化。纯后端改动不强制截图（entryPoints 描述明示）。

## 4. 要点

- **触发面**：事件 `DocApplied`（minLevel=info），entryPoint 落在 developer-system/Executing；docTypes=[ImplDoc, VerifyDoc]，**不含 AcceptanceDoc**（R-VLM-9 防自循环）；timer 关闭。仅前端改动命中，纯后端不强制截图。
- **审批**：`approval.mode=agent`，autoCriteria=「非破坏性前端改动、截图与 VLM 判定证据齐全时自动放行；涉及高敏权限或生产数据转人工」，maxRiskLevel=low。
- **幂等**：验收报告以同名 `doc-write:AcceptanceDoc/global/acceptance-run<N>` 幂等落库；运行时临时文档不进核心文档循环，不产生二次触发。
- **失败路径**：`verification.mode=both` + `onFail=retry-develop`——四条 required 任一 fail 即打回 developer-system 重修，复用 #39 既有修复回路，不新建重试机制。
- **引用关系**：connector 复用 core-system-developer-loop 的连接器；services involved=[developer-system] mode=act；作为 verify 相位模具被前端修复链（developer-loop / builtin-devops-core 主干）间接承载。
- **已知坑**：① `enabled: false` 模具态，实例化后按需启用；② chrome-driverless 依赖本机 127.0.0.1:9223 服务在线，起渲染面失败=验收卡死；③ AcceptanceDoc kind 尚未在 scheme 注册（scheme.yaml 全局禁改），落位前验收报告的持久化形态待定；④ VLM 判定质量依赖截图覆盖度（逐屏），漏屏即漏判。
