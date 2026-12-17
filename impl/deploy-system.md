---
name: impl-deploy-system
docType: ImplDoc
scope: builtin-deploy-system
ownerRefs: [{kind: ServiceDesc, name: builtin-deploy-system}]
---
# ImplDoc — builtin-deploy-system 怎么实现（本地启动）

> 2026-11-27 用户裁定：**builtin deploy 就是本地启动**——装在本机、启停本机服务、本机回滚。多渠道（集群/宿主/CI）=workflow 节点绑定变体（部署侧事），不是本 builtin 的一部分；本体零部署锚点。

## 0. 三档审计（2026-11-29 重启波，文档↔W/I 代码证据）

判档口径：🟢=W 有可执行代码且带单测锚；🟡=通用机制/声明面在位，deploy-system 专属接线缺；
🔴=仅文档声明或 grep 零命中。证据均为工作树现读（不依赖已撤销的历史提交）。

| 条款 | 文档出处 | W/I 代码证据（grep 现读） | 档 | 本轮处置 |
|---|---|---|---|---|
| install 全程询问留痕（TemplateFound→ApprovalNeeded→确认后装） | goal A1；runtime/install-service.md | W `connectors/dsh/dsh.go:42` `ErrApprovalNeeded` + `internal/intake/intake.go:615` 高危自产 ApprovalNeeded；但 `TemplateFound` 在 W **零命中** | 🟡 | 通用审批闸复用；install 专属链留 §8（与 issue#98 同族） |
| 安装幂等（同模板重装=no-op） | goal A2 | W `deploy/selfupdate_core.sh` md5/去抖（部署侧脚本，G4 独占）；引擎侧 get-then-apply no-op 零命中 | 🟡 | 新增 `version` op 作回读去抖锚（§7） |
| 失败三段 undo（镜像/配置/服务） | goal A3；runtime/delete-service.md | W `connectors/connector.go:27` `Undo` 契约 + `internal/repository/h5_lint.go` rollback 声明闸；无 install undo 执行器 | 🟡 | 回滚策略声明落到 D `deploy-design.md` §rollout；执行器属引擎侧后续 |
| 纳管登记 + finalizer 注入 | goal A4 | W `internal/workservice/workservice.go:49` 以 tools 成对 cleanup op **代替**系统级 Finalizer；postInstall 自动登记零命中 | 🟡 | 概念口径对齐 how 表 / guarantees；自动登记为后续接线项，不谎报 |
| connectors=[dsh,gitfs] 本机执行 | system.yaml:13 | W `connectors/dsh/dsh.go`、`connectors/gitfs/gitfs.go` 均注册且有单测 | 🟢 | 无需改动 |
| install-workflow watch [InstallRequested,TemplateFound] | system.yaml:15 | 事件类型与 workflow 引擎在位；`install-workflow` 对象在 I/W 零命中 | 🔴 | 仅声明面；本波不建 workflow 对象（引擎侧范围） |
| deploy/restart 作业定义在 ServiceDesc，节点只声明 service+op | I `examples/deploy-system/system.yaml:18-26` | W `cmd/cored/service_bridge.go:209` `serviceJobLookup` + `internal/workflow/serviceexec.go` 启动投影 | 🟢 | 无需改动（注：I 样例 YAML 块标量写在流映射内，解析会失败——见 §9 交接） |
| 健康探针：部署/重启后独立复核 | impl §5/§6；I 样例 job 第 4 步 | W 原有 `connectors/http` 只有通用 `probe`；`healthprobe` 形态 W/I 零命中 | 🔴→🟢 | 新增 W `connectors/deployhealth`（§7）+ D `deploy-design.md` 声明 |
| 版本可见：部署结论带回读版本 | 自更新声明面（sister-repo-sync #41） | W `deploy/selfupdate_core.sh` 读 commit（G4 独占）；无 deploy op 的版本回读 | 🔴→🟢 | 新增 `version` op（§7）+ `web_deploy_status.js` 读面（§9） |
| fork-bind 询问（issue#98 同族） | goal A1 的询问族；runtime/install-service.md §模板 fork | W/I `fork-bind` 形态零命中；仅 `fork` 作"模板生态/dsh 兜底"出现 | 🔴 | 契约与同族判定记 §8；专属接线交审批/workflow 侧 |
| 部署 channel 声明 | impl §5（原为散文表格） | 原无机读声明；DeployDesign docType 已在 scheme 注册但零实例 | 🔴→🟢 | 新增 D `deploy-design.md`（envs/rollout 两节）+ system.yaml docs 引用 |

