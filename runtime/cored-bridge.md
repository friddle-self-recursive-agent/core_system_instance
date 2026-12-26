# cored 查询与写入边界

| 查询 | 用途 | 不能由它推断的事实 |
| --- | --- | --- |
| GET /v1/version | 确认程序构建版本 | 内置文档是否已被单独编辑 |
| GET /v1/design-docs | 按仓和路径枚举当前文档 | 运行时对象是否使用相同值 |
| GET /v1/builtins | 查看内置对象与文档版本 | 是否产生了新运行 |
| GET /v1/session-policy | 查询有效策略和引用版本 | 本轮已读取的全部正文 |
| GET /v1/workflows/runs | 核对执行和等待状态 | 变更已经发布 |

提交文档时携带 repo、path、baseSha、content 和变更来源。先预检。实际写入发生冲突时重新读取正文与基线，已产生的回执按资源和版本核对。详细步骤见[文档版本](docs.md)。

## 设计文档面

`/v1/design-docs` 及其子路径读写设计仓里的 Markdown 文档。读取的是已提交的 HEAD 正文，工作树中未提交的改动不出现。可读的仓由 `--design-repo` 注册，加上文档库自带的内置仓 `cored-builtin`。两者都没有时整个面返回 503。`corectl get` 与 `cat` 只访问对象面，读不到这些文档。

| 端点 | 用途 | 参数与返回 | 失败形态 |
| --- | --- | --- | --- |
| GET /v1/design-docs | 列出各注册仓的文档 | `repo` 按仓过滤，`q` 匹配仓与路径。返回 `count`、`repos`、`docs`，每项给出 `repo`、`path`、`sha`。给出 `limit`（1 至 100，缺省 50）或 `cursor` 时另返回 `items`、`nextCursor`、`hasMore`。游标与当次筛选绑定 | 面未装配 503。`limit` 越界或游标失效 400 |
| GET /v1/design-docs?view=catalog | 带标题、类型、系统和标签的目录 | 过滤 `repo`、`q`、`scope`、`system`、`system_group`、`docType`、`tag`。`tree=1` 按完整家系翻页。`familyOf` 取 `DesignDoc/<repo>/<path>`，返回上下级 | 同清单。无权查看的文档不出现在结果里 |
| GET /v1/design-docs/<repo>/<path> | 读取一篇正文 | 返回 `content`、`sha`、`bytes`、`lastCommit`、`docType`、`title`，以及侧车里的 `meta` 与 `provenance`。`format=pdf` 导出 PDF，可带 `sha` 防止导出旧版 | 路径不在白名单 403。仓未注册、文件不存在或无权查看 404。无导出权限 403。正文已更新 409。PDF 服务不可用 503 |
| GET /v1/design-docs/history/<repo>/<path> | 查看写入记录和正文版本 | 缺省返回写入审计 `entries`，`limit` 限制条数。`versions` 返回该路径的正文版本清单，每页 50 条，用 `offset` 翻页。`version` 取版本标识前缀，返回该版本的 `sha` 与 `content` | 审计未接线或仓库不支持版本 503。版本不存在 404。`offset` 非法 400 |
| GET /v1/design-docs/draft/<repo>/<path> | 读取尚未提交的草稿 | 返回 `content`、`baseSha`、`fieldManager`、`summary`、`updatedAt` | 无草稿 404。草稿缓存未配置 503 |
| GET /v1/design-docs/inspection/<repo>/<path> | 机械核对正文里的链接、对象键和审计报告 | 返回 `findings`（异常、优化、失效三类，各带证据与建议）、`summary`、`reports` 和可写回正文的 `sectionMarkdown` | 同单篇读取 |
| GET /v1/design-docs/alignment | 按系统检查文档是否齐全 | 不带参数返回仓与系统清单。给出 `system` 与 `repo` 时返回对齐计划 `documents`、`findings` 与 `digest`。带相同的 `digest` 再查只返回摘要 | 系统名无效 400。仓未注册或为内置仓 404。文档或草稿已变化 409 |
| POST /v1/design-docs/draft | 保存草稿 | 请求体 `{repo, path, content, fieldManager, reasonRef}`，可选 `baseSha`、`expectedUpdatedAt`、`summary`、`sessionId`、`planConfirmed`、`fromAnswer`、`refCheck`。返回 `action: staged` | 写面未开启 405。路径不在白名单 403。草稿已被他人改写或来源检查未过 409 |
| DELETE /v1/design-docs/draft/<repo>/<path> | 丢弃草稿 | `expectedUpdatedAt` 只删除该版本的草稿。返回 `action: discarded` | 写面未开启 405。无草稿 404。版本不符 409 |
| POST /v1/design-docs/apply | 预检或提交一篇文档 | 请求体 `{repo, path, baseSha, dryRun, fieldManager, reasonRef}`，另带 `content` 或 `fromDraft`。返回 `action`（create、update、noop、dry-run）与 `sha`，真实写入时带 `commit` 与 `event` | 写面未开启 405。路径不在白名单或权限不足 403。公开仓检查未过 400 并带 `violations`。基线不符或工作树有未提交改动 409 |
| POST /v1/design-docs/apply-batch | 提交同一仓的一批文档 | 请求体 `{repo, fieldManager, reasonRef, files, dryRun, decision, review}`，`files` 每项为 `{path, baseSha, content, expectedDraftAt}`。先以 `dryRun` 取得 `review`，再带同一批内容、`decision` 与 `review` 正式提交。预检覆盖全部文件，任一失败则不写入 | 形态不符 400。确认与本批内容不对应 409。单个文件失败时沿用 apply 的状态码 |

### 共同约束

- 鉴权与其他 `/v1` 端点是同一道闸，读写同闸。启用任一认证源后，未认证的请求返回 401。认证方式为 Bearer 头、查询参数 `token`、会话 Cookie、客户端证书或登录会话。认证在场时主体取认证结果，请求体里的 `subject` 不生效。
- 路径只接受注册仓内的相对 `.md` 路径，不进入 `.git`。侧车 `<path>.metadatainfo` 随正文的 `meta` 与 `provenance` 返回，不能单独读取。
- `sha` 是读面返回的版本标识。Git 仓是 HEAD 的 blob 标识，内置仓是文档库记录的版本摘要。`baseSha` 原样回传，空串表示新建。
- 内置仓只能修改本次构建随附的路径，写入追加新版本，不产生 Git 提交。`chat-modes/` 下的文档不超过 48 KiB。
- 写入依次经过权限 `core/design-docs`、冲突标记检查和公开仓的 R-PUB-1 检查，通过后在设计仓本地提交并发送 `SystemChannel` 事件，不推送远端。部署侧可用 `--design-docs-internal` 关闭公开仓检查。请求体上限为 4 MiB，批量提交为 16 MiB。
- 来自会话回答的写入带 `fromAnswer`，须同时带 `refCheck` 并声明已比对且无冲突，否则 409。会话策略要求确认时须带 `designConfirmed`。正文 frontmatter 里的文档引用不符合 Scheme 时返回 422。
- `triggerRun`、`triggerEvent`、`triggerIssue` 记录变更来源，写入审计行和侧车的 `metadata.labels`。
- 读面不提供打包下载。取整仓文档时按清单逐篇读取，命令行示例见 [CLI](cli.md) 第 12 节。

远程界面使用 `/v1/surfaces`、`/v1/surface-hosts` 与 `/v1/surfaces/requests` 接口，宿主凭据为 `CORE_SYSTEM_SURFACE_HOST_TOKEN`；帧协议与验收见[远程界面与桥接协议](surfaces.md)。
