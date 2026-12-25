# CLI — 命令行（桌面同源控制面：读面 / Apply / Event 触发自循环）

> **控制面投影**：corectl 与 console 同一 API 面的终端投影，非独立概念——本文随实现文档放实例仓。

| 项 | 值 |
|---|---|
| K8s 对照 | kubectl（同一 apiserver 的终端投影） |
| 形态 | 二进制 `corectl`（core_system_workservice `cmd/corectl`；control-plane client） |
| 作用域 | 与查看者相同：读面走 cored 现有读面；写面走请求级主体权限 |
| 状态 | 定稿（终态制，rule/rule.md） |

## 1. 定义

CLI 是 console/桌面功能的**同源投影**：桌面能看的、能提交的，命令行都能做；两者共用同一控制面、同一权限 / Apply / Event 链。CLI 不引入第二套 API、不直连 DB、不复制状态。

**自循环的点火也是系统事件**：`corectl loop` 发布 `LoopRequested`，经事件路由与唤醒桥由宿主启动 core-headless 会话；外部 `ignite-loop.sh` 只作临时传输，桥验收后退役（R-UX-8）。

## 2. 边界

**是**：读面命令（report/status/get/workflows/runs/events/approvals/inbox/wakes/dispatches/sessions/proposals）、写面命令（apply/design-apply/event publish/tick/loop）、自动化入口（`--json` + exit code）。

**不是**：

- 不是聊天 UI：会话/对话仍回 console（dsh 宿主）；CLI v1 只读会话状态与打印入口；
- 不是新写路径：写命令只走 `POST /v1/apply`、`POST /v1/design-docs/apply` 与 `POST /v1/events`，与桌面同一条权限/准入/事件链；
- 不是绕过审批：批准/驳回仍是既有审批动作（v1 只读账面，动作命令下一段）；
- 不是直接操作运行时：不杀进程、不改文件、不拼 shell 命令；
- 不是密钥出口：不打印 secret 值（`/v1/secrets` 只出名称）。

## 3. 命令与桌面对照

| 桌面（console） | CLI | 底层 |
|---|---|---|
| 关注报告 | `corectl report` | scheme + objects + workflows + runs + inbox + events 聚合 |
| 系统树/详情 | `corectl get ServiceDesc` / `get ServiceInstance` | `GET /v1/objects/{kind}` |
| 文档查看 | `corectl get <kind> <name>` / `cat <kind> <name>` | `GET /v1/objects/{kind}/{name}` |
| Workflows | `corectl workflows` / `runs` | `GET /v1/workflows` / `/v1/workflows/runs` |
| 事件 | `corectl events` / `event publish` | `GET /v1/events` / `POST /v1/events` |
| 审批/收件箱 | `corectl approvals` / `inbox` | `GET /v1/approvals` / `/v1/inbox` |
| 连接 | `corectl get WorkService|ConnectorOps|Provider` | `GET /v1/objects/{kind}` |
| 会话 | `corectl sessions` / `wakes` | `GET /v1/sessions` / `/v1/agents/wakes` |
| 文档编辑（Apply） | `corectl apply -f <file> [--dry-run]` | `POST /v1/apply`（唯一写入口） |
| 设计文档同步 | `corectl design-apply --path <仓内路径> [--dry-run]` | `GET /v1/design-docs/{repo}/{path}` 取基线，`POST /v1/design-docs/apply` 提交 |
| 自循环点火 | `corectl loop` | `POST /v1/events` type=`LoopRequested` |

- 全局：`--server`（缺省 `CORED_ADDR` → `~/.dsh/cored.addr`）、`--subject`、`--role/--group`、`--json`、`--timeout`。
- 写命令主体缺省 `console-operator` + `role/global/admin`（部署侧可覆写）；与桌面 `config.applySubject` 同口径。

## 4. 事件触发自循环（不是外面点火）

