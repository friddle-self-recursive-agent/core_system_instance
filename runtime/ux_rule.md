---
name: runtime-ux-rule
docType: ImplDoc
scope: core_system/default
ownerRefs: [{kind: ServiceInstance, name: core_system/default}]
labels: {tier: runtime}
---
# Runtime — UX 实现细则（ux_rule）

> 声明面权威=core_system `rule/rule_ux.md`（R-UX-1..16）。本文是实现侧细则：**怎么做到、用什么控件/接口、踩过什么坑**。实现变动→本文先改→代码随动；与声明面冲突时以 rule_ux.md 为准并回改本文。

## 1. 逐条实现落点

| 规则 | 实现落点 | 实现要点/坑 |
|---|---|---|
| R-UX-1 默认对话 | `#/` chat 主面 + 会话工具面 | 表单只做降级精修；控件数据源必须来自 `/v1/scheme/kinds`，禁止前端手写枚举 |
| R-UX-2 scheme 驱动控件 | `fieldManager` + scheme spec 字段卡 | 枚举→selector 禁手输；`?` 形态=可选带缺省示例；数组/`?[]ref` 走列表+ref 选择器 |
| R-UX-3 工程黑话禁入界面 | 文案双名制（界面名+术语名） | 「面」字族/E<n>/「真数据」不展示；kind 降为次级徽章 |
| R-UX-4 渲染优先 | marked+dompurify 渲染管线 | scheme/YAML 走按需切换视图；**XSS 白名单永不放松**（dompurify 是硬门，禁裸 innerHTML） |
| R-UX-5 视觉锚定 DeepSeek | dsh 原生 token | 不自造第二套色板/圆角/间距形态；token 改动必须成对改引用 |
| R-UX-6 首屏=对话+关注报告 | `#/` 对话入口、`#/report` 独立页、`#/welcome` 总览 | 报告条目必带证据链可点直达；数字退证据 |
| R-UX-7 对象工作台 | 六片：tag/tagType、Rule、ctx pack、ops、markdown、scheme 预览 | 统一 doc/session/workflow/event 四类对象；对话画重点用 markdown |
| R-UX-8 命令行同源 | corectl 与 console 同一 API 面 | CLI 不是第二套 API；新控制面能力先落 API 再落 CLI/界面 |
| R-UX-9 任务中心 | 任务中心聚合 run/task/session | 进行中的工作一处可见；深链进详情 |
| R-UX-10 内容优先 | 首屏=核心业务内容+相关任务/会话 | 按需查看 Scheme。对象详情只保留页头编辑入口，分区编辑、AI 起草和粘贴的变更统一预览后确认 Apply |
| R-UX-11 收纳让位 | 默认一个功能一个入口，内容和操作区均用高密度布局 | 优先为关键信息留出空间。按[控制台样式验收](../acceptance/console/style.md#功能入口与信息密度)核对桌面和窄屏，检查页头、正文、侧栏和菜单是否重复展示操作，审计结果记录在 `acceptance/console/` |
| R-UX-12 列表页布局 | tab 分层+主轴左右双栏 | 左列表右详情；tab 按状态分层不按 kind 分 |
| R-UX-13 导出注记不上界面 | 导出注记过滤在投影层 | 投影层过滤，不是前端 if——漏过滤=界面脏词 |
| R-UX-14 工具面默认授权 | agent 工具缺权=会话内提示 | 默认授权集随 scheme；缺权提示必须给「缺哪个 op」不是笼统失败 |
| R-UX-16 对话三模式 | 入口默认裸对话，agent 自判路由 | 三模式切换由 agent 判定，不让人选模式 |

## 2. 实现纪律

1. **形态即寻址**：界面文案出现任何机制词，必须与 scheme/rule 形态一致（grep 同源），禁止同义改写。
2. **空态诚实**（R-ENG-9）：无数据=真实缺席文案，禁假模板卡/幽灵词条/占位数字。
3. **变更回路**：改界面必跑 acceptance/console/ 全页审计基线；截图证据入 acceptance/（运行时临时截图走部署侧 tmp/，不入库）。
4. **machine kv 不给人看**：审批/界面输出用人读五段结构；kv 形态只进留痕。

## 3. 验收

按[控制台行为](../acceptance/console/console-ui.md)和[样式规范](../acceptance/console/style.md)检查核心操作、授权范围与异常反馈。
