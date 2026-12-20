# =====================================================================
#  ThemiiKit · 银河烤制站 — 补给机器人 LR 换装终端
#  由根目录「安装主题.bat」调用；也支持命令行非交互调用：
#    powershell -File tools\build.ps1 -Theme choco-toffee-pixel -Mode asset -NoPause
#    powershell -File tools\build.ps1 -Theme all -NoClipboard -NoPause
#  生成结果只写入 output\，永远不会修改 themes\ 下的源文件。
# =====================================================================
[CmdletBinding()]
param(
    [string]$Theme,                              # 主题 id；all = 全部生成
    [ValidateSet('asset', 'local')][string]$Mode, # asset = 免装字体；local = 已安装字体
    [switch]$NoClipboard,
    [switch]$NoPause,
    [switch]$IncludeTest                         # 显示/允许 test=true 的测试主题
)

$ErrorActionPreference = 'Stop'
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    [Console]::InputEncoding  = [System.Text.Encoding]::UTF8
} catch {}
. "$PSScriptRoot\lib\common.ps1"

function Read-Prompt([string]$Message) {
    $raw = Read-Host $Message
    if ($null -eq $raw) { return $null }
    return $raw.Trim()
}

function Exit-Kit([int]$Code) {
    if (-not $NoPause) { Write-Host ''; Read-Host '[LR] 按一下回车键关闭补给终端～' | Out-Null }
    exit $Code
}

$interactive = -not $Theme
$cliMode = $Mode

Write-Host ''
Write-Host '  ☆====================================================☆' -ForegroundColor Yellow
Write-Host '        ThemiiKit · 银河烤制站  [轨道补给点 #07]' -ForegroundColor Yellow
Write-Host '     嘀——欢迎停靠！我是值班烤制机器人 LR (*^▽^*)' -ForegroundColor Cyan
Write-Host '     烤炉恒温就绪，今天想给 Clash 换哪款口味呢～☆' -ForegroundColor DarkYellow
Write-Host '  ☆====================================================☆' -ForegroundColor Yellow

try {
    $fonts  = Get-AllFonts
    $themes = Get-AllThemes -IncludeTest:$IncludeTest
} catch {
    Write-Host ''
    Write-Host "[LR-警报] (o·_·o) 补给舱清单读取失败：$($_.Exception.Message)" -ForegroundColor Red
    Write-Host '[LR] 请先把整个压缩包解压到一个固定文件夹再双击我，不要在压缩包预览里直接启动哦～' -ForegroundColor Yellow
    Exit-Kit 1
}
if ($themes.Count -eq 0) {
    Write-Host ''
    Write-Host '[LR-警报] (o·_·o) 橱窗扫描结果为 0，找不到 themes 目录下的主题呢～请先完整解压哦！' -ForegroundColor Red
    Exit-Kit 1
}

