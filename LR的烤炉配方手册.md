# 🍪 LR 的烤炉配方手册 · ThemiiKit 扩建 & AI 接管指南

> 嘀——欢迎进入 **ThemiiKit · 银河烤制站** 的后厨操作间！我是值班烤制机器人 **LR** `(*^▽^*)`
>
> 这本手册同时写给两位读者：
> - **如果你是自己写好主题、想塞进脚本里的小伙伴**：看 **第 1 ~ 4 节**，不用改一行脚本代码就能上新！
> - **如果你要把整个文件夹交给其他 AI 模型接管继续开发**：直接让模型读完本手册（尤其是 **第 3、5、6 节**）以及 `.agents/skills/clash-theme-authoring/SKILL.md`，就能无缝按同一套规范开工！

---

## 一、自己写好主题，怎么添加到脚本里？

好消息：**完全不需要修改 `安装主题.bat` 或任何 `.ps1` 脚本！**  
`tools\build.ps1` 每次启动时都会自动扫描 `themes\` 目录下的所有主题文件夹，按 `order` 排序并展示在交互菜单里。

### 方式 A：你已经写好一份 CSS（手动 3 步接入）

#### 第 1 步：新建主题文件夹
在 `themes\` 下新建一个文件夹，文件夹名就是主题 ID：
- 规则：**只能用小写英文字母、数字、连字符 `-`**，长度 2~48 位（不能有中文或空格）。
- 例如：`themes\strawberry-cake\`

#### 第 2 步：放入 `theme.css`
把你的样式文件命名为 `theme.css` 放进去：`themes\strawberry-cake\theme.css`。

放入前请确认这 4 件小事：
1. **不要写 `@font-face`**（如果用到字体包里的字体，脚本会在生成时自动拼接）。
2. **不要写本机绝对路径**（比如 `<盘符>:\Users\<用户名>\...`）或 `http://asset.localhost/...`（避免隐私泄漏，也避免发给朋友后失效）。
3. **不要依赖外网字体/外网图片 URL**（保证完全离线可用）。
4. 如果你的主题**只用系统字体**（`fonts: []`），请在 `theme.css` 顶部加上一行顶层 `@keyframes`（详见第 3 节「避坑指南」），否则 Clash Verge Rev 会把它包进 `@scope` 导致弹窗透明！

#### 第 3 步：新建 `theme.json` 清单
在同一目录下新建 `themes\strawberry-cake\theme.json`（UTF-8 编码），把下面模板改一改填进去（**`order` 可以完全不写**，不写就会自动补位排在菜单最后一位！）：

```json
{
  "id": "strawberry-cake",
  "name": "草莓奶油蛋糕",
  "badge": "No.11 · 15G",
  "version": "1.0.0",
  "description": "刚从冷柜拿出来的草莓千层，奶油还带着微凉香气。",
  "tags": "★ 甜品系 · 草莓奶油 · 免装字体 ★",
  "menuColor": "Magenta",
  "badgeColor": "Red",
  "accentColor": "#e05a7a",
  "test": false,
  "fonts": []
}
```

**`theme.json` 字段说明：**

| 字段 | 必填 | 说明 |
| --- | :---: | --- |
| `id` | ✔ | 必须与文件夹名完全一致（`^[a-z0-9][a-z0-9-]{1,47}$`） |
| `name` | ✔ | 菜单中显示的主题名 |
| `version` | ✔ | 版本号（如 `1.0.0`，仅用于维护记录，不会暴露在用户菜单里） |
| `fonts` | ✔ | 用到的字体数组；只用系统字体填 `[]`，用字体池字体见第二节 |
| `badge` | | 名称旁的小点缀（价格、编号、时间、英文等，如 `[85% · 12G]`、`☆ 23:59`） |
| `description` | | 菜单第二行的一句话介绍（推荐游戏道具描述口吻） |
| `tags` | | 菜单第三行带风格花边的简介条 |
| `menuColor` | | 菜单里主题名的颜色（PowerShell 合法颜色名，默认 `Cyan`） |
| `badgeColor` | | 菜单里 `badge` 和 `tags` 的颜色（默认跟随 `menuColor`） |
| `accentColor` | | `#RRGGBB`，提示用户在 Clash Verge「设置 → 主题设置」中配合修改（用于 Canvas 流量折线图） |
| `order` | | 可选，菜单排序（数字越小越靠前）。**完全可以不填**，不填时会自动补位排在最后一位；用 `new-theme.ps1` 新建时也会自动顺延为 `最大序号 + 10` |
| `test` | | `true` 表示试吃/测试主题：默认不出现在菜单里，也不会被 `pack.ps1` 打包出去 |

