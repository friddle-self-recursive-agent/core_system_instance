---
name: impl-deploy-system
docType: ImplDoc
scope: builtin-deploy-system
ownerRefs: [{kind: ServiceDesc, name: builtin-deploy-system}]
---
# ImplDoc — builtin-deploy-system 怎么实现（本地启动）

## 1. 安装与回滚

部署由工作流选择目标环境、执行器与验收条件。部署前核对权限、目标版本、快照和回退操作。引导程序负责安装部署服务自身。

| Desc 条款 | 实现 |
|---|---|
| 本地启动执行器（当前机器） | dsh `exec-local` 插件：命令白名单模板 + 工作目录隔离（每安装一个独立 workdir） |
| install 流程 | runtime/install-service.md 全文；TaskScheme `install` 模板渲染 Template.install 段 |
| 三段 undo | 镜像（删）/配置（还原 workdir 快照）/服务（stop+disable）；actionLog 落盘可续跑 |
| 纳管登记 | postInstall → 经 Apply 建 WorkService 六面体骨架；外部清理职责写入 tools 成对 cleanup op |

## 2. 执行保证

- 安装幂等：同模板重装=no-op（先 get 后 apply）。
- 失败回滚：undo 序列执行，超时 Escalate 到挂载 role 的人；墓碑对象观测面常亮。
- 全程审计：install 每步一行 ops DB。

## 3. 渠道与绑定

默认模板使用本地启动。业务的 `DeployDesign.envs` 选择渠道和 ConnectorOps 引用，`rollout` 规定健康、版本、分批、回滚和询问条件。具体绑定、凭据和权限保存在各自运行时。契约见 core_system 的 `systems/builtin/deploy-system/deploy-design.md`。

| 渠道类 | 载体（泛化） | ops（幂等契约） | 适用业务形态 |
|---|---|---|---|
| 本地（builtin 缺省） | 本机 exec-local | start/stop/restart、workdir 快照还原、健康命令 | 本机服务 |
| kube | 承载业务的集群（受限部署 SA） | get/patch deployment（比较后写+server-side dryRun）、rollout-status、pod-logs、events-watch | 集群上的业务 |
| ssh-host | 入口宿主 SSH | docker ps/inspect/restart、compose up（比较后写）、容器健康探针 | 宿主 docker 上的基础设施类业务 |
| scm-ci | 既有 SCM/CI（build-status 回写、gate-status 抽查、产物登记） | 同左 | 已有 buildspec 的业务：构建发布走自家管道，deploy-system 只做门禁与状态投影 |

## 4. 跨渠道验收

Kubernetes 适配器使用受限服务账号，在变更前比较目标并执行 dry-run。SSH 适配器使用配置的容器名和健康命令，断连时记录告警。SCM/CI 适配器核对指定构建与发布状态。各渠道按 VerifyDoc 指定的探针生成证据。

## 5. 健康与版本

工作流通过两个只读操作分别核对目标健康和实际部署版本。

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

## 6. 分叉与重绑

以 core_system 的 `systems/builtin/deploy-system/forkbind_contract.md` 为准。参见[安装流程示例](../examples/workflows/forkbind-install.yaml)。TemplateFound 和 InstallRequested 进入同一询问节点。

- 询问四元组 `{template, sourceCommit, forkRepo, rebindTarget}`：sourceCommit 缺失=显式缺口不发询问；
  答复二值 `fork` / `keep-builtin`，未答复/拒绝默认 keep-builtin（不阻塞安装结果）。
- fork（F1，GitHub 外部副作用，经 connectops-gh，op 形态 `fork-repo`）与 rebind（F3，ServiceDesc
  `origin` 反向 Apply 过审批闸）是两个动作两道边界，独立留痕独立回退；F2 挂载走既有 gitfs，
  F4 对新源跑既有 healthprobe/version（见第 5 节）。
- 登记表行字段：who/when/template/sourceCommit/forkRepo/rebindTarget/rebindRun/status/pageImport；
  status ∈ asked | fork-ok | fork-failed | keep-builtin | rebind-rejected。

## 7. 验收条件

未授权时保留原绑定。分叉成功后须独立检查重绑审批、源版本、挂载和健康结果。任何一项失败都要保留原绑定或恢复到变更前的快照，并记录失败步骤及可恢复的操作。
