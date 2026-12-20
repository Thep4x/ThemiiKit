---
name: clash-theme-authoring
description: >-
  Use this skill when working in the "Clash theme" workspace: creating a new
  Clash Verge Rev CSS theme, editing an existing theme, adding a font, building
  the pasteable CSS, validating, or packing the shareable zip for friends.
  Covers the ThemeKit directory layout, theme.json / font.json manifests,
  CSS authoring rules for Clash Verge Rev, and the tools/*.ps1 scripts.
---

# Clash Verge Rev 主题制作（ThemiiKit · 银河烤制站）

## 目录约定

```text
Clash theme/
├─ 安装主题.bat              ← 朋友唯一要双击的入口（调用 tools/build.ps1）
├─ 使用说明.txt              ← 给朋友看的说明（随压缩包分发）
├─ LR的烤炉配方手册.md       ← 给人类扩建 & 给接管 AI 看的完整手册（不随成品 zip 分发）
├─ themes/<theme-id>/        ← 一个主题一个文件夹
│   ├─ theme.json            ← 清单：名称、版本、强调色、用到哪些字体
│   └─ theme.css             ← 纯样式，不含 @font-face、不含本机路径
├─ fonts/<font-id>/          ← 共享字体池，一个字体一个文件夹，多个主题可复用
│   ├─ font.json             ← 清单：文件名、授权、localNames、可选 subsets 按需分片
│   ├─ *.ttf / *.otf / *.woff2
│   ├─ subsets/*.woff2       ← （可选）WOFF2 unicode-range 分片，asset 模式按需加载降内存
│   └─ LICENSE*.txt          ← 必须有，否则 validate/pack 报错
├─ tools/
│   ├─ build.ps1             ← 生成 CSS（交互菜单 / 命令行）→ output/
│   ├─ validate.ps1          ← 全量校验
│   ├─ new-theme.ps1         ← 新建主题骨架（模板 或 复制已有主题）
│   ├─ add-font.ps1          ← 导入字体并自动读取 localNames
│   ├─ pack.ps1              ← 打包分享 zip → dist/
│   ├─ lib/common.ps1        ← 公共函数（所有脚本共用）
│   └─ templates/theme.css   ← 新主题模板
├─ output/                   ← 生成物（含本机路径！不分发、可随时删）
└─ dist/                     ← 打包好的 zip
```

核心原则：**源文件（themes/、fonts/）永远不含本机路径；本机路径只出现在 output/ 生成物里**。
所以任何时候打包都是干净的，pack 还会二次扫描压缩包。

## 常用流程

所有命令在工作区根目录执行，形如 `powershell -NoProfile -ExecutionPolicy Bypass -File tools\xxx.ps1 ...`。

### 新建主题
1. 基于已有主题改色/改字体（推荐，继承所有组件适配）：
   `tools\new-theme.ps1 -Id choco-dark -Name "黑巧夜间" -From choco-toffee-pixel`
2. 从精简模板起步：
   `tools\new-theme.ps1 -Id mint-pixel -Name "薄荷像素" -BodyFont zlabs-pixel-12px -TitleFont poxiao-pixel -Accent "#3fae8c"`
3. 开发中想不进菜单/压缩包，加 `-Test`（theme.json 中 `"test": true`），构建时需加 `-IncludeTest`。
4. 编辑 `themes/<id>/theme.css`；改版本号写在 theme.json 的 `version`。

### 新增字体
`tools\add-font.ps1 -Path <字体文件> -License <授权文件> [-Id my-font] [-Source <网址>]`
- 自动复制到 `fonts/<id>/`，并从 TTF/OTF 的 name 表读出完整名、PostScript 名、家族名写入 `localNames`。
- WOFF/WOFF2 读不到名称，需手填 `localNames`。
- 然后在主题 theme.json 的 `fonts` 里加 `{ "family": "别名", "font": "<id>" }`，CSS 中用 `"别名"`。

### 构建与预览
- `tools\build.ps1 -Theme <id> -NoPause`（默认 asset 模式并复制到剪贴板，粘贴进 Clash Verge「CSS 注入」预览）
- `-Mode local`：只生成 `local()`，适合已安装字体或 macOS；`-Theme all -NoClipboard` 批量生成。

### 校验与打包
1. `tools\validate.ps1 -IncludeTest` → 必须 `ERROR 0`。
2. `tools\pack.ps1`（或 `-Themes a,b` 只打部分）→ `dist/ThemiiKit-银河烤制站-<日期>.zip`。
   自动排除测试主题、未被引用的字体、output/、dist/、.agents/、.git/、.gitignore、开发手册、作者工具。
   如需打给朋友既可安装又能二次开发/AI 接管的**开发共创包**，运行 `tools\pack.ps1 -Dev` → `dist/ThemiiKit-银河烤制站-开发版-<日期>.zip`（带上 `.agents/`、配方手册、`.gitignore` 与全部 `tools/`，仍严格排除 `.git/`、`output/`、`dist/`）。
3. 验证：pack 输出 `[完成]`；需要时把 zip 解压到临时目录，运行
   `tools\build.ps1 -Theme all -NoClipboard -NoPause` 确认退出码 0。

## 清单字段
详见 [references/manifest-schema.md](references/manifest-schema.md)。要点：
- `id` 必须等于文件夹名，只能 `a-z 0-9 -`。
- 主题的 `family` 别名建议带主题前缀（如 `CocoaPixel`），避免和系统字体或其它主题重名。

## CSS 编写规则（Clash Verge Rev）
- 不写 `@font-face`、不写绝对路径、不引用网络资源（离线可用）。
- **必须包含顶层 `@keyframes`（或由 `fonts` 生成 `@font-face`）**：Clash Verge Rev 的 `use-custom-theme.ts` 会在 CSS 不含 `@font-face`/`@keyframes` 等顶层规则时把整段 CSS 包进 `@scope ([data-css-injection-root])`，导致 `:root` 变量在弹窗/开关等处全部失效！因此所有 `"fonts": []` 的主题 `theme.css` 顶部都必须写 `@keyframes themiikit-ready { from { opacity: 1; } to { opacity: 1; } }` 并将变量声明在 `:root, [data-css-injection-root]`（`common.ps1` 也会自动兜底）。
- Clash Verge 会在末尾追加 `.MuiPaper-root { border-color: var(--window-border-color) !important; }`、`.MuiDialog-paper { background-color: ... !important; }` 和 `* { outline:none!important; box-shadow:none!important }`，所以：
  - 所有描边/阴影都要 `!important`；
  - 通用卡片边框请用 `body .MuiPaper-root`（权重 `0,1,1` 压过末尾规则 `0,1,0`；同理 `.MuiAlert-root` / `.MuiSnackbarContent-root` 也需带 `body ` 前缀）；
  - 弹窗背景请用 `.MuiDialog-root .MuiDialog-paper.MuiPaper-root` 并给不透明背景色，避免透明重影。
- 开关（`base-switch.tsx`）开启/关闭轨道务必提供高辨识度对比（建议加 `::before`/`::after` 的 I/O 刻度）。
- 全局字体规则不要用全 DOM 通配符 `body *:not(.monaco-editor *)`：改用 `html, body, #root` 继承 + 显式 MUI 组件类与 `button, select, input:not(.inputarea)`（天然避开 `.monaco-editor` 光标错位且零全树祖先回溯）。
- 字体栈末尾保留 `"twemoji mozilla"` 与系统 Emoji，节点国旗才会显示彩色。
- 覆盖运行时变量 `--background-color`、`--primary-main` 等需要 `!important`（见模板 `:root`）。
- 选择器速查（布局、侧栏、首页卡片、开关、代理页、订阅页、连接/日志页）：
  [references/selectors.md](references/selectors.md)。完整实现参考 `themes/choco-toffee-pixel/theme.css`（像素）、`themes/peach-milk-flat/theme.css`（扁平）、`themes/taro-galaxy-dark/theme.css`（暗色）。

## 轻量化与性能规范（低内存 / 低能耗）

制作或修改主题时，务必遵守以下 WebView2 / Chromium 轻量约束：

1. **字体按需分片（`subsets` + `unicode-range`）**：
   - 优先使用系统字体（`fonts: []`，零额外内存）；需要自定义中文字体时优先复用字体池中已做好分片的字体。
   - 新增超过 2 MB 的 CJK 字体时，在 `fonts/<id>/subsets/` 生成 `ui.woff2`（ASCII + 标点 + 界面/代理高频字）与 `common.woff2`（其余 GB2312 一级常用字），并在 `font.json` 配置 `subsets` 与 `fallbackUnicodeRange`；保留原 `.ttf`/`.otf` 兼容「装进系统」模式。
   - **`fallbackUnicodeRange` 必须排除 Emoji 区段**（严禁覆盖 `U+2000-2FFF` 杂项符号和 `U+1F000-1FFFF` 旗帜/表情），否则代理节点国旗（🇭🇰🇯🇵等）或图标（⚡✨）会立刻触发全量原字体下载。
2. **禁止无限循环动效（零闲置耗电）**：
   - 顶层 `@keyframes` 保留用于绕过 Clash Verge 的 `@scope` 限制，但**不要在常驻元素上使用 `animation: ... infinite`**（连续动画会以 60–144Hz 持续提交合成帧，阻止屏幕 PSR 与 GPU 休眠）。
   - 需要点缀动效时改为有限次数入场播放（如 `2`–`4` 次）或 `:hover` 触发，并在主题末尾统一补全 `@media (prefers-reduced-motion: reduce)` 关闭动画与过渡。
3. **严格节制毛玻璃（`backdrop-filter`）**：
   - **禁止**在滚动列表项（代理分组/节点、日志/连接虚拟行）、高不透明度（≥ 90%）弹层/通知/Tooltip 及全屏遮罩（`.MuiBackdrop-root`）上使用 `backdrop-filter`（既耗 GPU 离屏通道又几乎看不出透明模糊）。
   - 仅在能透出柔和渐变的静态外框（侧栏、页眉、顶层大卡片）使用，且模糊半径控制在 `8px–12px`。
4. **禁止 `background-attachment: fixed` 与多层重复绘制底纹**：
   - 滚动容器使用 `background-attachment: fixed` 会退回主线程滚动并每帧重绘。
   - 统一把页面底纹画在**不滚动的根容器 `body .layout.MuiPaper-root`** 上，内层 `.layout-content__right` / `.base-container` / `.base-container > section` / `.base-page` 一律设为 `background: transparent !important;`——既跨区零错缝，又能保持 GPU 合成滚动。
5. **克制选择器与高频区域重绘**：
   - 避免全 DOM 通配符 `*` + `:not(.monaco-editor *)`（字体/字重走继承 + 显式 MUI 类列表，像素风清圆角也只列组件类并设 `--border-radius: 0px !important`）。
   - **不要过渡 `box-shadow`**（`transition` 只放 `transform`、`opacity`、`background-color`、`border-color`）；**不要给虚拟列表行 `[data-index]` 加 `transition`**。
   - 连接/日志/规则页属高频刷新区，避免嵌套 `:has()`（例如日志行直接用 `.base-container.no-padding [data-index] > div:has(> .data)`），也避免在每秒刷新的 `.the-traffic *` 上加模糊 `text-shadow` 或 `filter`。

## 改框架脚本时
- 公共逻辑只放 `tools/lib/common.ps1`；脚本需兼容 **Windows PowerShell 5.1**。
- `.ps1` 必须保存为 **UTF-8 带 BOM + CRLF**（否则 5.1 下中文乱码）；`.bat` 为 UTF-8 无 BOM + CRLF。
- 修改后跑一遍：validate → build 两种模式 → pack → 解压后再 build。