> 合法的 `menuColor` / `badgeColor` 取值（Windows 控制台标准色）：  
> `White`、`Gray`、`DarkGray`、`Cyan`、`DarkCyan`、`Blue`、`DarkBlue`、`Green`、`DarkGreen`、`Yellow`、`DarkYellow`、`Red`、`DarkRed`、`Magenta`、`DarkMagenta`

#### 第 4 步：校验并试吃！
在工作区根目录打开 PowerShell 运行校验：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools\validate.ps1 -IncludeTest
```

看到 `校验通过：0 个问题` 后，直接双击根目录的 **`安装主题.bat`**，你的新口味就会自动出现在橱窗菜单里，选中即可一键复制 CSS 去 Clash Verge Rev 里粘贴预览！  
（如果希望朋友在说明文档里也能看到它，顺手把简介补进根目录的 `使用说明.txt` 即可。）

---

### 方式 B：用脚本脚手架新建主题（从零或仿制已有主题）

在工作区根目录运行 PowerShell：

- **基于已有主题复制改色 / 改样式（推荐，直接继承完整组件适配）**：
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\new-theme.ps1 `
    -Id strawberry-cake -Name "草莓奶油蛋糕" -From peach-milk-flat -Accent "#e05a7a"
  ```
- **从精简模板起步（免装系统字体，自动补位到最后一位）**：
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\new-theme.ps1 `
    -Id strawberry-cake -Name "草莓奶油蛋糕" -SystemFont -Accent "#e05a7a"
  ```
- **从精简模板起步（指定字体池里的字体）**：
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File tools\new-theme.ps1 `
    -Id strawberry-cake -Name "草莓奶油蛋糕" `
    -BodyFont lxgw-wenkai-lite -TitleFont lxgw-wenkai-lite -Accent "#e05a7a"
  ```
- 脚手架会自动把 `order` 顺延到最后一个（如 `110`、`120`...），无需手算；也可附加 `-Badge`、`-Description`、`-Tags`、`-MenuColor`、`-BadgeColor`、`-Order`。开发半成品阶段加 `-Test` 即可先隐藏。

---

## 二、怎么给主题添加自定义字体？