```
corectl loop
  → POST /v1/events {type: LoopRequested, dedupKey: <loop>:<round>}
  → eventbus（同一条主干：去重/派发/event_log 零旁路）
  → dispatch 表 {on: LoopRequested, dispatch: root-agent}
  → TriggerHub → WakeLog（唤醒投影 /v1/agents/wakes）
  → WakeNotifier（CORE_SYSTEM_WAKE_ADDR 显式开启）
  → POST 宿主 plugin /wake/spawn（固定载荷，不执行命令）
  → 宿主校验 type=LoopRequested ∧ agent=root → 单飞 pgrep
  → 执行部署侧 config.loopCommand / CORE_SYSTEM_LOOP_CMD（固定命令）
  → core-headless loop 会话启动（loop-next.md + 运行护栏）
```

失败语义（全部显式，不谎称成功）：

| 情形 | 行为 |
|---|---|
| 未配 `CORE_SYSTEM_WAKE_ADDR` | cored 只落唤醒投影，零出站（纯投影部署不翻转） |
| 未配 loop 命令 | 宿主 503；事件仍受理在账；日志明确 |
| 已有 loop 在跑 | 宿主 200 `already-running` + **pending 持久化**（同因合并，0600）；循环退出后定时重试自动启动，事件不丢 |
| 宿主不可达/启动失败 | cored stderr 注记；事件仍受理；下一事件重试 |
| cored 不可达 | CLI 非 0 退出 + HTTP 错误，不伪造回执 |

`corectl tick` 发布 `ReconcileTick`，触发 core-workflow 对账 run，**不**启动 loop 会话；两者语义分立。

**会话结束也是 CLI 提交**：loop 会话不得自行 `setsid` 点火下一轮；结束前用 `corectl loop` 提交下一轮（`ignite-loop.sh` 护栏 6）。若提交时本轮仍在收尾，宿主返回 `already-running` 并落 pending，退出后自动启动——循环的每一轮都由事件链驱动。

## 5. 生命周期

提交（CLI/任何主体）→ event_log 归档 → dispatch 判定 → 唤醒投影 → 宿主桥启动/单飞 → loop 会话执行 → SessionClosed / 下一轮事件 → 循环。事件可丢可重；循环正确性不依赖单条事件（P3 level-triggered），下一次 `LoopRequested` 或巡检事件会再次启动。

## 6. 与其他概念的关系

- **Apply**：`corectl apply` 是 Apply 的终端入口；dry-run/权限/乐观锁/事件与桌面一致。
- **Event**：`LoopRequested` 是注册事件类型；发布走既有发布面（source 服务侧恒 human）。
- **Workflow**：`ReconcileTick` 触发 core-workflow；`tick` 不越权造 run。
- **Agent**：唤醒投影锚 root；宿主桥只启动部署侧配置的 loop 命令，不发明 agent。
- **Console**：同一读面/写面；CLI 是桌面之外的第二入口，不是第二真相。
- **Permission**：请求级主体同一判定；无 role=拒绝，无旁路。
- **Context**：loop 会话开局仍按 R-CTX-8 装配四族上下文。

## 7. 设计规则

1. **同源**：每个命令必须映射既有读面或写面；CLI 无独立状态、无第二套 API/DB。
2. **写面唯一**：写命令只走 `POST /v1/apply`、`POST /v1/design-docs/apply` 与 `POST /v1/events`（secrets 走既有门控面）；禁止直连 DB/文件/进程。
3. **主体一致**：请求级主体与桌面同口径；缺省 admin 仅部署侧便利，可覆写为受限 role。
4. **事件点火**：自循环唯一触发=`LoopRequested` 事件；外部 ignite 脚本在桥验收后退役，不得与事件点火并行。
5. **单飞与去重**：同一 host/profile 已有 loop 会话=不重复启动，但事件**挂起 pending**（持久化、同因合并），循环退出后自动启动；事件 dedupKey 由调用方提供（缺省 CLI 时间戳）。
6. **命令固定**：宿主执行的 loop 命令是部署侧配置项；事件载荷只进日志，不参与命令构造（零注入面）。
7. **地址发现**：宿主就绪写 `~/.dsh/cored.addr`（0600）；CLI 读取优先级 `--server` > `CORED_ADDR` > 文件；地址属部署侧，不入公开仓。
8. **显式降级**：cored 不可达、桥缺席、命令未配、单飞命中——都必须有明确输出/状态码，不静默、不伪造成功。
9. **可审计**：事件回执 eventId/dedupKey、CLI 主体、宿主 spawned/already-running 日志三处可对账；`--json` 供自动化。
10. **不扩权**：v1 不提供审批动作/会话发送命令；下一段落地时仍走既有门控，不开旁路。


