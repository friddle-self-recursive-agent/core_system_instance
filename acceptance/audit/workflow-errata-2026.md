---
name: workflow-errata-2026
docType: VerifyDoc
scope: core_system/default
ownerRefs: [{kind: ServiceInstance, name: core_system/default}]
labels: {tier: audit}
---
# Workflow 现状勘误账（迁自 core_system concepts/workflow.md——终态制：勘误不进概念正文）

**现状勘误**：①运行时 BugDoc 对象当前借 `kind: Agent`+`docType: BugDoc` 入库（如 `Agent/global/<bug-对象名>`）——scheme 未注册 `BugDoc` kind，属过渡载体，待 scheme 注册 BugDoc kind 后迁正；②`gh-issue-trigger` 权威 YAML 的 doc-apply/report-archive 节点已随执行单元三型把旧 `unit: session` 形态退役为 `agent`；③**自动审批未接线**：`approval.mode: agent` 声明面已有，引擎闸锚只挂不判（<RFC3339> 实证：85 run 挂 AwaitingApproval 无人批，含 09:54 一批 8 个）——规则 23 判决通路待接线；④**执行面空运行实证**：runs 41-43（九相位 converged）sessionId 全空、30s 定时机械推进、无 commit 产出、release .0（15:25:48）早于 run 受理（15:30:30）、#3 回帖系人账号（friddle）代发——**相位机流转=真通路，节点真实执行通路（session 启动/LLM 判决/代码修复/回帖）=缺口**，本批（规则 22/23+子 workflow 形态）接线收口。

> 收口纪律：每条缺口接线后在本账核销该条；全核销后本账删除（R-DOC-10 同款）。
