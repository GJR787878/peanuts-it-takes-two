# 中文化（Chinese UI）

Peanuts Native 的界面文案几乎全部硬编码在 Java 里，而且大量句子是用 `+` 拼接的（`"3" + " games" + " left"`），
所以不能用系统 `strings.xml` 本地化，也不能只靠词表逐词替换。这里的做法是**运行时整句查表**：

1. `android/app/src/main/assets/zh.tsv` — 英文 → 中文 对照表（当前 **719** 条），一条一行、制表符分隔。
2. `scripts/gen_zh.py` — 由 `zh.tsv` 生成 `android/app/src/main/java/dev/peanuts/ui/Zh.java`
   （纯静态 `HashMap`，无需 `Context`；查不到就原样返回英文，不会出现空白）。
3. `Zh.t(String)` 挂在四个文本入口上：`PUi.text` / `PUi.button` / `Ui.text` / `Ui.button`，
   另有 202 处 `setText/setTitle/setMessage/setHint/Toast.makeText` 字面量已包成 `Zh.t("…")`。
4. `patches/zh.patch` — 以上所有改动的完整 patch，`git apply patches/zh.patch` 即用。

## 覆盖范围

| 区域 | 状态 |
| --- | --- |
| 设置首页（十个分区卡片：标题 + 副标题 + 分区名 + 分组名） | 已覆盖 |
| 首次设置向导（欢迎/文件访问/密钥/固件/游戏文件夹/完成，含按钮与提示） | 已覆盖 |
| 设置行标题（Console / Graphics / App / Developer 各页内的行） | 部分 |
| 游戏库、游戏页面、构建页、游戏内菜单、进阶页 | 待覆盖（约 5,900 条字面量，需逐句改写，不能靠词表） |

## 为什么剩下的不能靠词表

英文句子在代码里由片段拼成，例如 `1 game` + ` waits.`，词表只能替换整段字符串；
所以剩余页面需要**改写拼接片段为中文可拼接的片段**（或整句重排），属于代码级改动，按页面分批推进。

## 已知边界

- 运行时拼接的句子若未逐句改写，仍是英文。
- 未收录的句子显示英文原文；把那一行补进 `zh.tsv`、重跑 `scripts/gen_zh.py` 即可，无需改代码。

## 固件卡住的修复（同一提交）

`SetupPage` 在 `LibrarySettings.firmwareState()` 处于 `Reading…/Copying…` 时只画一张卡片 + 黄色进度条 + 稍后按钮，
一旦读取线程异常退出（native 导入器缺失或 `UnsatisfiedLinkError`），状态会永远停在 "Reading the firmware…"，
界面上就表现为「加不上固件、没有按钮、没有报错」。现在：

- `LibrarySettings.extractFonts` 用 `try/catch (Throwable)` 包住导入器调用，失败时把状态改成
  `Firmware not added: <原因>`，不再假死；
- 该卡片上多了一个「Choose another file / 重新选择文件」按钮（`LibrarySettings.clearFirmwareState`），
  可清掉卡住的状态重新选固件。