## how

| Desc 条款 | 实现 |
|---|---|
| 本地启动执行器（当前机器） | dsh `exec-local` 插件：命令白名单模板 + 工作目录隔离（每安装一个独立 workdir） |
| install 流程 | runtime/install-service.md 全文；TaskScheme `install` 模板渲染 Template.install 段 |
| 三段 undo | 镜像（删）/配置（还原 workdir 快照）/服务（stop+disable）；actionLog 落盘可续跑 |
| 纳管登记 | postInstall → 经 Apply 建 WorkService 六面体骨架；外部清理职责写入 tools 成对 cleanup op |

## guarantees

- 安装幂等：同模板重装=no-op（先 get 后 apply）。
- 失败回滚：undo 序列执行，超时 Escalate 到挂载 role 的人；墓碑对象观测面常亮。
- 全程审计：install 每步一行 ops DB。

## mapping 备注

deploy-system 自己不装自己（bootstrap 负责）；它管的第一个真实安装建议是 prometheus-template（观测面）。

## 5. 渠道=部署侧变体（非内置）

builtin 本体只有本地启动。多渠道是 workflow 节点绑定变体的应用（同一通用抽象，见 impl/developer-system.md §0）：业务的部署方式=其 ServiceDesc 的 **DeployDesign.envs 声明**，deploy-system 按 Ref 调 ConnectorOps，渠道实现可换（换=改 Ref 指向，不改业务声明）。**2026-11-29：渠道类型词表与健康/版本/回滚/询问闸已从本散文表收口为机读声明**——权威=D `systems/builtin/deploy-system/deploy-design.md`（`## envs` / `## rollout`），system.yaml 已加 `docs: [deploy-design.md]`；下表保留作人类导读，具体绑定值仍属部署侧私域。渠道类型词表（泛化机制，供部署侧变体绑定）：

| 渠道类 | 载体（泛化） | ops（幂等契约） | 适用业务形态 |
|---|---|---|---|
| 本地（builtin 缺省） | 本机 exec-local | start/stop/restart、workdir 快照还原、健康命令 | 本机服务 |
| kube | 承载业务的集群（受限部署 SA） | get/patch deployment（比较后写+server-side dryRun）、rollout-status、pod-logs、events-watch | 集群上的业务 |
| ssh-host | 入口宿主 SSH | docker ps/inspect/restart、compose up（比较后写）、容器健康探针 | 宿主 docker 上的基础设施类业务 |
| scm-ci | 既有 SCM/CI（build-status 回写、gate-status 抽查、产物登记） | 同左 | 已有 buildspec 的业务：构建发布走自家管道，deploy-system 只做门禁与状态投影 |

**具体渠道绑定值与实测契约=部署侧实例仓（私域，不入公开仓）——builtin 本体零部署锚点。**

## 6. 可行性（渠道项）

| 项 | 评级 | 说明 | 缓解 |
|---|---|---|---|
| 本地启动（builtin） | ✅ | exec-local 白名单+workdir 隔离已有实现形态；undo 三段纯本机 | — |
| kube 渠道 | ⚠️ | 受限 SA 上界（无 create/delete）；patch 幂等可保证；分批+健康门槛进 DeployDesign | 实测契约在部署侧实例仓维护 |
| ssh-host 渠道 | ⚠️ | 宿主容器命名不统一，每业务一个"容器名+健康命令"声明；SSH 断链=Event(warn) | — |
| scm-ci 渠道 | ✅ | 只读+回写，无破坏面 | 实测契约在部署侧实例仓维护 |
| 跨渠道一致验收 | ⚠️ | 各渠道健康判据不同 → 每业务 VerifyDoc.probes 自带探针，验收统一走 Verifying 相位而非渠道内置 | — |

## 7. 一等 op 契约：healthprobe / version（本轮落地）

