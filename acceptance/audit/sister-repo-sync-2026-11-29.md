# 姊妹仓同步对账（issue #47 收尾，2026-11-29）

> 目标：D（声明仓）更新后，姊妹仓（I 实例 / W 代码 / P 插件 / B 业务）必须有对应落点或显式延期项，杜绝「文档改了、代码没动」的静默漂移。
> 边界：本轮只做**核对与补项**。git commit/push、打标签、issue 回帖统一由主 agent 处理；本 agent 不触碰 GitHub，不把「工作树已改」写成「已推送」。

## 1. 核对口径

- D 更新源：`git -C <D checkout> log --oneline -6` + `git status --short`（只读）。`D/core/scheme.yaml` 含他 agent 未提交的 taskScheduler hunk，**全 agent 禁改**，本清单不核对该 hunk 内容。
- 同步项判据（三选一，缺一=未同步）：①代码落点（W/P）；②实例声明落点（I/examples、I/acceptance）；③显式 deferred 项（附差距编号/后续波）。
- 证据形态：文件路径 + 行内锚点/函数名 + 本轮测试输出；公开文档不写内网地址、真实绝对路径或凭据（[R-PUB-1](../../../../core_system/rule/rule_pub.md)）。

## 2. D 仓更新核对齐（本轮起点）

| D 更新（commit/轮次） | 声明要点 | 姊妹仓落点核对 | 判定 |
|---|---|---|---|
| `2d5b93b` | `SessionDocEdited` 事件类型注册（docface 双轨：会话直改=草稿进审） | W `internal/apiserver/routes_events.go`（发事件 + DesignDoc 草稿 upsert）、`internal/apiserver/docface_test.go`、web `web/test/docface.test.mjs` | **已同步**（批次2落地，回归在册） |
| `496cc97` | R-UX-6 收敛为 chat 首页口径（`#/` / `#/report` / `#/welcome`） | W web 路由/i18n 由 G1/G6 在途（本 agent 独占域外，不代改） | **在途（他 agent）**——本清单保留追踪项 |
| `2aee7b8` | 文档管理内核 R-DOC-11（D/R/A 分类 + 温度/分页/冷化/清理） | W docrepo 未见 nextCursor/highWaterRv/冷层 sqlite（差距清单 M18） | **未同步 → 显式 deferred（M18 后续波）** |
| `2194374` | 业务域层：Concern/scope/scope-service/默认 Workflow 层级 | B `examples/concerns/` 已有样例（S1 在途）；W `internal/` 零命中 | **部分同步**：B 在途；W 待后续波，登记追踪项 |
| `698b13d` / `cbcf4a3` | issue-judge 规则（作者白名单域撤销；六重安全闸保留） | W `internal/approvaldiff` 判决按文档规则执行，代码层无作者白名单形态命中 | **无需代码落点**（规则随文档生效）；判决留痕由判决文档承担 |
| 本轮 #40 | judge 防重复派发声明（handled 默认 defer / 重开即重修 / 不自动关 issue） | I `examples/workflows/gh-issue-trigger.yaml` 声明锚 + brakes 注释；W `internal/approvaldiff/dedup40.go`、`jq40_dedup_test.go` | **已同步（本轮工作树）**——`go test ./internal/approvaldiff/` 绿 |
| 本轮 #41 | 自更新声明面（七步替换部署 + 幂等去抖 + dry-run 闸） | D `concepts/cli.md` §11 / `concepts/workflow.md` / `README.md`；W `deploy/selfupdate_core.sh`；I workflow `deploy-system` 节点声明锚 | **已同步（本轮工作树）**——脚本 `bash -n` + dry-run 审计账绿；未执行 restart |

## 3. 常设姊妹仓同步项（补入 acceptance 基线）

| # | 同步项 | 触发条件 | 判据 | 本轮状态 |
|---|---|---|---|---|
| S-1 | D 概念/规则每次更新，I `acceptance/audit/` 同波登记同步项（本文为模板） | 任一 D 文档变更 | 每个 D 更新在本表有落点或 deferred 编号 | **已落地**（本文件） |
| S-2 | D workflow 声明变更 → I `examples/workflows/*.yaml` 同波对齐注释/字段 | spec.phases / brakes / 节点语义变更 | workflow 样本含对应声明锚，注释与文档同形态 | **#40/#41 已对齐**；其余后续波 |
| S-3 | D 执行面声明变更 → W 代码落点或 deferred 登记 | 事件类型/规则/内核变更 | grep 命中实现或差距编号登记 | **M18 已登记 deferred** |
| S-4 | 只读面变更（CLI 审计投影等）→ P 插件显式 no-op 记录 | 声明面明确「CLI 只读」 | 清单写明不需改动及理由，避免「没动=漏同步」误判 | **已登记**（#41：CLI 只读，P 无写路径） |
| S-5 | 提交/push/标签/回帖由主 agent 统一 | 每波收尾 | 本清单只写工作树状态，不写远端状态 | **遵守**（本 agent 未 commit/push、未触碰 GitHub） |
| S-6 | 重开即重修同步：issue 被 reopened 后，D 规则与 W 判据同波清零 handled 状态 | GhIssueEvent(reopened) | `dedup40.go` reopened 判据 + 工作流注释同形态 | **已同步**（#40 双层闸） |

## 4. 收尾判据与未完成项（诚实口径）

- 完成判据：本表中不再有「无落点且无 deferred 编号」的行；每一行状态只描述**工作树**，远端同步由主 agent 提交后另行复核。
- 未完成（本轮不谎称完成）：M18 文档内核同步、R-UX-6 web 在途项、business-scope 在 W 的代码落点——均已在上表显式标记，归后续波/他 agent。
- `D/core/scheme.yaml` 的未提交 hunk 不属本轮核对范围（禁改）；`P` 仓无本轮改动属 S-4 显式 no-op。
- 验证留痕：见本轮报告中的 Go / web / plugin 测试输出；本 agent 不执行任何 restart。

终态制：本文档只展示核对结果，变更历史只在 git 历史（[rule.md](../../../../core_system/rule/rule.md)）。