## 8. 可行性分析

| 风险 | 等级 | 说明 | 缓解 |
|---|---|---|---|
| cored 随机端口导致 CLI 不可用 | ⚠️中 | 每次重启端口变化 | 宿主就绪写 `~/.dsh/cored.addr`；CLI 缺省读取；`--server` 可覆写 |
| 重复启动循环 | ❗高 | 事件重放/多主体同时提交→多个 loop 会话抢写 | 宿主 `pgrep -f` 单飞 + `already-running`；事件 dedupKey；不重复 spawn |
| 命令注入 | ❗高 | 事件载荷进入 shell | 宿主只 spawn 固定配置命令，参数空数组，`shell=false`；载荷只进日志 |
| 权限旁路 | ❗高 | CLI 默认 admin 被滥用 | 与桌面同一主体判定；部署侧可覆写受限 role；公开文档只写机制 |
| 桥不可用/宿主重启 | ⚠️中 | 事件受理但 loop 不启动 | 显式 503/日志；下一事件重试；外部 ignite 保留到桥验收（过渡期） |
| 事件丢失/乱序 | ⚠️低 | 单条 LoopRequested 丢失 | level-triggered：下一事件/巡检事件再触发；不依赖单条 |
| CLI 与桌面双源 | ⚠️低 | CLI 自行拼状态 | 全部读 cored 现有端点；无本地状态；`--json` 原样透出 |
| 地址文件被其他 profile 覆盖 | ⚠️低 | 多 profile 同机写同一文件 | 仅 core-system 配 `coredAddrFile`；其他 profile 不写；文件 0600 |

**结论：可行。CLI 是既有控制面的薄客户端；事件点火复用既有事件总线/路由/唤醒面，新增的只有宿主唤醒桥与部署侧 loop 命令配置，零新写路径、零新权限模型。**

## 10. 域过滤

`--view core|business|all` 域过滤（默认随 profile：core profile=core、business profile=business；过渡期 all）、`get Concern`、`get ServiceDesc --scope business/<s>`——与控制台同源投影。**权威=[ScopeSystem.md](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/ScopeSystem.md) §2/§6**（本文只留指针）。

## 11. 自更新声明面（部署侧；CLI 只读）

**自更新是部署侧替换部署序列，不是 CLI 的自带命令**。§2 的边界不因自更新松动——CLI 仍不直接操作进程/文件/不拼 shell；它只读同一控制面的审计投影（`corectl get ServiceInstance`、`corectl events`），不新增写路径。

声明序列（顺序即契约，缺一步不得声称「已上线」）：

```
pull --ff-only → build（-ldflags 带 commit 戳）→ md5 比对 → 替换部署（.bak 留档 + 同目录原子 mv）
              → restart（新 bin 不重启不生效）→ 探针（在位 + version 回读 + 可选 HTTP）→ 留痕（逐行审计账）
```

- **幂等去抖三层**：①在装 commit == 源 HEAD → 跳过构建；②产物 md5 == 在装 md5 → 跳过替换部署；③`flock` 单飞 + 去抖窗口（默认 5 分钟）→ 重复调用只记 skipped。任一层命中都不动服务。
- **失败显式**：`pull` 只快进，分叉=失败退出（不 merge/reset）；构建/替换部署失败保留现版；探针失败=unverified，不谎称上线。
- **执行闸**：参考实现 `core_system_workservice/deploy/selfupdate_core.sh` 默认 dry-run（只把将执行的动作写进审计账）；只有部署侧显式 `SELFUPDATE_APPLY=1` 才真实替换部署并 restart。设计仓/单测机不置该变量——本文档只声明面，不在本机执行 restart。
- **可对账**：七步各自一行审计账（pull/build/md5+swap/restart/probe/trail），与 ServiceInstance.status 回写 + event_log 同口径。

