# nonebot-plugin-lyric-relay

群友发一句歌词，机器人认出是哪首歌，接着唱下一句 —— 基于 NoneBot2 + OneBot v11 的群聊歌词接龙插件。

[![PyPI](https://img.shields.io/pypi/v/nonebot-plugin-lyric-relay.svg)](https://pypi.org/project/nonebot-plugin-lyric-relay/)
[![Downloads](https://img.shields.io/pypi/dm/nonebot-plugin-lyric-relay.svg)](https://pypi.org/project/nonebot-plugin-lyric-relay/)
[![Python](https://img.shields.io/badge/Python-%3E%3D3.10-blue.svg)](https://www.python.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![NoneBot2](https://img.shields.io/badge/NoneBot2-2.x-blueviolet.svg)](https://nonebot.dev/)
[![OneBot v11](https://img.shields.io/badge/OneBot-v11-orange.svg)](https://github.com/botuniverse/onebot-11)

> 默认使用纯本地规则 + 曲库证据判定，**不调用任何大模型，也不需要 API Key**；只想试着玩，装上就能用。

## 效果预览

群友随手打一句歌词，机器人只回下一句，像在对唱：

```text
群友 A：从前从前有个人爱你很久
机器人：但偏偏风渐渐把距离吹得好远
群友 B：刮风这天我试过握着你手
机器人：但偏偏雨渐渐大到我看你不见
群友 A：还要多久我才能在你身边
机器人：等到放晴的那天也许我会比较好一点
```

多人一句一句轮流发，也能一直接下去（连续接窗口内不会被冷却打断）：

```text
群友 C：如果我说我真的爱你
机器人：谁来收拾那些被破坏的友谊
群友 D：如果我忍住这个秘密
机器人：温暖冬天就会遥遥而无期
```

想确认某句是哪首歌，直接用命令查：

```text
群友 E：/什么歌 我听见雨滴落在青青草地
机器人：🎵 《小幸运》- 田馥甄
        （对应歌词：我听见雨滴落在青青草地）
```

引用机器人刚接的那句再 `@机器人` 说「继续」，会接着往下接：

```text
群友 F（引用机器人刚接的歌词并 @机器人）：继续
机器人：从前从前有个人爱你很久
```

不想先唱一句？直接点歌，机器人从第一句开始起头：

```text
群友 G：@机器人 唱个 灭霸全家福
机器人：灭霸的爸爸是灭建国
群友 G：灭建国 灭大春
机器人：灭霸的妈妈灭桂芬
```

接龙中想确认正在唱哪首，不用带歌名直接问：

```text
群友 H：@机器人 什么歌
机器人：🎵 《灭霸全家福》- 雷米克斯
        上一句接的是：「灭霸的妈妈灭桂芬」
        想换一首直接发那首歌的歌词，或者发「唱个 歌名」。
```

带着 emoji 唱，接的下一句也会带上同样的装饰：

```text
群友 I：🎶如果你不爱我🎶
机器人：🎶你用爱换走青春 我还留下了什么🎶
```

## 特性

- **自动识曲接下一句**：群里发一句歌词即触发，不需要命令，也不需要 `@机器人`；机器人从曲库定位到这一行，只回下一句。
- **连续对唱 / 多人轮流**：接上之后的一段时间内，换个人接着唱同一首歌也能马上接，不会被冷却打断，一句一句轮流发也能接下去。
- **只发歌词，不带歌名**：默认 `plain` 模式只发下一句，不做歌名科普；想带上署名再切到 `context` 模式。
- **`/什么歌` 查询**：不接龙也能查「这句是哪首歌」，返回歌名、歌手和命中的那一句；`/歌词` 是它的别名。
- **防刷屏**：同一首歌在冷却期内不重复接；窗口内只挡「同一句又发一遍」；把机器人刚接的那句原样复读则算接着对唱，会继续往下接。
- **引用消息正确处理**：自己打的字永远是主信号；引用别人的话只当「上一句」的上下文，不会把别人的聊天当歌词接；引用机器人的消息并 `@机器人`，则接着往下接。
- **默认纯本地规则、零 API Key**：版式判定在本地完成，判定结果来自曲库逐行比对，默认不调用任何模型。
- **可选 LLM**：显式打开后才启用，且只在本地版式分极低、曲库也没有证据时兜底；模型给的歌名仍要回曲库验证。
- **lrclib + 网易云双源**：lrclib 为主（免费、无需 Key），网易云公开接口按内容搜索兜底，覆盖 lrclib 没收录的歌。
- **按群开关（可选）**：默认装上就全群可用；需要按群控制时打开按群开关，群管用 `/歌词开关 on|off` 单独切换。
- **可离线单测**：74 个单元测试不联网、不依赖 NoneBot 运行时，用假曲库和假模型注入。
- **只唱半句也能接**：「痴情不是罪过」是「痴情不是罪过 忘情不是洒脱」的前半句，按分句子串匹配，不会被长行稀释。
- **带 emoji 唱歌会回带**：「🎶如果你不爱我🎶」→ 接的下一句也带 🎶，一来一回更像对唱。
- **连续两句同歌就锁定**：连着两句都对上同一首歌后，认定正在唱这首——之后 4~6 字的残句也能接上，同时消掉「同一句在多首歌里」的歧义。
- **日常闲聊不接**：「今天天气不错」「希望人没事」这类短句即使同名词/歌词也不接（闲聊用语否决）。
- **@ 别人时闭嘴**：消息里 @ 了别的 bot 或群友（含 @全体），那是在跟人说话，不接歌词。

## 快速开始

### 安装

已发布到 PyPI：<https://pypi.org/project/nonebot-plugin-lyric-relay/>

```bash
# 推荐：用 NoneBot CLI 安装（会自动写进 pyproject.toml 的 [tool.nonebot]）
nb plugin install nonebot-plugin-lyric-relay

# 或者直接 pip 安装
pip install nonebot-plugin-lyric-relay
```

装最新开发版（GitHub main）：

```bash
pip install git+https://github.com/EricScottLin/nonebot-plugin-lyric-relay.git
```

或者手动 clone 到 bot 的 `plugins/` 目录（需要自己补装依赖）：

```bash
cd /path/to/your-bot/plugins
git clone https://github.com/EricScottLin/nonebot-plugin-lyric-relay.git lyric-relay-src
cp -r lyric-relay-src/nonebot_plugin_lyric_relay .
```

手动方式不会自动安装依赖，请自行安装 `pyproject.toml` 里列出的依赖：`nonebot2`、`nonebot-adapter-onebot`、`nonebot-plugin-localstore`、`httpx`、`pypinyin`。用 `nb` 创建的项目会自动加载 `plugins/` 目录下的插件，也可以把插件名写进 `pyproject.toml` 的 `[tool.nonebot]` 配置。

### 可选依赖

```bash
pip install nonebot-plugin-lyric-relay[scheduler]   # 定时清理与定时落盘
pip install nonebot-plugin-lyric-relay[zh]          # 更精确的繁简转换（opencc）
```

都不装也能正常使用：不装 scheduler 时只在退出时保存一次索引。

### 最小配置

默认配置就能跑：不写任何配置也不会调用模型、不需要 API Key。下面几项就是默认值，写出来只是为了说明清楚：

```dotenv
# 总开关：想临时停掉就改成 false
LYRIC_RELAY_ENABLED=true
# 默认 false = 所有群都能用；true = 每个群单独开关
LYRIC_RELAY_PER_GROUP_SWITCH=false
# 默认 false = 纯本地判定，不调用任何大模型
LYRIC_RELAY_USE_LLM=false
```

### 前置条件

- Python >= 3.10。
- NoneBot2 2.x，并安装 `nonebot-adapter-onebot`（OneBot v11 适配器）。
- 一个 OneBot v11 协议的 QQ 协议端，例如 NapCat、LLOneBot，按协议端文档接入 NoneBot。
- 插件只响应群消息，私聊不会触发；真正的 QQ 接入方式取决于你选的协议端和适配器配置。

## 配置

所有配置项以 `LYRIC_RELAY_` 开头，写在 NoneBot 的 `.env` 里（NoneBot 读取时大小写不敏感，文档统一用大写）。以下默认值来自 `nonebot_plugin_lyric_relay/config.py`。

### 总开关与接龙手感

| 键 | 默认值 | 说明 |
|---|---|---|
| `LYRIC_RELAY_ENABLED` | `true` | 插件总开关；关掉后所有群都不响应 |
| `LYRIC_RELAY_EVIDENCE_WINDOW` | `120` | 共识锁定窗口（秒）：连续两句同歌后，这段时间内认定正在唱这首 |
| `LYRIC_RELAY_EVIDENCE_MIN` | `2` | 共识锁定需要连续命中几句 |
| `LYRIC_RELAY_ECHO_EMOJI` | `true` | 接龙时回带对方消息首尾的 emoji（「🎶如果你不爱我🎶」→ 也带 🎶），首尾各最多 4 个 |
| `LYRIC_RELAY_AUTO_REPLY` | `true` | 识别到歌词后是否真的回复；`false` = 只识别不接，适合先观察 |
| `LYRIC_RELAY_REPLY_MODE` | `plain` | `plain` = 只接下一句；`context` = 再接一行「—— 歌名 - 歌手」 |
| `LYRIC_RELAY_COOLDOWN` | `45` | 同一群、同一首歌两次接龙的最小间隔（秒）；只挡同一首，换歌和连续对唱不受影响 |
| `LYRIC_RELAY_RELAY_WINDOW` | `120` | 接龙成功后的「连续接」窗口（秒）；窗口内别人接着唱会继续接 |
| `LYRIC_RELAY_SAME_SONG_TTL` | `900` | 记住「当前正在接的歌」多久（秒），避免轻易换歌 |
| `LYRIC_RELAY_CROSS_USER_WINDOW` | `90` | 连续接龙时，上一条**别人**发的消息也能拼进候选的秒数（`0` = 不拼） |
| `LYRIC_RELAY_ATTACHMENT_WINDOW` | `20` | 最近的零散消息也可以作为歌词片段候选的时长（秒） |
| `LYRIC_RELAY_BURST_WINDOW` | `12` | 同一个人连续发、间隔不超过该秒数时，视为同一段歌词 |
| `LYRIC_RELAY_MAX_SEGMENTS` | `4` | 一段歌词最多由几条消息拼成（`1`~`8`） |

### 曲库

| 键 | 默认值 | 说明 |
|---|---|---|
| `LYRIC_RELAY_SOURCE` | `lrclib,netease` | 曲库来源顺序；目前支持 `lrclib`、`netease`，写了不支持的值会被过滤并回落到两者都启用 |
| `LYRIC_RELAY_NETEASE_FALLBACK` | `true` | lrclib 没收录时，用网易云公开接口按内容搜索兜底；关掉后所有网易云请求停用 |
| `LYRIC_RELAY_LRCLIB_BASE` | `https://lrclib.net` | lrclib 基地址，可换成镜像 |
| `LYRIC_RELAY_TIMEOUT_SECONDS` | `6.0` | 单次曲库请求超时（秒，`2`~`30`） |
| `LYRIC_RELAY_MAX_SONG_LINES` | `400` | 单首歌最多取多少行歌词（`10`~`2000`） |
| `LYRIC_RELAY_CACHE_SONGS` | `500` | 进程内缓存多少首歌的歌词（`0`~`5000`） |
| `LYRIC_RELAY_CACHE_LINE_INDEX` | `200000` | 本地歌词行索引最多保存多少行（超了淘汰最久未用的） |

### 判定（免验证路径）

| 键 | 默认值 | 说明 |
|---|---|---|
| `LYRIC_RELAY_VERIFY_WITHOUT_LLM` | `true` | 版式明显像歌词时，先用「按内容搜歌 + 逐行比对」找证据；搜不到就当聊天，不调模型 |
| `LYRIC_RELAY_QUICK_VERIFY_TIMEOUT` | `15.0` | 免验证路径的超时（秒，`1`~`30`）；超时会交给模型判定（若启用），不会直接当成不是歌词 |

### 匹配阈值

| 键 | 默认值 | 说明 |
|---|---|---|
| `LYRIC_RELAY_MIN_MATCH_CHARS` | `6` | 「整行精确命中」要求的最少有效字数；太短的日常短语在曲库里大量存在，容易误接 |
| `LYRIC_RELAY_MIN_SCORE` | `0.78` | 片段与歌词行的最低相似度，实测校准值；调高更容易漏接，调低更容易误接 |
| `LYRIC_RELAY_HINT_BONUS` | `0.12` | 模型给出歌名/歌手线索时，对该歌的加分（`0`~`0.4`） |

### 按群开关

| 键 | 默认值 | 说明 |
|---|---|---|
| `LYRIC_RELAY_PER_GROUP_SWITCH` | `false` | `true` = 每个群单独开关（群管用 `/歌词开关 on\|off`），状态保存在插件数据目录 |
| `LYRIC_RELAY_DEFAULT_ENABLED` | `true` | 按群开关模式下，没设置过的群默认是开还是关 |

### 可选模型

模型兜底走 OpenAI 兼容的 `/chat/completions` 接口，`LYRIC_RELAY_LLM_API_BASE` 一般填到 `/v1` 这一层（例如 `https://api.example.com/v1`）。

| 键 | 默认值 | 说明 |
|---|---|---|
| `LYRIC_RELAY_USE_LLM` | `false` | 是否启用模型兜底；默认只用本地规则 + 曲库证据 |
| `LYRIC_RELAY_LLM_FALLBACK_SCORE` | `0.3` | 本地版式分低于该值、且免验证路径也没找到证据时才会问模型（`0` = 永不问） |
| `LYRIC_RELAY_LLM_API_BASE` | （空） | 模型接口地址；留空时读取通用 `LLM_API_BASE` |
| `LYRIC_RELAY_LLM_API_KEY` | （空） | 模型 Key；留空时读取通用 `LLM_API_KEY`，代码里没有任何硬编码密钥 |
| `LYRIC_RELAY_LLM_MODEL` | （空） | 模型名；留空时读取通用 `LLM_MODEL` |
| `LYRIC_RELAY_LLM_TIMEOUT_SECONDS` | `15.0` | 模型请求超时（秒，`3`~`120`） |
| `LYRIC_RELAY_LLM_MAX_TOKENS` | `800` | 模型输出 token 上限（`64`~`4096`） |
| `LYRIC_RELAY_LLM_MIN_CHARS` | `5` | 短于该字数的消息不调模型 |
| `LYRIC_RELAY_LLM_MAX_CHARS` | `60` | 长于该字数的消息不调模型（太长不像歌词，还会拖慢响应） |
| `LYRIC_RELAY_LLM_BATCH_SIZE` | `6` | 一次最多判定几条消息 |
| `LYRIC_RELAY_LLM_BATCH_WAIT` | `1.5` | 攒批等待上限（秒）；`0` = 不等待（延迟最低，但不会合并请求） |

## 命令

| 命令 | 说明 |
|---|---|
| `/什么歌 <歌词片段或歌名>` | 查这句是哪首歌：回复歌名、歌手，并附带命中的那一句 |
| `/歌词 <歌词片段或歌名>` | 同上（别名）；另有别名 `/查歌词`、`/这是啥歌`、`/这首歌是什么` |
| `唱个 <歌名>` | 点歌：机器人回这首歌的第一句起头，之后接着唱就顺延。也认 `唱一首`、`唱首`、`来一首`、`放首`；群里直接发、或 `@机器人 唱个 X` 都可以 |
| `什么歌` / `这什么歌` | 不带歌名直接问：回复「正在接的是哪首」+「上一句接了什么」。`@机器人 什么歌` 同样可用 |
| `/歌词开关 on\|off` | 按群开关歌词接龙；不带参数时显示当前状态。需要 `LYRIC_RELAY_PER_GROUP_SWITCH=true`，仅群聊可用，群主/管理员或超级用户可操作 |

补充说明：

- `/歌词` 也接受「歌名 + 片段」的写法，例如 `/歌词 晴天 从前从前有个人爱你很久`：先按歌名找歌，再定位片段。
- 命令只回答「是什么歌」，不输出整首歌词。
- 「唱个 X」会跳过歌词文件开头的元信息行（`作词 : …`、`合声：…`、`歌名 - 歌手 (English)`、`纯音乐，请欣赏`），从真正的第一句歌词开始。
- 群里直接发歌词是默认触发方式；`@机器人` 发歌词也会响应，但明显像提问/搭话的消息不会被接。
- `/` 开头的命令不参与自动接龙。
- 含图片等非文本内容的消息会被忽略；`@`、回复和 QQ 表情段会被剥掉后再判定。
- 群功能未开启时（总开关关闭，或开了按群开关但该群被关闭），`/什么歌` 会提示先让群管开启。

## 工作原理

```text
群消息（纯文本）
   │
   ▼
① 版式闸门（本地，0 网络）
   长度 / 分行 / 押韵 / 口语词 → 明显不像歌词就丢弃
   │
   ▼
② 曲库定位（命中即止）
   连续接窗口内 → 只在当前这首歌里找
   本地歌词行索引 → 0 网络精确命中
   按内容搜歌（lrclib / 网易云）→ 逐行比对确认
   │
   ▼
③ 接下一句（默认只发歌词，不带歌名）
   记录冷却与接龙状态 → 支持连续对唱、防刷屏
```

版式闸门只在本地跑：先看这段话长得像不像歌词（长度、分行、押韵、口语词），明显不像就直接丢弃，既不联网也不调模型。曲库定位是链路里唯一可能联网的环节：先查本地歌词行索引（之前接过这首歌就零网络），再按内容向 lrclib / 网易云公开接口搜索，并把候选歌词逐行比对，只有真的找到这一句才采信；网易云按内容搜到的结果还会用同名多版本做一致性校验。默认情况下**不调用任何模型**，判定完全依赖本地规则 + 曲库证据；只有显式打开 `LYRIC_RELAY_USE_LLM` 后，模型才会在版式分极低时兜底，而且模型给的歌名仍要回曲库验证。定位到某首歌的某一行之后，只把下一行发出去，同时记录冷却与接龙状态，用来支持连续对唱、避免刷屏。

## 隐私与安全

- **默认不调用任何 AI**：`LYRIC_RELAY_USE_LLM=false`（默认值）时，整个链路没有任何模型请求，判定在本地完成。
- **不发消息给第三方**：插件只回复触发它的那条群消息，不向其他会话主动推送消息。
- **联网范围有限**：只在识别歌词时请求 lrclib.net 和网易云音乐的公开接口；发送的内容是歌词片段或歌名关键词，不包含 QQ 号、群号、昵称等身份信息。
- **LLM 是可选项**：打开后，只在本地版式分极低且曲库没有证据时，把一条截断后的消息文本（最长约 120 字）发给你配置的模型接口；Key 只从 `.env`（`LYRIC_RELAY_LLM_API_KEY` 或通用 `LLM_API_KEY`）读取，代码里没有任何硬编码密钥。
- **本地数据**：插件数据目录下会保存 `library.json`（按需学习的歌词索引）和 `groups.json`（按群开关状态），不保存聊天记录原文。

## 常见问题

### 会不会接出歌里根本没有的句子？

不会。只有从曲库定位到「这首歌里确实有这一行」时才会接，定位失败就静默不接，不会凭空生成歌词。想确认它到底认没认出来，可以用 `/什么歌` 手动查；也可以看日志里 `[lyric_relay]` 开头的那行命中记录。

### 为什么同一句被反复接 / 一直回同一句？

同一条「歌 + 行」在冷却期内不会重复接（`LYRIC_RELAY_COOLDOWN`，默认 45 秒），只挡同一首歌，换歌和连续对唱不受影响。窗口内把机器人**刚接的那句**原样复读，会被当作接着对唱而继续往下接；把机器人接过的**上一句**再发一遍才算刷屏。如果觉得太粘人，可以调大冷却、关掉自动回复，或者先调小接龙窗口观察。

### 群里发了歌词但没反应？

按顺序排查：① `LYRIC_RELAY_ENABLED` 是否为 `true`；② 如果打开了按群开关，该群是否已开启（`/歌词开关` 查看）；③ 消息是不是纯文本、是否以 `/` 开头（命令不参与接龙）；④ 版式闸门可能把它判成「不像歌词」（过短、过长、偏口语）；⑤ 曲库里可能没有这首歌。先用 `/什么歌 <片段>` 手动验证，再结合日志判断是没匹配上还是被闸门拦掉了。

### 需要 API Key 吗？需要配模型吗？

不需要。默认 `LYRIC_RELAY_USE_LLM=false`，纯本地规则 + 曲库证据，开箱即用、不花钱。确实想用模型兜底时，把 `LYRIC_RELAY_USE_LLM` 设为 `true`，再配 `LYRIC_RELAY_LLM_API_KEY`（或通用的 `LLM_API_KEY`）和模型名即可；模型只在版式分极低时才会被调用。

### 能换曲库源吗？

目前内置两个来源：lrclib 和网易云公开接口。可以用 `LYRIC_RELAY_SOURCE` 调整顺序、用 `LYRIC_RELAY_LRCLIB_BASE` 换 lrclib 镜像、用 `LYRIC_RELAY_NETEASE_FALLBACK` 关掉网易云兜底。除此之外没有接入其他音乐平台的实现，曲库为空或接口不可用时会表现为「接不上」。

### 会不会把正常聊天当成歌词？

插件为此做了几道保护：版式闸门（长度、分行、押韵、口语词）、最短字数门槛（默认 6 个有效字）、曲库逐行证据、以及防止「只对上一部分就算命中」的保守复核；连续接窗口内也只接版式明显像歌词的句子。但它是启发式规则，不是 100% 准确，仍然可能偶尔漏接或误接，整体策略是「宁可漏接，不要接错」。介意的话可以先开 `LYRIC_RELAY_AUTO_REPLY=false` 观察，或调高 `LYRIC_RELAY_MIN_SCORE`、用按群开关只在个别群启用。

### 想知道正在接的是哪首歌？

直接发 `什么歌`（或 `@机器人 什么歌`、`@机器人 这是什么歌`），机器人会回歌名 + 上一句接的内容，方便对上。带内容问 `XXX是什么歌` 则按内容查歌。

### 「唱个 X」为什么不从我指定的那句开始？

点歌是从这首歌的**第一句歌词**起头，跳过作词/作曲/合声这类元信息行。想从中间某句接，直接发那句歌词即可。

### 支持私聊吗？支持其他适配器吗？

目前只支持群聊，只适配 OneBot v11（`nonebot-adapter-onebot`）。私聊消息不会触发接龙，也不会响应这些命令。

## 开发与测试

```bash
git clone https://github.com/EricScottLin/nonebot-plugin-lyric-relay.git
cd nonebot-plugin-lyric-relay
pip install -e .
python -m unittest discover -s tests
```

测试共 74 个，全部离线：不联网、不依赖 NoneBot 运行时，用 `FakeLibrary` 和 `FakeJudge` 注入假曲库与假模型，覆盖文本归一化、版式闸门、押韵、匹配与阈值、接龙引擎（连续接窗口、冷却、防刷屏）、引用消息处理和模型输出解析。押韵判断优先用 `pypinyin`（插件依赖里已包含），没装时退回内置常用字韵母表；再装 `opencc-python-reimplemented` 可以做更精确的繁简转换（可缺省）。没装 opencc 时那条繁简用例会自动跳过，其余照常跑。

## 致谢

感谢 NoneBot2 与 OneBot v11 提供的基础设施，感谢 lrclib.net 和网易云音乐提供可用的公开歌词与搜索接口，感谢 pypinyin、opencc-python-reimplemented 等开源项目，也感谢所有反馈误接、漏接案例的使用者。

## License

[MIT](LICENSE) © 2026 EricScottLin

## 免责声明

- 歌词的著作权归原词曲作者及权利人所有。插件只做「匹配」与「展示下一句」，不提供整首歌词下载，也不对外传播或分发歌词内容；本地索引仅为匹配而缓存歌词行。
- 曲库歌词来自 lrclib.net 与网易云音乐的公开接口，这些服务的可用性、准确性与内容合规性由其运营方负责。
- 插件按「宁可漏接，不要接错」设计，但基于启发式规则，仍可能出现漏接或误接，请按需调整阈值或关闭自动接龙。
- 使用本插件产生的任何后果由使用者自行承担。