所有字体统一放在共享字体池 `fonts\<font-id>\` 中，**多个主题可以复用同一套字体，不会重复占体积**。

### 当前已内置的可复用字体池

| `font-id` | 字体名 | 风格 | 授权 |
| --- | --- | --- | --- |
| `zlabs-pixel-12px` | Z+工坊像素黑体 12px | 复古像素正文 | OFL-1.1 |
| `poxiao-pixel` | 破晓像素（5万+字形） | 像素标题 / 补缺字 | OFL-1.1 |
| `lxgw-wenkai-lite` | 霞鹜文楷轻便版 | 温润手写手账体 | OFL-1.1 |
| `lxgw-marker-gothic` | 霞鹜漫黑 | 圆润软萌漫画黑体 | OFL-1.1 |
| `huiwen-mincho` | 汇文明朝体 | 复古铅印宋体/明朝 | 公版类自由商用 |
| `zhimang-xing` | 钟齐志莽行书 | 洒脱国风行草大标题 | OFL-1.1 |

### 导入一套全新字体
> **授权红线**：仅导入**允许免费商用且允许随包再分发**的字体（如 SIL OFL-1.1、Apache-2.0、公版等），并务必附带对应的 `LICENSE` / `OFL.txt` 文件。禁止放入协议限制再分发的字体（如阿里妈妈刀隶体等）。

1. 运行自动导入脚本（支持 `.ttf` / `.otf` / `.woff` / `.woff2`）：
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File tools\add-font.ps1 `
     -Path "D:\字体\MyFont.ttf" `
     -License "D:\字体\OFL.txt" `
     -Id my-cool-font `
     -Source "https://字体官网地址"
   ```
   脚本会自动把字体和授权复制到 `fonts\my-cool-font\`，并从字体 `name` 表自动读取完整名、PostScript 名、家族名写入 `font.json` 的 `localNames`。
2. 在主题的 `theme.json` 的 `fonts` 里绑定一个专属别名（建议带主题前缀，避免和其他主题撞名）：
   ```json
   "fonts": [
     { "family": "StrawberryBody", "font": "my-cool-font" }
   ]
   ```
3. 在 `theme.css` 里直接使用这个别名，并保留 `twemoji mozilla`：
   ```css
   --ui-font: "StrawberryBody", "Microsoft YaHei UI", "twemoji mozilla", "Apple Color Emoji", "Segoe UI Emoji", sans-serif;
   ```
4. `build.ps1` 构建时会自动根据用户选择的模式生成 `@font-face`：
   - **免装字体模式 (`asset`)**：若 `font.json` 配置了 `subsets`（WOFF2 按需分片），自动生成 `unicode-range` 分片按需加载规则（首屏仅加载几百 KB 核心片，内存降低约 90%）；未分片字体则直接引用原文件
   - **装进系统模式 (`local`)**：纯 `local(...)`

---

## 三、Clash Verge Rev 写主题必避的 7 个大坑

无论是自己手写 CSS，还是让 AI 模型帮你写新主题，这 7 条都是实测踩出来的核心经验：

1. **避免 `@scope` 陷阱（极其关键！）**  
   Clash Verge Rev（`use-custom-theme.ts`）如果发现注入的 CSS 里没有任何顶层 `@` 规则（如 `@font-face` / `@keyframes`），就会把整段 CSS 包进 `@scope ([data-css-injection-root])`，导致 `:root` 变量在弹窗、下拉菜单、开关上全面失效变成透明重影！
   - **解法**：所有 `"fonts": []` 的主题必须在 `theme.css` 顶部写一个顶层 `@keyframes`（例如 `@keyframes themiikit-ready { from { opacity: 1; } to { opacity: 1; } }`），并把变量声明在 `:root, [data-css-injection-root]` 上（`common.ps1` 也会兜底自动补一条）。
2. **压过 Clash Verge 末尾追加的全局样式**  
   Clash Verge 会在用户 CSS 之后追加 `.MuiPaper-root { border-color: ... !important }`、`.MuiDialog-paper { background-color: ... !important }` 和 `* { outline: none !important; box-shadow: none !important }`：
   - 卡片边框请用 `body .MuiPaper-root`（权重 `0,1,1`，高于末尾的 `0,1,0`）+ `!important`；注意通知条 `.MuiAlert-root` / `.MuiSnackbarContent-root` 自身也带 `.MuiPaper-root`，因此也需加 `body ` 前缀以免被卡片背景覆盖；
   - 弹窗背景请用 `.MuiDialog-root .MuiDialog-paper.MuiPaper-root` 并指定 **100% 不透明纯色背景**；
   - 所有自定义 `box-shadow` 都必须带 `!important` 且选择器权重不低于类选择器（`0,1,0`）。
3. **跨深浅模式防串色（浅色软件用暗色主题 / 深色软件用浅色主题）**  
   务必显式设置：
   - Clash 猫图标与文字 Logo：`.layout-content__left .the-logo > div svg` 和 `svg path`（否则暗色主题在浅色模式下黑猫会消失）；
   - 文字与辅助图标：`.MuiTypography-root`、`.MuiListItemText-primary`、`.MuiFormControlLabel-label`、`.MuiFormLabel-root`、`.MuiDialogContentText-root`、`.MuiInputAdornment-root`、`.MuiSvgIcon-colorAction`、`.MuiSvgIcon-colorDisabled`；
   - **日志 / 连接 / 打开的卡片（极易出现暗底黑字！）**：
     - 日志行 `LogItem` 的 `.data`、`.time`、`.type[data-type]`、`.highlight` 直接由 Emotion 写入 `palette.text.primary/secondary`，必须显式覆盖（只改 `[data-index] > div` 无法穿透子 `<span>`）；
     - 连接页列表需同时兼容 v2.4 `<li>` 与 v2.5+ `<div>`（用 `[data-index] > :is(div, li)`），表格视图需同时覆盖 v2.5+ 自定义虚拟表（`div:has(+ div > div > [data-connection-field])` 表头与 `[data-connection-field]` 单元格）及 v2.4 `.MuiDataGrid-root`/`.MuiDataGrid-cell`/`.MuiDataGrid-columnHeader`；
     - 点击连接弹出的详情卡片（`ConnectionDetail` 的 `.MuiSnackbarContent-root`）在键值 `<span>` 上写了内联 `style="color: palette.text.primary"`，务必用 `body .MuiSnackbarContent-root .MuiSnackbarContent-message div > span:not([class*="Mui"])` 与 `b` 强制覆盖；
     - 规则/代理提供者弹窗的 `.MuiDialogContent-root .MuiList-root .MuiListItem-root` 在浅色模式下硬编码 `#ffffff` 白底，更新日志弹窗 Markdown、系统代理 `BaseFieldset` 的 `<legend>`、快捷键 `.list .item`、单列代理节点名 `.MuiListItemText-secondary > .MuiBox-root`、代理分组副标题 `.MuiListItemText-secondary span`、首页网络测试 `TestBox` 与搜索框 `svg[aria-label] path` 均需显式适配；
   - 禁用输入框：`.MuiInputBase-input.Mui-disabled { -webkit-text-fill-color: ... !important; }`；
   - 亮色/反色主按钮与选中菜单项：如果 `.MuiTypography-root` 被全局改色，务必同时覆盖 `.MuiButton-contained .MuiTypography-root`、`.MuiMenuItem-root.Mui-selected .MuiTypography-root` 等嵌套文字色；
   - 代理节点协议小标签：`.base-container.no-padding :is(.MuiBox-root, .MuiListItem-root) > .MuiListItemButton-root span`（不要加 `!important`，保留延迟数字原本的绿/黄/红着色）。
