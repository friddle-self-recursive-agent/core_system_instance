# Runtime — 宿主同步闸（hostsync）：GitHub main ↔ 宿主 checkout ↔ docs DB 三态对账与 fetch/Apply 契约（issue #97）

> 定位：I 侧实现形式与验收基线，**不是 D 权威声明**。意图/规则仍在 [core_system（含 core_design 目录）](https://github.com/friddle-self-recursive-agent/core_system) 与 [common_bussiness_system](https://github.com/friddle-self-recursive-agent/common_bussiness_system)。本文零 Go/web/D 改动；`D/core/scheme.yaml` 全局禁改，本文不触碰。
> 公开面遵循 R-PUB-1：部署路径一律写 `<部署根目录>/<repo>`，凭据只写引用式 `<TOKEN>`（env／部署侧注入），不写内网地址、真实绝对路径或 token 取值。
> 事实边界：issue #97 记录 2026-11-29 06:2xZ 实核——GitHub main `2194374`（core_system）/ `705a61d`（common_bussiness_system）对宿主 HEAD `698b13d` / `d223381`，各落后一个提交；`git status -sb` 只显示 `## main...origin/main`（**远端跟踪引用本身陈旧**）、docs DB 238 doc 中 `name like '%scope%'` 零行；本 agent 只写契约，未对运行宿主执行 fetch/pull/Apply，**不声称宿主已补齐**。10:30Z 只读复核：GitHub main=`b1715e7`（core_system）/`9ff65c4`（common_bussiness_system），本地克隆 HEAD 与之相等；运行宿主的 checkout/DB 不在本 agent 权限内，未核。

## 1. 三态判据（同步 = A≡B≡C，任一不等即漂移）

| 态 | 名称 | 取数方式（只读探针） | 权威口径 |
|---|---|---|---|
| A | GitHub main（已发布设计） | `gh api repos/friddle-self-recursive-agent/<repo>/commits/main --jq .sha`；凭据缺席时 `git ls-remote origin refs/heads/main` 可作辅助，**不得作为唯一判据** | API 返回 200 的 SHA = 已发布事实；不读本地缓存 |
| B | 宿主 checkout HEAD | `git -C <checkout> rev-parse HEAD` + `git -C <checkout> status --porcelain` | HEAD 必须等于 A 且工作树干净；有未提交改动只报告、不代清理 |
| C | docs DB 文档面 | 对 A 的发布清单逐项核对象存在性（如 `core_system/concepts/business-scope.md` → Doc `name=business-scope`）+ 回读 `rv` / 基线锚点 `sourceCommit` | 对象缺失、rv=0 或 sourceCommit≠A 均为 C 不一致 |

**陈旧跟踪引用的显式处理**：`git status -sb` 的 `## main...origin/main` 无 `[behind N]` **不等于已同步**——`refs/remotes/origin/main` 可能停在旧 SHA。探针必须额外比对：

```
A_SHA   = gh api .../commits/main --jq .sha
T_SHA   = git -C <checkout> rev-parse refs/remotes/origin/main
B_SHA   = git -C <checkout> rev-parse HEAD
```

`T_SHA != A_SHA` → `DRIFT_TRACKING_STALE`（即使 `B_SHA == A_SHA` 也要报警：下一次 pull 会误判）；`B_SHA != A_SHA` → `DRIFT_GIT_BEHIND`；`B_SHA` 不是 `A_SHA` 的祖先（分叉）→ `DRIFT_GIT_DIVERGED`（**停手交人工**，禁止 reset --hard / force / rebase 抹平）。

| 漂移码 | 触发条件 | 处置 |
|---|---|---|
| `DRIFT_OK` | A=B=T，C 对象齐且 sourceCommit=A | 放行 Apply/部署 |
| `DRIFT_TRACKING_STALE` | T≠A | 显式 WARN + `git fetch`；未刷新前禁止以 status 判定同步 |
| `DRIFT_GIT_BEHIND` | B≠A 且 B 是 A 的祖先 | 显式 WARN + ff-only 序列（§2） |
| `DRIFT_GIT_DIVERGED` | 非祖先关系 | 显式 ERROR，拒绝自动同步/Apply，交人工 |
| `DRIFT_DOCS_MISSING` | 发布清单中对象在 DB 不存在 | 显式 WARN，阻止以其为基线的写入 |
| `DRIFT_DOCS_STALE` | 对象存在但 `sourceCommit`≠A 或内容哈希不等 | 显式 WARN + rv 闸（§2 S5），拒绝旧基线覆盖 |
| `DRIFT_PROBE_UNAVAILABLE` | API/ls-remote/DB 任一不可达 | **fail closed**：按漂移处理，不静默降级为 OK |

探针结果挂接既有四态对账 `BIZ-WF-5`（业务域一致态）与 devops 设计 §6 P0 前置；不一致=上报，**不允许静默跳过**。

## 2. fetch → Apply → 回读：幂等序列（每步失败即停并告警）

```
S0  只读三态探针（§1）→ 输出 {A_SHA, T_SHA, B_SHA, C_对象表, driftCode}
S1  工作树闸：git -C <checkout> status --porcelain 非空 → 停（他人未提交产物不清理）
S2  git -C <checkout> fetch origin main
      · ls-remote 无凭据：判据仍用 S0 的 GitHub API SHA；fetch 失败=fail closed，
        不得「以 API SHA 相同」为由跳过 fetch（本地对象/跟踪引用未更新）
S3  git -C <checkout> merge-base --is-ancestor HEAD origin/main → 非 0 = 分叉，人工
    git -C <checkout> rev-parse origin/main == A_SHA → 不等则回到 S2/报 DRIFT_TRACKING_STALE
S4  git -C <checkout> pull --ff-only origin main  （等价于 merge --ff-only；
      仅快进，无 rebase / reset --hard / force；Already up to date 视作成功）
S5  Apply 闸：以 A_SHA 为基线锚点写文档
      · 读 DB 现有对象的 rv 与 sourceCommit（锚点可由部署侧注入的既有 Doc/ops 记录承载，
        不新增 scheme kind、不改 D/core/scheme.yaml）；
      · sourceCommit 落后 A_SHA 或 rv 落后发布版本 → 拒绝写入并报 DRIFT_DOCS_STALE；
        不允许旧基线覆盖新设计；
      · sourceCommit==A_SHA 且文件 sha256==回读内容 sha256 → 跳过 Apply（零新账，幂等）
S6  回读校验：对每个已 Apply 对象重读 (content, rv, sourceCommit)
      · sha256(文件) == sha256(DB.content) 且 rv>0 且 sourceCommit==A_SHA → 通过；
        任一不等 → ERROR + 告警，不冒充成功、不回滚他人写
S7  复跑 S0 → DRIFT_OK 才放行；落锚点日志 {repo, A_SHA, B_SHA, docCount, rvHighWater, ts}
```

**幂等性判据**：同一 A_SHA 上重跑——fetch 无新对象、pull 输出 Already up to date、S5 零 Apply、S6 回读值不变、S7 不新增 apply 事件（仅探针日志）；任何「重跑产生新写入/新账」即破坏幂等，判失败。

**漂移显式告警**：任一非 OK 码必须同时产出①控制台/日志 `WARN hostsync drift <code> <repo> <A_SHA> <B_SHA> <T_SHA>`（非零退出码）；②一条审计留痕（A 类账本只增不删）；③ Apply/部署闸拒绝。禁止「catch 后继续」、禁止把陈旧 `origin/main` 当权威、禁止把 DB 缺对象当空库成功。

## 3. 可观测与接线点

- 控制台文档面（`#/tree` / context face）显示其基线 `docsBaselineCommit=A_SHA` + 回读时间；一眼可判新旧（issue 需求 4）。
- 探针可挂巡检/四态对账节点：`ReconcileTick` 或 release 前置拍，执行体为既有 op/脚本，不新增 Go/web 路径（本轮只声明契约，未接线）。
- 与 devops PLAN 的关系：`D/systems/devops/docs/devops-service-design.md` §6 把 #97 列为 P0 前置；本契约给出「前置怎么做」的机读口径，**不代替主 agent 在宿主上实际 fetch/pull + Apply**。
- 与姊妹仓同步基线 `[sister-repo-sync-2026-11-29.md](../acceptance/audit/sister-repo-sync-2026-11-29.md)` 的关系：本文补的是「发布侧已 push、宿主侧未 pull」反向面；S-5（提交/push/回评由主 agent 统一）继续遵守。

## 4. 验收判据（机读）

| # | 检查 | 判据 |
|---|---|---|
| A1 | 三态探针完整 | 同一次调用输出 A/B/T SHA + C 对象表 + driftCode；缺任一字段判探针失败 |
| A2 | 陈旧跟踪引用可检出 | 人为把 `origin/main` 停在旧 SHA 而 HEAD 已是 A → 仍报 `DRIFT_TRACKING_STALE`，不因 status 无 behind 而静默 |
| A3 | 落后闸 | HEAD 落后 A 一提交 → `DRIFT_GIT_BEHIND` + WARN；S4 后 HEAD==origin/main==A |
| A4 | 分叉闸 | 宿主有本地提交 → `DRIFT_GIT_DIVERGED`，无 fetch/pull/Apply 副作用，交人工 |
| A5 | 凭据兜底 | `ls-remote` 失败时用 GitHub API SHA 仍能判漂移；fetch 失败仍 fail closed |
| A6 | Apply rv 闸 | DB 中对象 sourceCommit 落后 → 拒绝写入并留痕；无「旧基线覆盖新设计」路径 |
| A7 | 回读一致 | Apply 后 `(sha256, rv>0, sourceCommit)` 三项与文件/锚点一致；不一致报错 |
| A8 | 幂等 | 同基线连跑两次：零新增 apply 事件、零新账、锚点日志内容不变 |
| A9 | 可观测 | 文档面可见 baseline commit；漂移时日志有非零退出 + 审计行 |
| A10 | 边界 | 仅新增 I 侧 `hostsync_*` 文件；零 Go/web/D 改动，`D/core/scheme.yaml` 未触碰 |

对应 issue #97 验收 1–4：1（HEAD 与 main 一致、无 behind）= A2+A3；2（DB 有 business-scope 且可渲染）= C+S6；3（故意落后时报警且 Apply 被拒）= A3+A5+A6；4（devops 文档基于最新基线落库）= S7 放行后由主 agent 执行，**本 agent 未执行、不冒充通过**。

## 5. 诚实注记与交接

1. 本轮交付=机制契约（本文 + 侧车 + `hostsync_gate.yaml` 模具态声明），**不是宿主修复**；宿主侧的 fetch/pull、business-scope 系列文档 Apply、devops 文档落库由主 agent 执行并复核。
2. 上线前需装配的落点交主 agent：探针执行体（巡检/workflow 节点）、DB 基线锚点的实际承载位（既有 Doc/ops 记录二选一，避免双源）、控制台 baseline 字段接线。三者未接线前上文命令/字段是契约口径，**不冒充已实现**。
3. `core_design/` 是 D 仓目录而非独立 git 仓；同步判据按「D 仓 main SHA」统一计量，不另立 core_design  tracked ref。
4. 终态制：本文只展示契约结果，变更历史只在 git 历史（[rule.md](https://github.com/friddle-self-recursive-agent/core_system/blob/main/rule/rule.md)）。
