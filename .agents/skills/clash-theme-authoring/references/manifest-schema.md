# 清单字段说明

## themes/&lt;id&gt;/theme.json

| 字段 | 必填 | 说明 |
| --- | --- | --- |
| `id` | ✔ | 与文件夹同名，`^[a-z0-9][a-z0-9-]{1,47}$` |
| `name` | ✔ | 菜单中显示的名称 |
| `version` | ✔ | 如 `3.1.0`，改动后递增 |
| `fonts` | ✔ | 数组，每项 `{ "family": "CSS 别名", "font": "fonts 下的 id" }`；可为空数组（只用系统字体） |
| `description` |  | 菜单中显示的一句话道具风简介 |
| `badge` |  | 名称旁的小点缀（英文、数字、价格、时间等，如 `[85% · 12G]`、`0℃ · Sea Salt`） |
| `tags` |  | 菜单第三行带对应风格花边的标签栏（如 `■■ 复古像素 \| 奶油黑巧 \| 附像素字体 ■■`） |
| `menuColor` |  | 菜单中主题名称的控制台颜色（合法 `ConsoleColor` 名，默认 `Cyan`） |
| `badgeColor` |  | 菜单中徽标与第三行花边栏的控制台颜色（合法 `ConsoleColor` 名，默认跟随 `menuColor`） |
| `accentColor` |  | `#RRGGBB`，提示用户在 Clash Verge 主题色中设置（Canvas 流量图无法被 CSS 改色） |
| `order` |  | 菜单排序，小的在前；不填时自动补位排在末尾（`new-theme.ps1` 会自动顺延为最大 `order + 10`） |
| `test` |  | `true` = 测试主题：默认不进菜单、不进压缩包 |

`fonts` 每项还可选：`weight`（默认 `100 900`）、`style`（默认 `normal`）、`display`（默认 `swap`）、`unicodeRange`。
同一字体可以被多个别名 / 多个主题引用。

示例：
```json
{
  "id": "choco-toffee-pixel",
  "name": "奶油咖啡巧克力 · 像素",
  "version": "3.1.0",
  "description": "黑巧描边 + 奶油卡片 + 太妃糖强调的复古像素风，浅色。",
  "accentColor": "#b8742f",
  "order": 10,
  "test": false,
  "fonts": [
    { "family": "CocoaPixel", "font": "zlabs-pixel-12px" },
    { "family": "CocoaPixelTitle", "font": "poxiao-pixel" }
  ]
}
```

## fonts/&lt;id&gt;/font.json

| 字段 | 必填 | 说明 |
| --- | --- | --- |
| `id` | ✔ | 与文件夹同名 |
| `name` | ✔ | 显示名（提示用户安装哪个字体时使用） |
| `file` | ✔ | 同目录下的字体文件名（.ttf/.otf/.woff/.woff2） |
| `license` | ✔ | 同目录下的授权文件名；分发字体必须附带 |
| `localNames` | 建议 | `local()` 匹配名：完整名(nameID 4)、PostScript 名(6)、家族名(1/16)，各语言版本都放 |
| `licenseType` |  | 如 `OFL-1.1` |
| `source` |  | 字体出处网址 |
| `subsets` | 可选 | WOFF2 按需分片数组，每项 `{ "file": "subsets/ui.woff2", "unicodeRange": "U+..." }`，按优先级从高到低排列（推荐 `[ui, common]`） |
| `fallbackUnicodeRange` | 可选 | 配置 `subsets` 时用于原字体生僻字兜底的 `unicode-range`（仅含非 Emoji 脚本区段，如 `U+3400-4DBF,U+4E00-9FFF`，严禁包含旗帜/符号 Emoji 区段） |

`tools/add-font.ps1` 会自动生成基础字段；超过 2 MB 的 CJK 字体建议补充 `subsets/*.woff2` 与 `fallbackUnicodeRange` 以降低免装模式内存占用。

## 生成规则（build）
每个 fonts 条目生成对应 `@font-face`：
- `local` 模式：生成单条 `src: local(...)...`（使用系统已安装的完整字体，不带分片）
- `asset` 模式：
  - 若 `font.json` 未配置 `subsets`（或 `theme.json` 条目显式指定了 `unicodeRange`）：生成单条，在 `local(...)` 后追加 `http://asset.localhost/...` 与 `https://...`
  - 若 `font.json` 配置了 `subsets`：按 CSS Fonts 4 逆序匹配规则依次输出 `fallbackUnicodeRange`（原字体，最低优先级）→ `subsets` 逆序分片（使首屏核心分片 `ui.woff2` 排在最后 = 最高优先级），正常界面仅加载几十到几百 KB 的 `ui.woff2`，生僻字才按需拉取原字体
  （Windows WebView2 使用 http，macOS/Linux 使用 https / asset 协议）。
输出文件：`output/<theme-id>.<mode>.css`，同时复制到剪贴板。