4. **不要动 `.monaco-editor`，也不要用全 DOM `*` 覆盖字体**  
   利用 `html, body, #root` 继承 + 显式 MUI 组件类与 `button, select, input:not(.inputarea)` 设置字体，既天然避开 `.monaco-editor` 光标错位，又避免全 DOM `*` 的祖先回溯开销。
5. **保留 `twemoji mozilla` 彩色国旗**  
   字体栈末尾务必带上 `"twemoji mozilla", "Apple Color Emoji", "Segoe UI Emoji"`，节点国旗才会彩色显示。
6. **控制台输出字符必须 GBK（CP936）安全**  
   `theme.json` 中的 `name`、`badge`、`description`、`tags` 会在 Windows 终端打印，禁止使用 GBK 不收录的生僻符号（如 `♪`、`▒`、`░`、`･`），请用 `★`、`☆`、`◆`、`■`、`▓`、`·`、`※` 等 GBK 安全符号。
7. **保持轻量低耗能（防止 GPU 不休眠与滚动掉帧）**  
   - **底纹放根容器**：把平铺/渐变底纹画在静止的 `body .layout.MuiPaper-root` 上，内层 `.layout-content__right` / `.base-container` / `.base-container > section` 设为 `transparent`，**禁用 `background-attachment: fixed`**；
   - **禁用 `infinite` 动效**：顶层 `@keyframes` 可留作绕过 `@scope`，但不要挂无限循环动画，改有限次入场或悬停触发，并补 `@media (prefers-reduced-motion: reduce)`；
   - **克制毛玻璃与阴影过渡**：滚动列表项、≥ 90% 不透明弹层/Tooltip、全屏遮罩不加 `backdrop-filter`；`transition` 中不放 `box-shadow`；虚拟列表行 `[data-index]` 不加 `transition` 且避免嵌套 `:has()`；
   - **大字体做按需分片**：新增 > 2 MB 中文字体时配置 `subsets/*.woff2` 与不含 Emoji 的 `fallbackUnicodeRange`。

---

## 四、打包发给朋友：怎么打？哪些不需要打包？

### 场景 1：发给普通朋友直接用（成品分享包 · 最推荐！）

**千万不要手动右键压缩整个文件夹！** 直接在根目录运行内置的打包脚本：

```powershell
# 打包全部正式主题 → dist\ThemiiKit-银河烤制站-<今天日期>.zip
powershell -NoProfile -ExecutionPolicy Bypass -File tools\pack.ps1

# 或者只挑几款发给朋友
powershell -NoProfile -ExecutionPolicy Bypass -File tools\pack.ps1 -Themes choco-toffee-pixel,cinnabar-ink-tea,taro-galaxy-dark
```

