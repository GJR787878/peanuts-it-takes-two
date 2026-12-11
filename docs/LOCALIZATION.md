# 汉化（Chinese UI）

界面里的英文文本是**硬编码在 Java 里**的（`strings.xml` 只有 17 条），所以不能靠加
`values-zh/`。这里用一层运行时查表：

- `patches/zh.patch`：给 peanuts-native 打的补丁
  - 新增 `dev/peanuts/ui/Zh.java`：一张 `English → 中文` 的静态表，查不到就原样返回
  - `PUi.text()` / `PUi.button()` / `Ui.text()` / `Ui.button()` 四个文字入口各加一行 `s = Zh.t(s)`
  - 直接 `setText/setTitle/setMessage/setHint/Toast.makeText` 的字面量调用点（72 个文件、202 处）包一层 `Zh.t(...)`
- `patches/zh.tsv`：465 条对照表，**改这里就能改文案**，然后用 `scripts/gen_zh.py` 重新生成 `Zh.java`

## 用法

```bash
cd <peanuts check out>
git apply <this repo>/patches/zh.patch        # 或 checkout 后手动合
python3 <this repo>/scripts/gen_zh.py .       # 只有改了 zh.tsv 才需要
./gradlew apk -PnxGames=010092A0172E4000 -PnxPackStage=<stage>
```

## 覆盖范围与限制

- 覆盖：按钮、页标题、卡片正文、对话框标题/正文、Toast、开关说明等所有走上面入口或字面量 setter 的文本
- 不覆盖：运行时拼接出来的句子（`"Build " + name`）、纯日志、以及通过变量传入的文本——它们保持英文，不会报错
- 未翻译项会在界面上显示英文原文（`Zh.t` 的兜底行为），所以可以渐进式补 `zh.tsv`
- 文本宽度按英文设计，个别按钮中文变短/变长会略紧，属正常现象
