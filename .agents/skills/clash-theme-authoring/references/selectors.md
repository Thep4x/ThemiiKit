# Clash Verge Rev 选择器速查

> 基于 Clash Verge Rev（Tauri v2 + MUI）实测整理，来源 `themes/choco-toffee-pixel/theme.css`。
> 软件升级后类名可能变化，新主题出问题时先用 DevTools 核对。

## 骨架
| 选择器 | 作用 / 注意 |
| --- | --- |
| `.layout.MuiPaper-root` | 根容器本身是 Paper，会被通用卡片规则误加边框 → 单独清掉 margin/box-shadow |
| `.layout .layout-content__right .the-content` | Windows 下 `top: 5px` 造成顶部露缝 → 设 0 |
| `.layout .the_titlebar` | 自绘标题栏（关闭系统标题栏时）；`.windows.layout ... :last-child` 为关闭按钮 |
| `.layout-content__right`, `.base-container`, `.base-container > section` | 内容区底色；平铺底纹用 `background-attachment: fixed` 防止错缝 |
| `.base-page > header` | 每页顶部标题栏 |
| `.base-content` | 页面主体 |

## 侧边栏
| 选择器 | 作用 |
| --- | --- |
| `.layout-content__left` | 侧栏容器 |
| `.layout.layout--nav-collapsed .layout-content__left` | 折叠态 |
| `.the-logo` / `.the-menu` / `.the-traffic` | Logo 区 / 导航菜单 / 底部实时流量 |
| `.layout-content__left .MuiListItemButton-root(.Mui-selected)` | 导航项 / 选中项 |

## 卡片 / 首页
| 选择器 | 作用 |
| --- | --- |
| `.MuiPaper-root, .MuiCard-root, .MuiAccordion-root` | 通用卡片 |
| `.base-content > .MuiGrid-container > .MuiGrid-root > *` | 首页/设置页/解锁页**顶层**卡片（只匹配顶层，避免误伤嵌套 Grid） |
| `... > .MuiBox-root > .MuiBox-root:first-child:not(:only-child)` | 首页 EnhancedCard 标题栏 |
| `.base-content > .MuiGrid-container > .MuiGrid-root .MuiGrid-container .MuiPaper-root` | 「流量统计」内嵌小卡片 |
| `.MuiBox-root:has(> [role="combobox"])` | 首页「当前节点」自定义下拉框 |
| `.MuiStack-root > .MuiPaper-root(.MuiPaper-elevation2)` | 「网络设置/代理模式」标签按钮（选中为 elevation2，其 `::after` 是连接线） |
| `.MuiStack-root:has(> .MuiPaper-root) + .MuiBox-root` / `+ .MuiBox-root + .MuiBox-root` | 标签下的说明框 / 开关托盘 |

## 控件
| 选择器 | 作用 |
| --- | --- |
| `.MuiSwitch-root/-track/-switchBase/-thumb`, `.Mui-checked`, `.MuiSwitch-sizeSmall` | 开关；轨道伪元素可画 I/O 刻度 |
| `.MuiButton-root/-contained/-text`, `.MuiToggleButton-root` | 按钮 |
| `.MuiButtonGroup-root .MuiButtonGroup-grouped` | 分段按钮组（浅色/深色、规则/全局/直连等） |
| `.MuiIconButton-root` | 小图标按钮 |
| `.MuiTouchRipple-root` | 水波纹（像素风通常 `display:none`） |
| `.MuiOutlinedInput-root/-notchedOutline`, `.MuiInputLabel-root`, `.MuiSelect-icon` | 输入框 |
| `.MuiInputBase-root .MuiSvgIcon-root[aria-label="active"]` | 搜索框 Aa / ab / .* 激活态 |
| `.MuiChip-root`, `.MuiLinearProgress-root/-bar`, `.MuiTabs-indicator`, `.MuiTab-root` | 标签/进度条/Tabs |

## 弹层
`.MuiDialog-paper`, `.MuiPopover-root .MuiPaper-root`, `.MuiMenu-paper`, `.MuiAutocomplete-popper .MuiPaper-root`,
`.MuiDialogTitle-root`, `.MuiDialogActions-root`, `.MuiMenuItem-root`, `.MuiTooltip-tooltip`,
`.MuiSnackbarContent-root`, `.MuiAlert-standard{Error,Success,Warning}`, `.MuiBackdrop-root:not(.MuiBackdrop-invisible)`

## 特定页面
| 页面 | 选择器 |
| --- | --- |
| 设置列表 | `.base-container .MuiList-root .MuiListItem-root / .MuiListItemButton-root`, `.MuiListSubheader-root` |
| 代理页 | 容器 `.base-container.no-padding`；分组栏 `div:not(.MuiBox-root) > .MuiListItemButton-root`；节点卡 `:is(.MuiBox-root, .MuiListItem-root) > .MuiListItemButton-root` |
| 订阅页 | 卡片 `.MuiBox-root[aria-selected="true/false"]`；底部 Merge/Script 卡 `.base-content > .MuiBox-root > .MuiBox-root > .MuiGrid-container > .MuiGrid-root > .MuiBox-root` |
| 连接/日志/规则 | 吸顶栏 `.base-container.no-padding .base-content > .MuiBox-root:first-child:has(.MuiOutlinedInput-root)`；行 `[data-index] > div` |
| 滚动条 | `::-webkit-scrollbar`, `-track`, `-thumb`, `-corner` |

## 不能用 CSS 改的
- Canvas 绘制的流量折线图颜色 → 跟随「设置 → 主题设置 → 主题色」，所以 theme.json 里写 `accentColor` 提示用户。
- Monaco 编辑器内部字体 → 不要强改，会导致光标错位。