## 12. 设计文档同步与拉取

设计文档走[查询与写入边界](cored-bridge.md#设计文档面)的设计文档面。`corectl get` 与 `cat` 只访问对象面，`DesignDoc` 不是注册的对象类型，读不到设计文档。命令行对设计文档只有一个写命令，读取使用同一 HTTP 读面。

| 动作 | 命令 | 底层 |
| --- | --- | --- |
| 把本地文档提交到设计仓 | `corectl design-apply --path <仓内路径> [--repo <仓>] [--dir <本地仓目录>] [--dry-run]` | 先 `GET /v1/design-docs/{repo}/{path}` 取基线，再 `POST /v1/design-docs/apply` |
| 读取文档 | `curl` 加 `jq`，见下文 | `GET /v1/design-docs` 与 `GET /v1/design-docs/{repo}/{path}` |

### 同步

- `--path` 是仓内相对路径，必填。`--repo` 缺省时取 `--dir` 的 origin 远端仓名，取不到时用目录名。源文件缺省为 `<dir>/<path>`，可用 `-f` 另行指定。
- 基线由 `--base-sha` 给出。缺省先读取远端当前的 `sha`，文档不存在时按新建处理。远端已变化时提交返回 409，重新读取正文后再改。
- `--dry-run` 只做准入检查，不写入。请求体上限 4 MiB。
- 变更来源随请求提交。`--from-git` 缺省开启，从该文件最近一次提交信息里提取 `core/trigger-*`。`--commit` 指定其他提交，`--trigger-run`、`--trigger-event`、`--trigger-issue`、`--trigger-kind`、`--lesson-repeat` 直接给出。命令行给出的值优先于侧车和正文里的同名标签。
- 退出码为 0、1、2，分别表示成功、请求失败和用法错误。请求失败时 stderr 是 `HTTP <状态码>: <响应体>`。`--json` 输出紧凑 JSON。
- `corectl publish` 是另一条通路。它把本地文档对齐到 GitHub 仓库并回读校验，不写 cored。

### 拉取

读面不提供打包下载，按清单翻页后逐篇读取。地址由 `--server` 或 `CORED_ADDR` 给出。实例启用鉴权时用 `--token` 携带令牌，缺省读环境变量 `CORED_TOKEN`，命令行以 Bearer 头发送。

```bash
# 一篇文档的正文
curl -fsS -H "Authorization: Bearer $CORED_TOKEN" "$CORED_ADDR/v1/design-docs/<repo>/<path>.md" | jq -j '.content'
```

```bash
# 一个仓的全部文档落到当前目录
set -o pipefail
REPO=<repo>; mkdir -p "$REPO"; cursor=
while :; do
  page=$(curl -fsS -H "Authorization: Bearer $CORED_TOKEN" "$CORED_ADDR/v1/design-docs?repo=$REPO&limit=100${cursor:+&cursor=$cursor}")
  printf '%s' "$page" | jq -r '.items[].path' | while IFS= read -r p; do
    case "$p" in /*|../*|*/../*|*/..) continue ;; esac      # 只接受仓内相对路径
    enc=$(printf '%s' "$p" | jq -sRr @uri | sed 's#%2F#/#g')   # 逐段转义，保留路径分隔符
    mkdir -p "$REPO/$(dirname "$p")"
    curl -fsS -H "Authorization: Bearer $CORED_TOKEN" "$CORED_ADDR/v1/design-docs/$REPO/$enc" \
      | jq -j '.content' > "$REPO/$p" || { rm -f "$REPO/$p"; echo "读取失败: $p" >&2; }   # -j 原样输出；-r 会多一个换行
  done
  [ "$(printf '%s' "$page" | jq -r '.hasMore')" = true ] || break
  cursor=$(printf '%s' "$page" | jq -r '.nextCursor')
done
```

`jq -j` 原样输出正文。换成 `-r` 会在末尾多出一个换行，字节数与 `bytes` 对不上。翻页时保持筛选参数不变，游标与筛选绑定。落盘后把文件与清单里的 `sha` 比较，核对是否完整。