原 I `examples/deploy-system/system.yaml` 把健康核验写在 deploy job 第 4 步的散文里，workflow 节点只能声明
`service + op`，无法机读判据、也无法在部署后独立复核。本轮把两件事收口为**只读 op**：

| op | 声明面 | 执行面（W） | 结果形状 | 失败口径 |
|---|---|---|---|---|
| `healthprobe` | `ConnectorOps.spec.config.probes[]`：`{name, argv, expect?, contains?}`；可选 `channel` 标签 | `connectors/deployhealth`（`deploy-healthprobe` 类型，注册为 builtin OpsConnector） | `{ok, channel, checks:[{name, argv, ok, observed, error}]}` | 任一 check 不符/命令失败 → `ok:false` 且带观测值；部署结论 `[decision:blocked]` |
| `version` | `ConnectorOps.spec.config.versionArgv` | 同上 | `{ok, channel, version}` | 未声明 → 显式错误；绝不猜测版本、不以空串谎称一致 |

共同安全口径：argv 精确命令直 exec、**不经 shell**；目标只能来自静态 config，调用方 `params` 带键即拒
（防探针面退化成任意命令代理）；输出 64KiB 上限 + 超时；op 只读故无 undo 声明。
单测锚：`connectors/deployhealth/deployhealth_test.go` 六例（逐条留证 / 失败可见 / 临时目标拒绝 /
零声明显式缺口 / 非法 argv 装配期拒绝 / builtin 注册）。
部署侧绑定示例（私域，builtin 零锚点）：

```yaml
# ConnectorOps/<渠道>/<name>.spec.config
channel: local
probes:
  - {name: service-active, argv: [systemctl, is-active, dsh-core-system], expect: active}
  - {name: port-listen,   argv: [ss, -ltn], contains: ":43547"}
versionArgv: [dsh, --version]
```

## 8. fork-bind 询问 = issue#98 同族（现状与接线边界）

R1.4 安装流程「TemplateFound → 询问 → 安装」与 issue#98 的 fork-bind 询问是**同一族**：
两者都在"发现一个外部候选（模板 / fork）→ 改变本机或本仓绑定"之前卡一道人审，
判定词都用 `ApprovalNeeded`，获用户确认才执行，且询问与答复全程留痕。

- 同族通用闸已在位：W `connectors/dsh` 白名单外 `ErrApprovalNeeded`（审计先行，不先执行后补记）、
  `internal/intake` 高危自产 ApprovalNeeded、审批主干（console 批准/驳回=Apply）。
- **专属接线缺**（本轮档 🔴）：`TemplateFound` 在 W 零命中，`fork-bind` 在 W/I 零命中；
  I 只在 `runtime/install-service.md:53` 把 fork 当"模板分发渠道"、在 console 文档当"dsh 兜底"，
  没有任何"发现 fork → 询问绑定 → 确认后落 Ref"的代码路径。
- 处置：本轮**只落契约判定与同族归类**（§0 审计表 + D `deploy-design.md` `rollout.askGate`），
  不新建 workflow 对象、不改审批主干（均非本 scope）。专属接线需审批/workflow agent 在
  `install-workflow` 里挂 `TemplateFound` 入口并把询问答复写进 ops DB，届时可按本表复核升档。

## 9. 本轮落地清单 / 交接（诚实边界）

已落地（均在工作树，未 commit）：

1. W `connectors/deployhealth/deployhealth.go` + `deployhealth_test.go`（healthprobe/version op）。
2. D `systems/builtin/deploy-system/deploy-design.md`（DeployDesign：envs/rollout 机读声明）。
3. D `systems/builtin/deploy-system/system.yaml`（`docs: [deploy-design.md]` + 两个 op 声明）。
4. W `web/src/screens/web_deploy_status.js` + `web/test/web_deploy_status.test.mjs`（版本可见读面纯函数）。
5. 本文件 §0–§8（审计表/契约/渠道/fork-bind/边界）。

未落地 / 交主 agent 或其他 scope（不谎报）：

