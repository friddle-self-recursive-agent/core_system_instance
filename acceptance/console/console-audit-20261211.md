# Console 全功能审计与页面设计基线（2026-12-11，build a8b7c37）

> 概念依据：core_system concepts/（scheme/apply/workflow/proposal/task-scheduler/R-DOC-11 等）+ v2.1 PLAN（scheme_define 体系）。
> 审计方式：生产 77（core-agent.tools.yicoson.cn / core-agent.service.code27.cn 双入口）逐页实测截图 + API 实证；发现项全部立案（#466–#471），本文只留结论与基线。
> 分层：本文=实现面审计基线（本仓 acceptance/console/）；概念修订一律回 core_system。

## 1. 逐页判定

| 页面 | 路由 | 判定 | 关键缺口（issue） |
|---|---|---|---|
| 总览 | #/welcome（导航名「总览」） | 基本可用 | 路由/导航词形劈叉（#466）；审批清单与待处理页重复无去重视角 |
| 待处理 | #/approvals | 可用（分组/明细/批准驳回改后批准） | #463 修复后 env-token 全权，批准通路恢复 |
| 任务中心 | #/tasks | 可用（四象限） | 「等人 0」与待处理 10 语义劈叉（#467） |
| 文档（设计文档） | #/designdoc/... | 可用 | 元数据 chip 齐（docType/scope/HEAD/重要度/tag），外链可点；左栏只列 core_design 无作用域分组 |
| 提案 | #/proposals | 可用 | 时间未知+落地无追溯锚（#468） |
| 事件管控 | #/events | 良好 | 类型计数/来源/级别过滤齐；发事件表单在册类型可选 |
| Workflow 详情 | #/wf/<name> | 良好 | 定义/设计文档/相位表/停用闸齐 |
| 对象工作台 | #/obj/<Kind>/<scope>/<name> | 可用 | **上游链面板缺席即隐藏**（#469）；设计追踪 0 条为诚实空态 |
| 文档与资产 | #/docs | 可用 | DocumentDiff 4697 篇混入设计面计数（#470）；优化04（类型全部+计数）未兑现 |
| 事件发布表单 | #/events | 可用 | — |
| devops 工作台首页 | #/devops-home | **重构后形态成立**：对话优先+三类引导问题+知识内缘 chips+领域卡片 | builtin-devops-core failed×15 与挂起态无联动处置（#471） |
| SRE 服务监控 | #/devops-sre | 良好 | 机器指标/运行面计数/需要处置/服务自报四区；「服务相位 k8s 未上报」诚实标注 |

## 2. 与概念的冲突清单（本轮实测）

1. **导航词形 vs 路由词形**（#466）——深链不可达违反「信息流转迅速」目标与 chat-first 三件套（session URL 可分享）。
2. **等人/待处理语义分裂**（#467）——同一等待事实两个数字，违反单一真相源精神。
3. **Proposal.landing 未消费**（#468）——概念设计 landed+landing.ref，UI 零投影，批准→产物链条断在展示面。
4. **docChain 缺席态未渲染**（#469）——P1 验收说「缺席=灰字未声明」，实现=隐藏。v2.1 上游链可见性目标落空。
5. **docTypes category 未投影**（#470）——R-DOC-11 词表（declared/runtime/audit）与 exportDefault 只管了导出，UI 分类/计数失真。
6. **failed/挂起无处置闭环**（#471）——workflow「无跑完只有 InSync、收敛失败走 Escalate」，页面给了失败事实但没给收敛动作。

## 3. 目标对照（用户四条审计目标）

