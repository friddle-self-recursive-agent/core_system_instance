# 远程界面（Surface）与桥接协议

远端 Agent 需要让用户看见或操作界面时，使用 Surface：终端、网页、屏幕、文档、3D 模型或外部链接。控制面在 cored 的 Surface Manager（`internal/surfaces`），数据面在 Surface Bridge（`internal/surfacebridge`）；执行机运行 Host Bridge（`cmd/connectops-surface-bridge`）。概念见 core_system `concepts/surface.md`。

## 对象与状态

Surface 是运行时记录，不写入文档库。公共投影包含 id、kind、adapter、renderer、title、hint、purpose、state、capabilities、interactive、control、source、policy、meta 与有效期；目标 URL、打开请求与完成载荷只在服务端保存。状态为 `requested → starting → ready → active ↔ detached → closed/expired/failed`；宿主离线标记 `unavailable`（原因 `host_offline`）。

绑定运行的界面计入每运行活动上限；幂等键（key）在相同连接器/运行/会话内复用存活界面。关闭或过期会释放宿主资源；持久 tmux 等资源由适配器决定是否可重连。

## 接口

用户面（需要登录或单机信任，与 Agent 终端同级）：

| 接口 | 用途 |
| --- | --- |
| GET /v1/surfaces | 列出可见界面（过滤 run/sessionId/connector/state/kind） |
| GET /v1/surfaces/{id} | 读取公共投影（不含目标地址/token） |
| POST /v1/surfaces/{id}/attach | 打开前确保宿主就绪，签发 viewer 票据与路径（mode=control\|observe） |
| GET /v1/surfaces/{id}/stream | 终端/屏幕 WebSocket；终端 binary=终端数据/输入、text=JSON resize；屏幕 binary=帧封装、text=JSON input 事件 |
| /v1/surfaces/{id}/proxy/* | web 界面受控代理（HTTP、子资源与 WebSocket 升级；ticket 查询参数或路径限定 Cookie） |
| /v1/surfaces/{id}/artifact/ | 文档/模型文件流（ticket 查询参数或路径限定 Cookie；Content-Type 来自宿主） |
| POST /v1/surfaces/{id}/control | take / release / pause / resume 控制权 |
| POST /v1/surfaces/{id}/close | 关闭界面并释放宿主资源 |
| GET /v1/surfaces/{id}/open | link 界面受控 302 跳转（策略复检、no-store、no-referrer） |

宿主/连接器面（机械凭据 `Authorization: Bearer $CORE_SYSTEM_SURFACE_HOST_TOKEN`，不依赖用户登录闸）：

| 接口 | 用途 |
| --- | --- |
| POST /v1/surface-hosts/register | 登记宿主（connector + provider），返回 hostId 与 connectPath |
| GET /v1/surface-hosts/{id}/connect | Host Bridge 出站 WebSocket（SBP 帧） |
| POST /v1/surfaces/requests | 连接器声明界面请求；按 ConnectorOps `spec.surfaces` 校验，绑定会话时写入对话卡片 |

旧路径 `GET /v1/agent-terminal/{run}/{name}` 与 `config.terminalOp` 保留兼容；后者解析为一条 `terminal/pty` Surface 声明。

## 声明与策略

ConnectorOps 的 `spec.surfaces` 显式列出 kind/adapter/entry/capabilities/persistent/targets/requires；未声明的 kind 返回 `unsupported_kind`。`spec.reverseHost.enabled` 打开出站宿主连接。`trustLevel: external` 的连接器不自动弹窗、不自动打开外部链接。

默认策略：卡片优先、需要用户点击；外部链接只允许 https（可配置），拒绝内嵌凭据与私有/回环地址；网页代理目标限制为宿主回环或声明入口；票据绑定用户、界面与模式并有有效期；只读票据的输入在服务端丢弃；认证类界面 `userOnly`。公开读面与日志不得出现远端地址、token 与票据。

策略来自 Scheme `spec.runtime.surfaces`，Surface Manager 每次受理/attach 现读（热刷新）：`enabled`、`ttl`、`ticketTTL`、`maxActivePerRun`、`singleController`、`allowTakeover`、`allowedKinds`、`open.{default,autoPopup,requireUserGesture,allowedExternalSchemes,allowOrigins,blockPrivateNetwork,displayDestination}`、`trust.externalConnector.autoPopup`。其中标量叶子列入 `/v1/scheme/tunable`（控制台「运行配置」的「远程界面」组）；`externalConnector.autoPopup` 默认 false，外部连接器始终需用户点击/卡片。

## SBP v1

一种协议两种承载：反向模式为 Host Bridge 出站 WebSocket（binary 消息）；Pull 模式为 `connectops-surface-bridge --stdio` 的 stdin/stdout。首帧为 JSON `hello`（protocol、host{connector,provider,revision}、adapters、limits），服务端回 `hello.ack`。

帧头 8 字节：`type:1 | flags:1 | streamId:2 | length:4`（大端），后跟 payload。类型：

- `HELLO(1)` / `HELLO_ACK(2)`：JSON 握手。
- `CONTROL(3)`：JSON 控制消息。Surface 级：`surface.open {surfaceId,kind,adapter,request}`、`surface.ready {meta,capabilities}`、`surface.error {code,message}`、`surface.close`、`surface.closed`、`surface.complete {result}`、`surface.event {name}`。流级：`stream.open {streamId,surfaceId,profile,cols,rows,options}`、`stream.opened`、`stream.rejected {code,message}`、`stream.close`、`resize`、`http.req {method,path,headers}`、`http.resp {status,headers}`、`input`、`flow`、`ping/pong`。
- `DATA(4)`：绑定 streamId 的负载。pty 为原始字节（双向）；http 为请求/响应 body 块；屏幕/文件等按 profile 定义。
- `END(5)`：半关闭流（JSON `{code,message}`）；http 请求无 body 也发送 END 结束输入。

profile：`pty`（终端）、`http`（每请求一 stream）、`ws`（WebSocket 原始字节隧道）、`frames`（屏幕帧）、`file`（文档/模型 artifact）、`webrtc`/`rfb`（预留）。HTTP 代理以 `http.req` 开始一个 stream，Host Bridge 适配器回 `http.resp` + DATA + END；并发请求各自占用 streamId。单帧上限 1 MiB、每宿主流数量上限由 hello 协商；慢宿主/慢浏览器不得阻塞其他流。

扩展流：
- **WebSocket 代理**：浏览器请求 `/v1/surfaces/{id}/proxy/*` 携带 `Upgrade: websocket` 时，Bridge 发送 `ws.open {streamId, surfaceId, path, headers}`；Host 适配器连接宿主回环目标并透传升级请求（`Origin` 改写为目标源），回 `ws.opened {status, headers}` 后两端以 DATA 帧双向转发原始字节；Bridge 用 `http.Hijacker` 把 101 响应写回浏览器并直通连接。非 101 状态原样回写并关闭。
- **屏幕帧**：Host `ScreenAdapter` 按请求 `{capture, input?, intervalMs?}` 周期运行捕获命令（stdout 输出一张 PNG/JPEG），封装为 `[codec:1][width:u32][height:u32][imageBytes]`（大端；codec 1=png, 2=jpeg）经 `frames` stream 的 DATA 帧推送；`input` 命令 stdin 接收每行一条 JSON 输入事件（pointer/key/text/wheel）。只读票据的 input 在服务端被拒绝。
- **文档/模型 artifact**：Host `DocumentAdapter`/`ModelAdapter` 接收 `{path, name?, command?, format?}`（绝对路径；可选转换命令以 `SURFACE_INPUT` 与 `SURFACE_OUTPUT_DIR` 环境变量运行，产出文件取输出目录首个文件）。`artifact.req {path}` → `artifact.resp {status, headers}` + DATA + END。控制台文档渲染 PDF/HTML（HTML sandbox）/图片/文本，其余格式提示下载；模型渲染支持 OBJ、ASCII/二进制 STL、GLB 与内嵌 GLB 的 glTF。

## Host Bridge

`connectops-surface-bridge --connector <name> [--provider <name>] [--revision N]`：

- `--connect <cored-url> --token <token>`：向 `POST /v1/surface-hosts/register` 登记后连接 `/connect`，断线指数退避重连并重新登记。
- `--stdio`：走 Pull 模式（stdin/stdout 只承载 SBP 帧，日志走 stderr）。
- 适配器：`pty`（`--pty-command`、`--allow-command`、`--cwd`）、`web`（`--web-target name=url`；仅允许回环 http(s) 目标，支持 HTTP 与 WebSocket 升级）、`screen`（`capture` 图像帧与 `input` 事件注入）、`document`/`model`（`--artifact-root` 限定允许目录；文件或转换命令产出）。未加载或未声明的 kind 返回 `unsupported_kind`。
- **Pull 自动拉起**：优先匹配在线的反向 Host Bridge；否则 cored 经 ConnectorOps 机器通道（`machineRuntimeChannel` + `SSHCLIChannel.Stdio`，或本机进程）启动 `<surfaceBridgeBinary> --stdio --connector <name> --provider <provider> --revision <rv>`，读取 hello 后按同一 SBP 服务。二进制取 ConnectorOps `spec.config.surfaceBridgeBinary`，其次 `config.binary` 含 `surface-bridge` 时复用，否则缺省 `connectops-surface-bridge`。同一 `(connector, provider)` 复用已有 Pull 宿主连接，断开后下次请求重新拉起。

Host Bridge 不做策略裁决；open/close/input 由 Surface Bridge 下发。断线时 Surface Manager 标记该连接器/机器的活动界面 `unavailable/host_offline`，旧流关闭且不静默拼接。

## 远程打开页面与外部链接

Surface 请求来源包括连接器反向 `POST /v1/surfaces/requests` 与会话工具。绑定 `sessionId` 时在会话转录写入 `surface` 卡片（链接到 `?surface=<id>` 独立页）。默认 `openMode=card`、`autoPopup=false`（受信连接器满足活跃会话与新请求时可允许自动弹窗；外部来源始终关闭）。link 类型只返回目的域与受控 `/open` 跳转，不在详情/卡片中暴露 URL 或 token；`/open` 再次校验协议、来源白名单、私有网段与内嵌凭据。

网页代理重写 Set-Cookie 名称为界面前缀并限制 Path 到 `/v1/surfaces/{id}/proxy/`；转发请求时仅还原该前缀的 Cookie，控制台会话 Cookie 不进入远端。控制台以 sandbox iframe 加载（不含 allow-same-origin）。外部页面不反向代理（OAuth/登录由受控跳转完成）。

## 验收

- 未声明 kind 的请求返回 `unsupported_kind`，Surface 标 `failed`；宿主离线返回 `host_offline`，不生成假界面。
- 终端：`POST /v1/surfaces/{id}/attach` 后经 `/stream?ticket=` 收字节并可输入；只读票据写入被丢弃；关闭后 Surface 转 `detached/closed`。
- Web：`/proxy/*?ticket=` 加载页面并通过代理完成子请求；详情不含目标地址。
- Link：详情不含 URL 与 token；`/open` 302 到原目标；私有地址与 http 目标被拒绝。
- 宿主重启或重连后旧流报错关闭；Surface 可由 attach 重新触发打开（幂等键复用）。
