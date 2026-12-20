# Clash Verge Rev 选择器速查

> 基于 Clash Verge Rev（Tauri v2 + MUI）实测整理，来源 `themes/choco-toffee-pixel/theme.css`。
> 软件升级后类名可能变化，新主题出问题时先用 DevTools 核对。

## 骨架
| 选择器 | 作用 / 注意 |
| --- | --- |
| `.layout.MuiPaper-root` | 根容器本身是 Paper，不滚动 —— 清掉 margin/border/box-shadow，**统一在这里画页面底纹** |
| `.layout .layout-content__right .the-content` | Windows 下 `top: 5px` 造成顶部露缝 → 设 0 |
| `.layout .the_titlebar` | 自绘标题栏（关闭系统标题栏时）；`.windows.layout ... :last-child` 为关闭按钮 |
| `.layout-content__right`, `.base-container`, `.base-container > section`, `.base-page` | 滚动内容区，统一设为 `background: transparent !important` 透出根容器底纹（**不要用 `background-attachment: fixed`**，否则强制退回主线程滚动重绘） |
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
`.MuiDialog-paper`, `.MuiDrawer-paper.MuiPaper-root`, `.MuiPopover-root .MuiPaper-root`, `.MuiMenu-paper`, `.MuiAutocomplete-popper .MuiPaper-root`,
`.MuiDialogTitle-root`, `.MuiDialogActions-root`, `.MuiMenuItem-root`, `.MuiAutocomplete-option`, `.MuiTooltip-tooltip`,
`.MuiSnackbarContent-root`, `.MuiSnackbarContent-message`（连接详情卡 `ConnectionDetail` 内层 `div > span:not([class*="Mui"])` 带内联黑字，务必显式覆盖）,
`.MuiAlert-standard{Info,Error,Success,Warning}`, `.MuiBackdrop-root:not(.MuiBackdrop-invisible)`
- 弹窗内特例：`ProviderButton`（规则/代理提供者）的 `.MuiDialogContent-root .MuiList-root .MuiListItem-root` 在浅色模式下硬编码 `#ffffff` 背景；`UpdateViewer` Markdown 容器 `.MuiDialogContent-root > .MuiBox-root` 带 `text.primary`；`BaseFieldset` 的 `fieldset.MuiBox-root > legend` 带白底黑字；`HotkeyInput` 的 `.list .item` 带 `text.primary`。

## 特定页面
| 页面 | 选择器 |
| --- | --- |
| 设置列表 | `.base-container .MuiList-root .MuiListItem-root / .MuiListItemButton-root`, `.MuiListSubheader-root` |
| 首页网络测试 | `TestBox`：`.base-content > .MuiGrid-container .MuiBox-root:has(> [data-sortable-handle])`（`Apple`/`GitHub` 为纯黑 SVG，暗色主题建议反白） |
| 代理页 | 容器 `.base-container.no-padding`；分组栏 `div:not(.MuiBox-root) > .MuiListItemButton-root`（副标题 `.MuiListItemText-secondary span`）；节点卡 `:is(.MuiBox-root, .MuiListItem-root) > .MuiListItemButton-root`（单列节点名在 `.MuiListItemText-secondary > .MuiBox-root`）；链式代理卡 `.MuiPaper-root .MuiBox-root:has(> .MuiBox-root [data-testid="DragIndicatorIcon"])` |
| 订阅页 | 卡片 `.MuiBox-root[aria-selected="true/false"]`；底部 Merge/Script 卡 `.base-content > .MuiBox-root > .MuiBox-root > .MuiGrid-container > .MuiGrid-root > .MuiBox-root` |
| 连接/日志/规则 | 吸顶栏 `.base-container.no-padding .base-content > .MuiBox-root:first-child:has(.MuiOutlinedInput-root)`；列表行 `[data-index] > :is(div, li)`（兼容 v2.4 `<li>` 与 v2.5+ `<div>`）；日志内容 `[data-index] > div .data` / `.time` / `.type[data-type]` / `.highlight`；v2.5+ 连接表格头 `div:has(+ div > div > [data-connection-field]) > div` 与行 `div:has(> [data-connection-field])`；v2.4 DataGrid `.MuiDataGrid-root` / `.MuiDataGrid-cell` / `.MuiDataGrid-columnHeader` |
| 搜索框开关 | `.MuiInputBase-root svg[aria-label="active"] path` / `svg[aria-label="inactive"] path`（需改 `fill`，仅改 `color` 无效） |
| 滚动条 | `::-webkit-scrollbar`, `-track`, `-thumb`, `-corner` |

## 不能用 CSS 改的
- Canvas 绘制的流量折线图颜色 → 跟随「设置 → 主题设置 → 主题色」，所以 theme.json 里写 `accentColor` 提示用户。
- Monaco 编辑器内部字体 → 不要强改，会导致光标错位。