- I `examples/deploy-system/system.yaml` 的 `spec.ops[].job` 把块标量写进**流映射**
  （`{op: deploy, ..., job: |- ...}`）：第二文档经 yaml.v3 解码报
  `found character that cannot start any token`；而 W `serviceJobLookup` 用 `yaml.Unmarshal`
  只读第一文档（frontmatter），实测 `ops=0` → 返回 ok=false，会话退化通用形态。
  该文件不在本 scope，建议部署侧改块映射写法（`op: deploy` / `job: |-` 分行）。
- 该文件 `spec.ops` 只声明 `deploy`/`restart`，尚未列 `healthprobe`/`version`；本轮在 D builtin 侧
  已声明，实例侧补列属 I 实例仓交接项。
- install-workflow 对象、postInstall 自动登记、TemplateFound/fork-bind 专属审批接线、真实 systemctl
  执行与实际重启均**未做**（本 agent 不执行 restart；同 cgroup 重启会杀死会话）。

## 10. fork/rebind 契约（issue#98，2026-11-29 批次7 追加）

本节为 2026-11-29 批次7 **追加节**，不动 §0–§9 既有正文；权威形态=D `systems/builtin/deploy-system/forkbind_contract.md`
（docType=ForkBindContract），本节记实现侧怎么对上、以及本仓新增的声明文件。

### 10.1 契约要点（与 §8 的关系）

§8 只记了「同族判定」（ask-fork 与 R1.4 TemplateFound→询问 是同一道 ApprovalNeeded 闸）；本节把专属
形态落齐：

- 询问四元组 `{template, sourceCommit, forkRepo, rebindTarget}`：sourceCommit 缺失=显式缺口不发询问；
  答复二值 `fork` / `keep-builtin`，未答复/拒绝默认 keep-builtin（不阻塞安装结果）。
- fork（F1，GitHub 外部副作用，经 connectops-gh，op 形态 `fork-repo`）与 rebind（F3，ServiceDesc
  `origin` 反向 Apply 过审批闸）是两个动作两道边界，独立留痕独立回退；F2 挂载走既有 gitfs，
  F4 对新源跑既有 healthprobe/version（§7 op 契约原样复用）。
- 登记表行字段：who/when/template/sourceCommit/forkRepo/rebindTarget/rebindRun/status/pageImport；
  status ∈ asked | fork-ok | fork-failed | keep-builtin | rebind-rejected。

### 10.2 本轮新落声明文件（本仓，均未 commit）

| 文件 | 内容 | 性质 |
|---|---|---|
| `examples/workflows/forkbind-install.yaml` | install-workflow 的 fork/rebind 分支声明：TemplateFound/InstallRequested 入口 → ask-fork（unit=gate）→ F1–F4 链 / keep-builtin 直收束；approval-gate 复用既有形态（core-system-developer-loop.yaml:94 同名闸），零新审批机制 | 声明面目标形态（同 §0「install-workflow 对象未建」口径，未接线） |
| D `systems/builtin/deploy-system/forkbind_contract.md` | ForkBindContract：询问形态、F1–F4 契约、页面导入 default-on 开关（§4）、stand-deploy-service 切换判据（§5）、登记表字段与回退口径（§6） | 契约权威（D 侧） |

### 10.3 接线缺口（交主 agent，不谎报）

- W connectors 无 `fork-repo` op：connectops-gh 侧需扩 op（凭据面仍走 opsauth，任何凭据值不入本仓）。
- `origin`（mode/repo/commit/rebindTarget/rebindRun）是 ServiceDesc **目标形态**：D/core/scheme.yaml
  全局禁改，准入校验与 H5 闸适配交主 agent。
- 页面导入 default-on（forkbind_contract §4）依赖 postInstall 自动登记（§0 🟡 项）先行落地。
- stand-deploy-service 模板目录未建：§5 切换判据先于模板存在，属未来切换点。

### 10.4 复核锚（后续 agent 升档用）

- F4 复用 §7 healthprobe/version：单测锚 `connectors/deployhealth/deployhealth_test.go` 不变。
- 询问闸同族判定复核锚仍是 §0 审计表 fork-bind 行；接线后按 forkbind_contract §8 表逐行升档。
- forkbind-install.yaml 的 phases/transitions 形态与 §0「install-workflow watch [InstallRequested,
  TemplateFound]」审计行同源；engine 侧 trigger_resolve_test.go:189-190 已证两事件可路由 workflow。