`tools\pack.ps1` 采用**严格白名单打包**，并且会自动先跑全量校验、再用 `/` 统一路径分隔符（兼容 macOS 解压）、最后做一遍**隐私信息扫描**（防止误带本机路径）。直接把 `dist\` 里最新日期的那个 `.zip` 发给朋友即可！

### 场景 2：发给想自己改主题的朋友 / 交给其他 AI 接管（开发共创包，一键 `-Dev`！）

如果朋友**既想双击直接安装使用，又想自己写主题 / 导入字体 / 交给 AI 接管开发**，直接加上 `-Dev` 开关一键打包：

```powershell
# 生成开发共创包 → dist\ThemiiKit-银河烤制站-开发版-<今天日期>.zip
powershell -NoProfile -ExecutionPolicy Bypass -File tools\pack.ps1 -Dev
```

它同样会跑完**全量校验 + 隐私扫描**，自动带上安装入口、全部开发工具、AI Skills、配方手册、`.gitignore` 和完整字体池，同时**严格剔除 `.git\`、`output\`、`dist\` 与测试主题**（如需连测试主题也带上再加 `-IncludeTest`）。

两种打包模式明细对照：

| 文件 / 目录 | 作用说明 | 标准分享包 (`pack.ps1`) | 开发共创包 (`pack.ps1 -Dev`) | 备注 |
| --- | --- | :---: | :---: | --- |
| `安装主题.bat` | 朋友双击的唯一入口 | ✔ 自动打包 | ✔ 自动打包 | 两种包都能直接双击换装 |
| `使用说明.txt` | 给朋友看的图文说明 | ✔ 自动打包 | ✔ 自动打包 | |
| `tools\build.ps1` | 交互菜单与 CSS 生成器 | ✔ 自动打包 | ✔ 自动打包 | |
| `tools\lib\common.ps1` | 公共工具库 | ✔ 自动打包 | ✔ 自动打包 | |
| `themes\<正式主题>\` | 正式主题源文件（`test: false`） | ✔ 自动打包 | ✔ 自动打包 | |
| `fonts\<字体池>\` | 字体文件与授权文件 | ✔ 仅打包被引用的 | ✔ 全部字体池 | 开发版全带，方便新主题复用 |
| `.agents\`（含 Skills） | 给 AI 编程助手的技能规范 | ✘ **不打包** | ✔ 自动打包 | 朋友把文件夹丢给 AI 立刻认得规范 |
| `LR的烤炉配方手册.md` | 本说明书（扩建 & AI 接管） | ✘ **不打包** | ✔ 自动打包 | |
| `tools\new-theme.ps1` / `add-font.ps1` / `validate.ps1` / `pack.ps1` / `templates\` | 建主题、导字体、校验、再打包工具 | ✘ **不打包** | ✔ 自动打包 | 朋友改完还能自己跑 `pack.ps1` 再分享 |
| `.gitignore` | Git 忽略规则 | ✘ **不打包** | ✔ 自动打包 | 朋友自行 `git init` 开箱即用 |
| `themes\framework-test\` | 框架测试用隐藏主题（`test: true`） | ✘ **不打包** | ✘ 默认不打包 | 仅在加 `-IncludeTest` 时带上 |
| `output\` | **本地生成的成品 CSS（含本机绝对路径！）** | ✘ **严禁打包** | ✘ **严禁打包** | 包含 `<盘符>:\Users\<用户名>\...` 隐私路径，随时可删 |
| `dist\` | 历史打包好的 `.zip` 成品 | ✘ **严禁打包** | ✘ **严禁打包** | 避免压缩包套娃翻倍 |
| `.git\` | Git 版本仓库目录 | ✘ **严禁打包** | ✘ **严禁打包** | 含提交者姓名/邮箱及个人提交历史 |

---

## 五、AI 模型接管说明书（Agent Handoff Spec）

> **致接管本工作区的 AI 模型**：请严格遵守以下工程约束，在修改任何文件前建议先读 `.agents/skills/clash-theme-authoring/SKILL.md` 及同目录 `references/manifest-schema.md`、`references/selectors.md`。

### 1. 工作区结构总览
```text
Clash theme/
├─ 安装主题.bat                  # Windows 入口（UTF-8 无 BOM + CRLF），透传参数给 tools\build.ps1
├─ 使用说明.txt                  # 用户说明（UTF-8 无 BOM + CRLF），与现有主题列表保持同步
├─ LR的烤炉配方手册.md           # 本文档（扩建指南 + AI 接管规范）
├─ .gitignore                    # 忽略 output/、dist/、*.asset.css、*.local.css 等
├─ .agents/skills/clash-theme-authoring/
│   ├─ SKILL.md                  # 工作区专属 Skill
│   └─ references/               # manifest-schema.md & selectors.md
├─ themes/<theme-id>/            # 每个主题独立目录：theme.json + theme.css（零本机路径、零 @font-face）
├─ fonts/<font-id>/              # 共享字体池：font.json + 字体文件 + LICENSE*.txt
├─ tools/
│   ├─ lib/common.ps1            # 唯一公共函数库（校验/读取/拼接/隐私扫描）
│   ├─ build.ps1                 # 交互菜单 & CLI 生成器（ThemiiKit · 银河烤制站 / 机器人 LR）
│   ├─ validate.ps1              # 全量合法性 & 隐私校验
│   ├─ new-theme.ps1             # 脚手架新建主题
│   ├─ add-font.ps1              # 导入字体并解析 SFNT name 表生成 localNames
│   ├─ pack.ps1                  # 白名单打包分享 zip → dist/
│   └─ templates/theme.css       # 新主题模板
├─ output/                       # [gitignored] 本地生成物（含本机路径，永不分发）
└─ dist/                         # [gitignored] 打包产物 zip
```

### 2. 硬性工程规范
- **运行环境兼容**：所有脚本必须兼容 **Windows PowerShell 5.1**（注意：不可假设 PowerShell 7 语法；命令行拼接用 `;` 而非 `&&`）。
- **文件编码红线**：
  - 所有 `.ps1` 文件：**UTF-8 with BOM + CRLF**（PowerShell 5.1 无 BOM 会中文乱码）。
  - `安装主题.bat` 与 `使用说明.txt`：**UTF-8 without BOM + CRLF**；`.bat` 中不要在 `if (...)` 块内直接放未转义右括号 `)`（如颜文字）。
  - `.json` / `.css` / `.md`：**UTF-8 without BOM**。
- **GBK 终端兼容**：`build.ps1`、`安装主题.bat` 和全部 `themes\*\theme.json` 的展示文本必须 **100% 可被 CP936 (GBK) 编码**，不使用原始 ANSI 转义序列。
- **品牌人设与菜单规范**：应用名为 **ThemiiKit · 银河烤制站**，值班机器人自称 **LR**；用户交互菜单**不显示 `v1.0.0` 版本号后缀**，保留颜文字、风格化花边、每主题专属配色与「烤完继续挑别的」循环交互。
- **组件深度定制参考**：写高风格化主题时，请参考以下几个标杆实现（各自风格独立，但每个 UI 组件都做了精细定制）：
  - 像素机械风：`themes/choco-toffee-pixel/theme.css`
  - 宋瓷朱砂国风：`themes/cinnabar-ink-tea/theme.css`
  - 深空星轨暗色：`themes/taro-galaxy-dark/theme.css`
  - 太空站 CRT 终端：`themes/mint-choc-crt/theme.css`

### 3. 标准交付验收流水线（每次修改后必跑）
1. **校验**：`powershell -NoProfile -ExecutionPolicy Bypass -File tools\validate.ps1 -IncludeTest` → 必须退出码 `0`（0 ERROR / 0 WARN）。
2. **GBK 检查**：确认 `build.ps1`、`安装主题.bat` 与改动过的 `theme.json` 全部字符可通过 `[System.Text.Encoding]::GetEncoding(936)` 严格编码。
3. **打包**：`powershell -NoProfile -ExecutionPolicy Bypass -File tools\pack.ps1` → 生成 `dist\ThemiiKit-银河烤制站-<日期>.zip`。
4. **端到端实测**：把新生成的 zip 解压到临时目录，运行 `安装主题.bat -Theme all -NoClipboard -NoPause`，检查：
   - 所有正式主题均正常输出到 `output\`；
   - 每份生成的 `.css` 大括号 `{` / `}` 数量严格相等；
   - 每份 `.css` 均包含顶层 `@font-face` 或 `@keyframes`；
   - 所有 `http://asset.localhost/...` 解码后的字体路径真实存在；
   - 压缩包内无 `.git`、`.gitignore`、`.agents`、`framework-test` 或用户名隐私泄漏；
   - 测完清理临时解压目录。

---

## 六、一键交给 AI 接管的提示词模板

如果以后想把整个文件夹交给别的 AI 模型继续做新主题或维护脚本，直接把下面这段发给它就行：

```text
请你接管当前「Clash theme」（ThemiiKit · 银河烤制站）工作区。
在修改任何文件前，请先完整阅读根目录的 `LR的烤炉配方手册.md` 以及 `.agents/skills/clash-theme-authoring/SKILL.md`（含 `references/` 下的两份参考文档），严格遵守其中的目录结构、字体授权与复用规范、Clash Verge Rev CSS 避坑规则（@scope、权重压制、深浅模式防串色、排除 .monaco-editor、保留 twemoji）、PowerShell 5.1 编码与 GBK 安全规范。
完成我的需求后，请跑完 validate → GBK 检查 → pack → 解压端到端构建验证的完整流程再向我汇报。

本次我想让你做的是：
【在这里写你想新增的主题风格 / 修改需求】
```