$round = 0
while ($true) {
    $round++
    $selected = @()
    $runMode = $cliMode

    # ------------------------------------------------------------ 挑选口味
    if ($interactive) {
        Write-Host ''
        if ($round -eq 1) {
            Write-Host '  ◆ 今日银河橱窗（均为新鲜现烤）：' -ForegroundColor Magenta
        } else {
            Write-Host '  ☆-------------- LR 重新打开甜品橱窗 --------------☆' -ForegroundColor Magenta
        }
        Write-Host ''
        for ($i = 0; $i -lt $themes.Count; $i++) {
            $t = $themes[$i]
            $testTag = if (Get-Prop $t 'test' $false) { ' [试吃舱]' } else { '' }
            $badge = Get-Prop $t 'badge' ''
            $validColors = [Enum]::GetNames([ConsoleColor])
            $nameColor = Get-Prop $t 'menuColor' 'Cyan'
            if ($nameColor -notin $validColors) { $nameColor = 'Cyan' }
            $subColor = Get-Prop $t 'badgeColor' $nameColor
            if ($subColor -notin $validColors) { $subColor = 'DarkYellow' }

            $tName = Get-Prop $t 'name' $t.FolderName
            Write-Host ("  [{0}] ★ {1}" -f ($i + 1), $tName) -ForegroundColor $nameColor -NoNewline
            if ($badge) { Write-Host "  $badge" -ForegroundColor $subColor -NoNewline }
            if ($testTag) { Write-Host $testTag -ForegroundColor DarkGray -NoNewline }
            Write-Host ''

            $desc = Get-Prop $t 'description' ''
            if ($desc) { Write-Host "        $desc" -ForegroundColor White }
            $tags = Get-Prop $t 'tags' ''
            if (-not $tags) {
                $tags = if (@(Get-Prop $t 'fonts' @()).Count -eq 0) { '── 系统字体 · 免装字体 ──' } else { '── 附定制字体 ──' }
            }
            Write-Host "        $tags" -ForegroundColor $subColor
            Write-Host ''
        }
        Write-Host '  [A] 全舱出货！一次性烤制全部口味到 output 文件夹（不覆盖剪贴板）' -ForegroundColor DarkCyan
        Write-Host '  [Q] 暂时吃饱啦，让 LR 进入休眠' -ForegroundColor DarkGray
        Write-Host ''
        $quitNow = $false
        while ($true) {
            $ans = Read-Prompt '[LR] 请报出想吃的编号吧 (^·ω·^)'
            if ($null -eq $ans -or $ans -match '^[Qq]$') { $quitNow = $true; break }
            if ($ans -match '^[Aa]$') { $selected = $themes; break }
            $n = 0
            if ([int]::TryParse($ans, [ref]$n) -and $n -ge 1 -and $n -le $themes.Count) { $selected = @($themes[$n - 1]); break }
            Write-Host '  [LR] 嘀…没在橱窗里找到这个编号呢 (>ω<) 再输一次数字试试～' -ForegroundColor Yellow
        }
        if ($quitNow) {
            Write-Host ''
            Write-Host '  [LR] 收到指令！烤炉进入星际节能待机，祝你航行顺风，随时欢迎再来补给 (*^▽^*)' -ForegroundColor Cyan
            exit 0
        }
    } elseif ($Theme -eq 'all') {
        $selected = $themes
    } else {
        $t = Find-Theme $Theme -IncludeTest:$IncludeTest
        if ($null -eq $t) {
            Write-Host "[LR-警报] (o·_·o) 菜单里没有收录这款口味：$Theme" -ForegroundColor Red
            Write-Host ('[LR] 目前在售：' + (($themes | ForEach-Object { $_.id }) -join ', '))
            Exit-Kit 1
        }
        $selected = @($t)
    }

    # ------------------------------------------------------------ 字体模式（免装字体主题自动跳过）
    $needsCustomFont = (@($selected | Where-Object { @(Get-Prop $_ 'fonts' @()).Count -gt 0 }).Count -gt 0)
    if (-not $runMode) {
        if ($interactive -and $needsCustomFont) {
            Write-Host ''
            Write-Host '  [LR] 检测到这款口味配有专属定制字体，请选择使用方式：' -ForegroundColor Magenta
            Write-Host '    [1] 免装字体（推荐～）：直接读取本补给包里的字体，不用装，记得留好文件夹别删'
            Write-Host '    [2] 让我装进系统：出炉后把 LR 列出的字体右键「安装」进电脑（装完可删本文件夹）'
            $m = Read-Prompt '[LR] 请选 1 或 2（直接回车默认 = 1）'
            $runMode = if ($m -eq '2') { 'local' } else { 'asset' }
        } elseif ($interactive) {
            $runMode = 'local'
        } else {
            $runMode = 'asset'
        }
    }

    # ------------------------------------------------------------ 烤制出炉
    Write-Host ''
    $results = @()
    foreach ($t in $selected) {
        $tId   = Get-Prop $t 'id' $t.FolderName
        $tName = Get-Prop $t 'name' $tId
        $tFonts = @(Get-Prop $t 'fonts' @())
        $missing = @()
        foreach ($e in $tFonts) {
            $f = $fonts[$e.font]
            if ($null -eq $f) { $missing += "$($e.font)（fonts\$($e.font)\font.json）" }
            elseif ($runMode -eq 'asset') {
                if (-not (Test-Path -LiteralPath $f.FilePath)) { $missing += (Get-RelPath $f.FilePath) }
                foreach ($sub in @(Get-Prop $f 'subsets' @())) {
                    $sf = Get-Prop $sub 'file' ''
                    if ($sf) {
                        $sp = Join-Path $f.Dir $sf
                        if (-not (Test-Path -LiteralPath $sp)) { $missing += (Get-RelPath $sp) }
                    }
                }
            }
        }
        if (-not (Test-Path -LiteralPath $t.CssPath)) { $missing += (Get-RelPath $t.CssPath) }
        if ($missing.Count -gt 0) {
            Write-Host "[LR-警报] (o·_·o) 「$tName」缺少原料：" -ForegroundColor Red
            $missing | ForEach-Object { Write-Host "   - $_" -ForegroundColor Red }
            Write-Host '[LR] 请确认已将整个压缩包完整解压后再试哦～' -ForegroundColor Yellow
            Exit-Kit 1
        }
        $effectiveMode = if ($tFonts.Count -eq 0) { 'local' } else { $runMode }
        $css = Build-ThemeCss $t $fonts $effectiveMode
        $out = Join-Path $script:OutputDir ("{0}.{1}.css" -f $tId, $effectiveMode)
        Write-TextUtf8 $out $css
        $results += [PSCustomObject]@{ Theme = $t; Css = $css; Path = $out; HasFonts = ($tFonts.Count -gt 0); Mode = $effectiveMode }
        Write-Host "  [LR-出炉] ★ $tName → $(Get-RelPath $out)" -ForegroundColor Green
    }

    # ------------------------------------------------------------ 传输剪贴板 & 食用指南
    if ($results.Count -eq 1) {
        $r = $results[0]
        if (-not $NoClipboard) {
            try {
                Set-Clipboard -Value $r.Css
                Write-Host '  [LR-传输] 嘀！完整主题代码已安全送达你的剪贴板 ヾ(≧▽≦*)o' -ForegroundColor Green
            } catch {
                Write-Host "  [LR-提示] 剪贴板通道暂时繁忙，麻烦手动打开 $(Get-RelPath $r.Path) 全选复制一下哦～" -ForegroundColor Yellow
            }
        }
        Write-Host ''
        Write-Host '  ◆ 食用步骤（在 Clash Verge Rev 里）：' -ForegroundColor Cyan
        Write-Host '    1. 打开「设置 → 主题设置」'
        $accent = Get-Prop $r.Theme 'accentColor' ''
        if ($accent) { Write-Host "    2. （风味加成）把「主题色」设为 $accent ，流量小折线图也会同步换色哦～" -ForegroundColor Yellow }
        Write-Host '    3. 点开「CSS 注入」，清空旧内容，Ctrl+V 粘贴并保存！'
        if ($r.HasFonts) {
            Write-Host '    4. 如果定制字体还没刷新出来，完全退出再重启一次 Clash Verge Rev 就好啦☆'
        } else {
            Write-Host '    4. 如果个别细节还没立刻刷新，切一下页面或重启一次 Clash Verge Rev 就好啦☆'
        }

        Write-Host ''
        if (-not $r.HasFonts) {
            Write-Host '  [LR-贴士] 这款直接用系统自带字体，不用装字体，以后删掉补给包文件夹也照常发光哦 (*^▽^*)' -ForegroundColor Green
        } elseif ($r.Mode -eq 'asset') {
            Write-Host '  [LR-贴士] 免装字体模式记得把本文件夹留在原位；要是以后搬家了，双击我重新烤一次贴上就行啦！' -ForegroundColor DarkYellow
        } else {
            $need = @(Get-Prop $r.Theme 'fonts' @()) | ForEach-Object { $fonts[$_.font] } | Sort-Object id -Unique
            Write-Host '  [LR-贴士] 请把下面对应路径的字体文件右键点「安装」（已装过可跳过，装完即可删掉本文件夹）：' -ForegroundColor DarkYellow
            $need | ForEach-Object { Write-Host "     · $($_.name)   ($(Get-RelPath $_.FilePath))" -ForegroundColor DarkYellow }
        }
    } else {
        Write-Host ''
        Write-Host '  [LR-出炉] 全部口味已打包存进 output 文件夹啦！打开任意 .css 全选粘贴即可享用 (*^▽^*)' -ForegroundColor Cyan
        if ($runMode -eq 'local' -and $needsCustomFont) {
            $allNeed = @($results | Where-Object { $_.HasFonts } | ForEach-Object { @(Get-Prop $_.Theme 'fonts' @()) } | ForEach-Object { $fonts[$_.font] } | Sort-Object id -Unique)
            if ($allNeed.Count -gt 0) {
                Write-Host '  [LR-贴士] 你选了「让我装进系统」，请把下面用到的字体文件右键点「安装」（装完即可删掉本文件夹）：' -ForegroundColor DarkYellow
                $allNeed | ForEach-Object { Write-Host "     · $($_.name)   ($(Get-RelPath $_.FilePath))" -ForegroundColor DarkYellow }
            }
        }
    }

    # ------------------------------------------------------------ 命令行非交互直接退出；交互模式询问是否继续试吃
    if (-not $interactive) { Exit-Kit 0 }

    Write-Host ''
    Write-Host '  ----------------------------------------------------' -ForegroundColor DarkGray
    $again = Read-Prompt '  [LR] 烤炉还热乎着呢～还要再尝一款别的皮肤吗？[Y] 继续挑 / [回车] 吃饱退出'
    if ($null -ne $again -and ($again -match '^[Yy1]$' -or $again -eq '要' -or $again -eq '继续')) {
        continue
    }
    Write-Host ''
    Write-Host '  [LR] 收到！补给舱门缓缓关闭，烤炉进入节能待机～祝你在银河里冲浪愉快 (*^▽^*)' -ForegroundColor Cyan
    exit 0
}
