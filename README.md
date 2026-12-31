# ThemiiKit · 银河烤制站

**简体中文** · [English](README.en.md)

> 适用于 **Clash Verge Rev（Tauri v2）** 的离线主题套装与主题工程工具链  
> 内置 **11 款原创主题**（9 款明亮 + 2 款暗色）、**6 款开源/自由商用字体**（含按需 WOFF2 分片），双击即可一键烤制可粘贴的注入 CSS。

![ThemiiKit 11 款主题全览](previews/overview-collage.png)

---

## 核心特性

- **全组件深度定制**：覆盖骨架底纹、侧边栏、首页 EnhancedCard、自定义机械/绘本/篆印/终端开关、代理节点卡、订阅进度条、连接/日志/规则虚拟列表与高不透明弹窗。
- **跨深浅模式防串色**：全部 9 款明亮与 2 款暗色主题均做了全页面背景、文字、图标与猫猫 Logo 对比保护，即使 Clash Verge Rev 处于相反深浅色模式也能清晰可读。
- **轻量化与低耗能**：
  - 6 款内置中文字体均已配置 `subsets/*.woff2`（`ui` + `common`）按需分片，免装模式下首屏仅加载几十到几百 KB 核心片，且 `fallbackUnicodeRange` 排除 Emoji 区段以保留彩色节点国旗并避免触发全量字体加载。
  - 零常驻 `infinite` 动效、禁用 `background-attachment: fixed`、克制 `backdrop-filter` 并支持 `prefers-reduced-motion`，避免 WebView2 闲置掉帧与 GPU 不休眠。
- **离线可用 & 隐私隔离**：
  - 源文件（`themes/`、`fonts/`）严禁包含本机绝对路径或外网资源；
  - 含本机路径的生成物仅输出在 `output/`（已被 `.gitignore` 忽略）；
  - `tools/validate.ps1` 与 `tools/pack.ps1` 内置自动隐私扫描，发给朋友前自动拦截泄漏。

---

## 主题橱窗（11 款）

> 以下预览图均由各主题真实 `theme.css` 与内置字体渲染生成（界面内节点、速率与流量数据均为示例占位数据）。

| 主题 | 风格定位 | 深浅 | 推荐主题色 | 字体 |
| --- | --- | :---: | :---: | --- |
| **巧克力** `[85% · 12G]` | 复古像素 · 奶油黑巧 | 浅色 | `#b8742f` | Z+工坊像素 + 破晓像素 |
| **BerryBoy 98** `◆ 1-UP · 18G` | 掌机像素 · 蓝粉按键 | 浅色 | `#ea5b8e` | Z+工坊像素 + 破晓像素 |
| **海盐琉璃** `0℃ · Sea Salt` | 新拟物毛玻璃 · 蓝白通透 | 浅色 | `#3b82f6` | 免装（系统字体） |
| **白桃鲜奶** `No.04 · 250ml` | 明调扁平 · 奶白白桃 | 浅色 | `#f26b4b` | 免装（系统字体） |
| **宇治抹茶大福** `【茶寮限定 · 15文】` | 日系手账 · 暖纸抹茶 | 浅色 | `#588751` | 霞鹜文楷轻便版 |
| **芋泥星轨 · 夜航版** `☆ 23:59` | 暗色星轨 · 绘本万圣 | 暗色 | `#a78bfa` | 免装（系统字体） |
| **芋泥星轨 · 日航版** `☆ 09:30` | 淡色星轨 · 糖果绘本 | 浅色 | `#7c5ce6` | 免装（系统字体） |
| **布丁!** `POP! · 9G` | 软萌波普 · 鹅黄贴纸 | 浅色 | `#f09a1a` | 霞鹜漫黑 |
| **旧书店** `No.84 · 铅印明朝` | 复古阅读 · 铅印书页 | 浅色 | `#8c2d38` | 汇文明朝体 |
| **青瓷朱砂** `「壹盏 · 16文」` | 新中式 · 青瓷端砚 | 浅色 | `#c23c2c` | 钟齐志莽行书 + 汇文明朝体 |
| **MintOS 88** `[CRT · 00:42]` | 暗色终端 · 薄荷黑巧 | 暗色 | `#4ee6a8` | 免装（系统等宽） |

### 逐款预览