| 目标 | 现状 | 判定 |
|---|---|---|
| 页面/布局/样式/功能合理 | 各页均有明确信息架构；无空白页/死按钮（#10 dock 已修） | 基本达成，缺口见 §1 |
| 文档面向人类 | 设计文档渲染+元数据+可读正文；运行期产物未隔离是最大噪音（#470） | 部分达成 |
| 文档 scheme 引用导出可跳转 | 文档内链接可点（translate/en/ 实测）；对象 ref 打开通路已修（#10）；**上游链未点亮**（#469，随 P2） | 部分达成 |
| 信息流转迅速 | 事件→run→审批链路存在；提案批准→产物断链（#468）；深链不可分享（#466） | 部分达成 |
| 可扩展性 | kind 注册即出左栏计数、docType 注册即出分类；新 kind 零页面改动即列入——声明面驱动成立 | 达成 |
| devops 等 scope 页面满足 goal | devops 首页/SRE 重构后对话优先形态成立，goal 基本对齐；**完整重设计不需要**，但失败收敛闭环（#471）与 dev/部署视图未逐页审（下轮） | 部分达成 |

## 4. 下一步（顺序）

1. P2 逐 Kind 拆 folder（bundle 落地→上游链点亮，#469 同步改缺席态渲染）。
2. #466–#471 六件走 gh-issue-trigger 循环收敛（均属页面/功能缺陷，不阻断迭代）。
3. 下轮补审：dev 工作台、部署视图、session 详情页、会话三件套（chat-first）逐条验证；ConnectOps/Provider/连接页未审。
4. devops scope 深化：#471 落地后再评估是否需要第二层重设计（当前证据：不需要推翻重来）。

## 5. 第二轮补审（2026-12-11 下午，同 build）

| 页面/面 | 判定 | 新发现 |
|---|---|---|
| dev 工作台 #/dev-overview | 结构成立（流水线+build 闸） | **页头双渲染**（#474）；suspended run 9+ 连排堆积（并入 #471） |
| 部署视图 #/deploy-status | **形态最佳**：声明动作 vs 真实读数对照、阻塞诚实标注（健康探针未接入=阻塞不冒充完成）、#392 旧账点名 | install/restart「已声明·控制台无执行入口」=declared-deferred 语义正确，无需立案 |
| 会话 #/chatlist | 可用（run 号/节点/关键词过滤） | SessionLog 3321 条平铺：条目标题=副题同名重复、无日期/workflow 分组——归入 #470 噪音家族 |
| 路由词形 | — | #466 扩容：dev-home/deploy-view 导航项双双 404（真路由 dev-overview/deploy-status），comment 已补 |

## 6. 平台面进展（同日）

- **#472 三层修复闭环并部署 77（e4f9bc7）**：#463 主体投影 → 会话遮蔽补口 → **真凶=内置 admin 键劈叉**（docs 短名 admin vs 断言 global/admin）——修复后绑定物化 ×7→0、Bearer apply 200、匿名 401（用 668MB 生产 docs DB 副本本机复现验证）。
- **gh-issue-trigger 已临时关闸**：spec.enabled 本为 false + 三入口（timer/事件入口/timer.enabled）精确翻 false——循环停，修复走本机 subagent。期间发现 **#473**（spec.enabled=false 挡不住事件入口触发+页面生效 chip 同源劈叉，契约冲突）。
- **新立案累计**：#466–#474 + #471 扩容 comment + 插件仓 #1（pin symlink）。
- **修复在途（本机 subagent）**：#465 netcheck、#473 enabled 契约、插件仓 #1 pin 转正。

## 7. 设计裁定插入（2026-12-11 晚）

- **loop 分类学三环**（用户裁定，core_system@e013fee concepts/workflow.md 契约 7，已同步 77 生产读面）：issue 环 / **doc 环 doc-insync-loop（doc-apply→dev-flow→report-archive）** / chat 环（对齐后直进 doc 环）。此前「依赖提示：恢复 gh-issue-trigger 才能派发」的表述作废——文档动线独立成环。
- 实现单：**#476**（workflow 对象 + chat profile 接线 + 首个消费者=fio-github-page 提案 sc-20261211-072150-6446）。
- 新增 UX 立案：**#475**（会话详情底部目标对象控件双工具条堆叠+黑话——重设计词形随单）+ #475 补充（发送态文案驻留）。
- 平台面：插件仓 #1 关闭（pin 校准 e4f9bc7+fail-fast 守卫，workservice main→5d6d7e9）；#465 关闭（占位符 host 误杀）；生产后端已自跟踪 main（5d6d7e9）。
