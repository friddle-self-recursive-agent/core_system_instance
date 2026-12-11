---
name: runtime-skills-playbook
docType: ImplDoc
scope: core_system/default
ownerRefs: [{kind: ServiceInstance, name: core_system/default}]
labels: {tier: runtime}
---
# Runtime — 常用 Skill 与经验（skills-playbook）

> 本仓实现侧的常用技能、操作序列与实证经验。经验条目带实证锚；被更优做法取代的条目按终态制删除。

## 1. 常用操作序列

### 1.1 文档仓全量体检（core_system）
```bash
CS=/path/to/core_system; L=path/to/core_system_instance/tools/docs-lint
$L/metadatainfo.sh $CS && $L/personal-info.sh && $L/single-scheme.sh $CS/core/scheme.yaml \
  && $L/max-file-lines.sh $CS && $L/rule-id-unique.sh $CS && $L/doc-final-state.sh $CS
```
红=不许 push；新增 md 记得 `node $L/gen-metadatainfo.mjs <dir>` 补侧车。

### 1.2 scheme 改动安全序列
改 scheme.yaml → `yamlsafe parse`（或 go run 装载验证）→ commit → push → 重启 cored 才生效（eventTypes/dispatch 装载是启动面）。**跳过 parse=装配静默死**（apiserver 不监听、cored.addr 不更新，2026-12 实证）。

### 1.3 corectl 日常面
读：`corectl status/report/runs/events/sessions/workflows`；写：`apply/event publish/tick/loop`；自动化一律 `--json` + exit code。

## 2. 实证经验（教训→纪律）

| 经验 | 实证锚 | 纪律 |
|---|---|---|
| scheme.yaml 是 live 读面，改行必须 parse 验证后再推 | 2026-12-07 GhIssueEvent 重复行 8 空格错位→yamllint 炸→cored 装配死 | 上条 1.2 |
| 投影 count=0 ≠ 没有；活性判定以账目为扫描基 | watchdog 投影全盲实证（sessions 投影 0 而账在写） | 判定器扫账目，投影只加速 |
| dispatch 表序首行胜出；owner 谓词精确分流 | gh-issue-trigger 主路不扰实证 | 加派发行先查表序与谓词 |
| 事件 dedup 窗口聚合不跨因由；dedupKey 带序号防误吞 | TickAnalyzed 键含 tick 序号 | 新事件类型 dedupKey 必须含唯一因由 |
| tag 未声明跳过不发=无版可报不编造 | gh-release 到货实证 | 数据缺失显式缺席，禁编造（R-ENG-9） |
| fanout 幂等恢复锚 `plan-run<N>` | WorkflowPlan 重启回读 | 长链路必带幂等恢复锚 |
| 内置轻量环节用 inner agent（executor=?dsh\|inner） | 润滑剂裁决 | 低智商环节零拉起开销，判据=智商要求 |
| 接受面先全量对账再增量 | 收敛语义 P5 | 丢/乱/重事件最多多一次对账 |

## 3. 常用 Skill（dsh 会话内）

- **文档体检 skill**：上条 1.1 序列包装；core_system 文档仓改动后必跑。
- **验收截图**：headless chrome 批量截图 → 部署侧 tmp/ → 人读汇总进 acceptance/console/（截图本体不入库）。
- **跨仓同步**：core_system（声明）改动 → 判断是否有实现面落点 → 有则 instance/workservice 同 commit 窗口内跟改（词形同源）。

## 4. 退役账

- 被取代条目直接删（终态制）；本节只留当前有效做法。