<table>
  <tr>
    <td width="50%">
      <strong>巧克力</strong> <code>choco-toffee-pixel</code><br/>
      <img src="previews/choco-toffee-pixel.png" alt="巧克力" width="100%" />
    </td>
    <td width="50%">
      <strong>BerryBoy 98</strong> <code>soda-berry-pixel</code><br/>
      <img src="previews/soda-berry-pixel.png" alt="BerryBoy 98" width="100%" />
    </td>
  </tr>
  <tr>
    <td>
      <strong>海盐琉璃</strong> <code>sea-salt-glass</code><br/>
      <img src="previews/sea-salt-glass.png" alt="海盐琉璃" width="100%" />
    </td>
    <td>
      <strong>白桃鲜奶</strong> <code>peach-milk-flat</code><br/>
      <img src="previews/peach-milk-flat.png" alt="白桃鲜奶" width="100%" />
    </td>
  </tr>
  <tr>
    <td>
      <strong>宇治抹茶大福</strong> <code>matcha-mochi-paper</code><br/>
      <img src="previews/matcha-mochi-paper.png" alt="宇治抹茶大福" width="100%" />
    </td>
    <td>
      <strong>芋泥星轨 · 夜航版</strong> <code>taro-galaxy-dark</code><br/>
      <img src="previews/taro-galaxy-dark.png" alt="芋泥星轨 · 夜航版" width="100%" />
    </td>
  </tr>
  <tr>
    <td>
      <strong>芋泥星轨 · 日航版</strong> <code>taro-galaxy-light</code><br/>
      <img src="previews/taro-galaxy-light.png" alt="芋泥星轨 · 日航版" width="100%" />
    </td>
    <td>
      <strong>布丁!</strong> <code>lemon-pudding-pop</code><br/>
      <img src="previews/lemon-pudding-pop.png" alt="布丁!" width="100%" />
    </td>
  </tr>
  <tr>
    <td>
      <strong>旧书店</strong> <code>old-bookshop-serif</code><br/>
      <img src="previews/old-bookshop-serif.png" alt="旧书店" width="100%" />
    </td>
    <td>
      <strong>青瓷朱砂</strong> <code>cinnabar-ink-tea</code><br/>
      <img src="previews/cinnabar-ink-tea.png" alt="青瓷朱砂" width="100%" />
    </td>
  </tr>
  <tr>
    <td>
      <strong>MintOS 88</strong> <code>mint-choc-crt</code><br/>
      <img src="previews/mint-choc-crt.png" alt="MintOS 88" width="100%" />
    </td>
    <td>
      <sub>💡 提示：在 Clash Verge Rev「设置 → 主题设置」中同步设置对应推荐主题色，Canvas 流量折线图也会随之变色。</sub>
    </td>
  </tr>
</table>

---

## 快速使用

### Windows（推荐）

1. 将仓库下载或 `git clone` 到一个固定文件夹（请勿在压缩包预览窗口中直接运行）。
2. 双击根目录的 **`安装主题.bat`** 启动交互菜单：
   - 输入想体验的主题序号并回车；
   - 带定制字体的主题默认选 **`[1] 免装字体`**（自动使用 WOFF2 按需分片，无需安装到系统；若希望把字体装进系统并删除本文件夹，可选 `[2] 让我装进系统`）；
   - 脚本会自动生成完整 CSS 并复制到剪贴板。
3. 打开 **Clash Verge Rev → 设置 → 主题设置**：
   - 将 **主题色** 改为终端提示的推荐色号（可选，让 Canvas 折线图更协调）；
   - 点开 **CSS 注入**，清空原有内容，按 `Ctrl + V` 粘贴并保存；
   - 若定制字体未立即刷新，完全退出并重启 Clash Verge Rev 即可。

### macOS

- **免装字体主题**（海盐琉璃 / 白桃鲜奶 / 芋泥星轨 · 夜航版 / 芋泥星轨 · 日航版 / MintOS 88）：直接打开对应 `themes/<theme-id>/theme.css`，全选复制粘贴到「CSS 注入」即可使用。
- **定制字体主题**：在 `fonts/<font-id>/` 中双击安装对应的 `.ttf` / `.otf` 字体，再使用 `local` 模式生成的 CSS 粘贴注入。

---

## 目录结构

