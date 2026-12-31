# ThemiiKit

[简体中文](README.md) · **English**

Build a custom look for **Clash Verge Rev** with 11 original themes and six bundled Chinese fonts. On Windows, choose a theme and the offline tool copies the CSS to your clipboard.

![All 11 ThemiiKit themes](previews/overview-collage.png)

## Quick start

### Windows

1. Download and extract the repository or clone it to a folder you plan to keep.
2. Double-click **安装主题.bat**, enter a theme number and press Enter. The menu is in Chinese.
3. For themes with custom fonts, choose **[1] 免装字体** to load fonts from the folder. Keep it in place while using the theme. Choose **[2] 让我装进系统** if you prefer to install the fonts on your system.
4. In Clash Verge Rev, open **Settings → Theme Settings → CSS Injection**. Back up any CSS you want to keep, replace it with the clipboard contents and save.
5. Optionally set the theme color to the suggested hex value to match the traffic chart. If the fonts don’t refresh, quit Clash Verge Rev completely and reopen it.

### macOS

For themes marked **System** or **System monospace**, paste the contents of `themes/<theme-id>/theme.css` into CSS Injection. For other themes, install the matching TTF or OTF files from [fonts](fonts/) and paste CSS generated on Windows with `-Mode local`.

## Theme gallery

Select a name for a full preview. The screenshots use the actual theme CSS with sample traffic and server data. Chinese names match the installer.

| Preview | Menu name | Mode | Accent | Fonts |
| --- | --- | --- | --- | --- |
| [Chocolate](previews/choco-toffee-pixel.png) | [巧克力](themes/choco-toffee-pixel/) | Light | `#b8742f` | Z Labs Pixel + PoxiaoPixel |
| [BerryBoy 98](previews/soda-berry-pixel.png) | [BerryBoy 98](themes/soda-berry-pixel/) | Light | `#ea5b8e` | Z Labs Pixel + PoxiaoPixel |
| [Sea Salt Glass](previews/sea-salt-glass.png) | [海盐琉璃](themes/sea-salt-glass/) | Light | `#3b82f6` | System |
| [Peach Milk](previews/peach-milk-flat.png) | [白桃鲜奶](themes/peach-milk-flat/) | Light | `#f26b4b` | System |
| [Uji Matcha Daifuku](previews/matcha-mochi-paper.png) | [宇治抹茶大福](themes/matcha-mochi-paper/) | Light | `#588751` | LXGW WenKai Lite |
| [Taro Galaxy · Night](previews/taro-galaxy-dark.png) | [芋泥星轨 · 夜航版](themes/taro-galaxy-dark/) | Dark | `#a78bfa` | System |
| [Taro Galaxy · Day](previews/taro-galaxy-light.png) | [芋泥星轨 · 日航版](themes/taro-galaxy-light/) | Light | `#7c5ce6` | System |
| [Pudding!](previews/lemon-pudding-pop.png) | [布丁!](themes/lemon-pudding-pop/) | Light | `#f09a1a` | LXGW Marker Gothic |
| [Old Bookshop](previews/old-bookshop-serif.png) | [旧书店](themes/old-bookshop-serif/) | Light | `#8c2d38` | Huiwen Mincho |
| [Celadon & Cinnabar](previews/cinnabar-ink-tea.png) | [青瓷朱砂](themes/cinnabar-ink-tea/) | Light | `#c23c2c` | Zhi Mang Xing + Huiwen Mincho |
| [MintOS 88](previews/mint-choc-crt.png) | [MintOS 88](themes/mint-choc-crt/) | Dark | `#4ee6a8` | System monospace |

## How it works

- Themes style the sidebar, dashboard, switches, proxy cards, subscription bars, lists and dialogs. Each palette stays readable across light and dark app settings.
- Local WOFF2 subsets load on demand. Emoji use system fallback fonts so flag icons keep their colors.
- Themes respect reduced motion and avoid continuous animations.
- Generated CSS in `output/` can contain local paths. Share a package from `dist/` instead. The validation and packaging scripts check for private paths.

## Development

Each folder under [themes](themes/) contains a `theme.json` manifest and a `theme.css` stylesheet. [fonts](fonts/) holds font manifests, originals, subsets and licenses. Use [add-font.ps1](tools/add-font.ps1) to import fonts. See the [authoring guide](LR的烤炉配方手册.md) in Chinese for design and compatibility notes.

Run these commands from the repository root in Windows PowerShell 5.1.

```powershell
# Validate themes, fonts, encoding and paths
powershell -NoProfile -ExecutionPolicy Bypass -File tools\validate.ps1 -IncludeTest

# Generate one theme or all themes with installed fonts
powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Theme choco-toffee-pixel -NoPause
powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Theme all -Mode local -NoClipboard -NoPause

# Start a theme from Peach Milk
powershell -NoProfile -ExecutionPolicy Bypass -File tools\new-theme.ps1 -Id my-theme -Name "My Theme" -From peach-milk-flat -Accent "#e05a7a"

# Create a shareable ZIP in dist/
powershell -NoProfile -ExecutionPolicy Bypass -File tools\pack.ps1

# Include development tools and documentation
powershell -NoProfile -ExecutionPolicy Bypass -File tools\pack.ps1 -Dev
```

## Font licenses

Keep the copyright notices and full license files with the fonts when redistributing them. Check any Reserved Font Names before modifying or subsetting OFL fonts. Huiwen Mincho may be bundled with software but may not be resold on its own. These terms cover the fonts only.

| Font ID | Font | License | Terms |
| --- | --- | --- | --- |
| `zlabs-pixel-12px` | Z Labs Pixel 12px | SIL OFL-1.1 | [LICENSE-OFL.txt](fonts/zlabs-pixel-12px/LICENSE-OFL.txt) |
| `poxiao-pixel` | PoxiaoPixel | SIL OFL-1.1 | [LICENSE-OFL.txt](fonts/poxiao-pixel/LICENSE-OFL.txt) |
| `lxgw-wenkai-lite` | LXGW WenKai Lite | SIL OFL-1.1 | [LXGWWenKaiLite-OFL.txt](fonts/lxgw-wenkai-lite/LXGWWenKaiLite-OFL.txt) |
| `lxgw-marker-gothic` | LXGW Marker Gothic | SIL OFL-1.1 | [LXGWMarkerGothic-OFL.txt](fonts/lxgw-marker-gothic/LXGWMarkerGothic-OFL.txt) |
| `huiwen-mincho` | Huiwen Mincho | Author’s terms | [Huiwen-mincho-LICENSE.txt](fonts/huiwen-mincho/Huiwen-mincho-LICENSE.txt) |
| `zhimang-xing` | Zhi Mang Xing | SIL OFL-1.1 | [ZhiMangXing-OFL.txt](fonts/zhimang-xing/ZhiMangXing-OFL.txt) |