```text
ThemiiKit/
├─ 安装主题.bat                  # Windows 一键入口（调用 tools/build.ps1）
├─ 使用说明.txt                  # 分发给用户的简明使用说明
├─ LR的烤炉配方手册.md           # 主题扩建指南 & AI 接管工程手册
├─ previews/                     # 主题预览截图与总览拼图
├─ themes/<theme-id>/            # 主题源文件（theme.json + theme.css，零本机路径）
├─ fonts/<font-id>/              # 共享开源字体池（font.json + 原字体 + subsets/*.woff2 + 授权）
├─ tools/
│  ├─ build.ps1                  # 交互菜单 & CLI CSS 构建器 → output/
│  ├─ validate.ps1               # 全量合法性、GBK 与隐私校验
│  ├─ new-theme.ps1              # 新建主题脚手架（模板或基于现有主题）
│  ├─ add-font.ps1               # 导入字体并解析 SFNT name 表
│  ├─ pack.ps1                   # 白名单打包标准分享包 / -Dev 开发共创包 → dist/
│  ├─ lib/common.ps1             # 公共函数库（兼容 PowerShell 5.1）
│  └─ templates/theme.css        # 新主题基础模板
└─ .agents/skills/clash-theme-authoring/
   ├─ SKILL.md                   # AI 辅助开发规范
   └─ references/                # 清单规范与 Clash Verge Rev 选择器速查
```

> `output/`（含本机绝对路径的生成 CSS）与 `dist/`（打包产物 zip）均已在 `.gitignore` 中忽略，不会被提交到 Git。

---

## 开发、校验与打包命令

所有脚本均兼容 **Windows PowerShell 5.1**，在仓库根目录执行：

```powershell
# 全量校验（清单字段、字体引用、花括号配对、GBK 安全、隐私路径扫描）
powershell -NoProfile -ExecutionPolicy Bypass -File tools\validate.ps1 -IncludeTest

# 命令行批量构建指定主题或全部主题
powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Theme choco-toffee-pixel -NoPause
powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Theme all -Mode local -NoClipboard -NoPause

# 基于现有主题新建主题骨架
powershell -NoProfile -ExecutionPolicy Bypass -File tools\new-theme.ps1 -Id my-theme -Name "我的主题" -From peach-milk-flat -Accent "#e05a7a"

# 打包发给朋友的纯净分享包 → dist/ThemiiKit-银河烤制站-<日期>.zip
powershell -NoProfile -ExecutionPolicy Bypass -File tools\pack.ps1

# 打包开发共创包（含工具脚本、配方手册与 AI Skills）→ dist/ThemiiKit-银河烤制站-开发版-<日期>.zip
powershell -NoProfile -ExecutionPolicy Bypass -File tools\pack.ps1 -Dev
```

更多细节（Clash Verge Rev `@scope` 避坑、深浅模式适配、低耗能规范与 AI 接管提示词）请参阅 [LR的烤炉配方手册.md](LR的烤炉配方手册.md)。

---

## 内置字体与开源授权

转发或打包时，请随字体保留版权声明和完整授权文件。五款字体采用 SIL OFL 1.1，修改或分片时请留意保留字体名称条款。汇文明朝体可随软件分发，不可单独转售。以下授权仅适用于对应字体。

| 字体 ID | 字体名称 | 授权协议 | 授权文件 |
| --- | --- | --- | --- |
| `zlabs-pixel-12px` | Z+工坊像素黑体 12px | SIL OFL-1.1 | [LICENSE-OFL.txt](fonts/zlabs-pixel-12px/LICENSE-OFL.txt) |
| `poxiao-pixel` | 破晓像素（PoxiaoPixel） | SIL OFL-1.1 | [LICENSE-OFL.txt](fonts/poxiao-pixel/LICENSE-OFL.txt) |
| `lxgw-wenkai-lite` | 霞鹜文楷轻便版 | SIL OFL-1.1 | [LXGWWenKaiLite-OFL.txt](fonts/lxgw-wenkai-lite/LXGWWenKaiLite-OFL.txt) |
| `lxgw-marker-gothic` | 霞鹜漫黑 | SIL OFL-1.1 | [LXGWMarkerGothic-OFL.txt](fonts/lxgw-marker-gothic/LXGWMarkerGothic-OFL.txt) |
| `huiwen-mincho` | 汇文明朝体 | 作者授权声明 | [Huiwen-mincho-LICENSE.txt](fonts/huiwen-mincho/Huiwen-mincho-LICENSE.txt) |
| `zhimang-xing` | 钟齐志莽行书 | SIL OFL-1.1 | [ZhiMangXing-OFL.txt](fonts/zhimang-xing/ZhiMangXing-OFL.txt) |
