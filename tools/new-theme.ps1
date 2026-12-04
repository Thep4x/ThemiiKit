# =====================================================================
#  新建主题骨架 themes\<id>\（theme.json + theme.css）
#    从模板（带字体）：powershell -File tools\new-theme.ps1 -Id mint-pixel -Name "薄荷像素" -BodyFont zlabs-pixel-12px -TitleFont poxiao-pixel
#    从模板（免装系统字体）：powershell -File tools\new-theme.ps1 -Id clean-day -Name "晴日" -SystemFont
#    复制已有主题再改：powershell -File tools\new-theme.ps1 -Id choco-dark -Name "黑巧夜间" -From choco-toffee-pixel
#    可选：-Badge "..." -Description "..." -Tags "..." -Accent "#rrggbb" -MenuColor Cyan -BadgeColor Yellow -Order 110 -Test
#  · 不填 -Order 时自动顺延到现有主题最后一位（max order + 10），不会插队。
# =====================================================================
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Id,
    [Parameter(Mandatory)][string]$Name,
    [string]$From,
    [string]$BodyFont,
    [string]$TitleFont,
    [switch]$SystemFont,
    [string]$Badge = '',
    [string]$Description = '',
    [string]$Tags = '',
    [string]$MenuColor = '',
    [string]$BadgeColor = '',
    [string]$Accent = '#888888',
    [Nullable[int]]$Order = $null,
    [switch]$Test
)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
. "$PSScriptRoot\lib\common.ps1"

if ($Id -notmatch $script:IdPattern) { throw "id「$Id」不合法：只能用小写字母、数字、连字符（2~48 位）" }
$dest = Join-Path $script:ThemesDir $Id
if (Test-Path -LiteralPath $dest) { throw "主题目录已存在：themes\$Id" }
if ($Accent -notmatch '^#[0-9a-fA-F]{6}$') { throw 'Accent 必须为 #RRGGBB' }

$validColors = [Enum]::GetNames([ConsoleColor])
if ($MenuColor -and $MenuColor -notin $validColors) { throw "MenuColor「$MenuColor」不合法，可选：$($validColors -join ', ')" }
if ($BadgeColor -and $BadgeColor -notin $validColors) { throw "BadgeColor「$BadgeColor」不合法，可选：$($validColors -join ', ')" }

$fonts = Get-AllFonts
$resolvedOrder = if ($null -ne $Order) { [int]$Order } else { Get-NextThemeOrder }

if ($From) {
    $base = Find-Theme $From -IncludeTest
    if ($null -eq $base) { throw "找不到要复制的主题：$From" }
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Copy-Item -LiteralPath $base.CssPath -Destination (Join-Path $dest 'theme.css')
    $copyFonts = if ($SystemFont) { @() } else { @(Get-Prop $base 'fonts' @()) }
    $json = [ordered]@{
        id          = $Id
        name        = $Name
        badge       = $(if ($Badge) { $Badge } else { Get-Prop $base 'badge' '' })
        version     = '1.0.0'
        description = $(if ($Description) { $Description } else { Get-Prop $base 'description' '' })
        tags        = $(if ($Tags) { $Tags } else { Get-Prop $base 'tags' '' })
        menuColor   = $(if ($MenuColor) { $MenuColor } else { Get-Prop $base 'menuColor' 'Cyan' })
        badgeColor  = $(if ($BadgeColor) { $BadgeColor } else { Get-Prop $base 'badgeColor' 'DarkYellow' })
        accentColor = $(if ($PSBoundParameters.ContainsKey('Accent')) { $Accent } else { Get-Prop $base 'accentColor' $Accent })
        order       = $resolvedOrder
        test        = [bool]$Test
        fonts       = @($copyFonts)
    }
} else {
    $tpl = Read-TextUtf8 (Join-Path $PSScriptRoot 'templates\theme.css')
    if ($SystemFont) {
        $css = $tpl.Replace('{{THEME_NAME}}', $Name).Replace('{{THEME_ID}}', $Id).Replace('{{ACCENT}}', $Accent).
                    Replace('"{{BODY_FAMILY}}", "{{TITLE_FAMILY}}", ', '"Segoe UI Variable", "Segoe UI", "Microsoft YaHei UI", ').
                    Replace('"{{TITLE_FAMILY}}", "{{BODY_FAMILY}}", ', '"Segoe UI Variable", "Segoe UI", "Microsoft YaHei UI", ').
                    Replace('"{{BODY_FAMILY}}", ', '"Cascadia Mono", Consolas, ').
                    Replace('{{BODY_FONT_NAME}}', '系统自带字体').Replace('{{TITLE_FONT_NAME}}', '系统自带字体').
                    Replace('{{BODY_FAMILY}}', '系统无衬线').Replace('{{TITLE_FAMILY}}', '系统无衬线')
        $themeFonts = @()
    } else {
        if (-not $BodyFont) { $BodyFont = @($fonts.Keys | Sort-Object)[0] }
        if (-not $TitleFont) { $TitleFont = $BodyFont }
        foreach ($f in $BodyFont, $TitleFont) { if (-not $fonts.ContainsKey($f)) { throw "字体不存在：$f（可用：$((@($fonts.Keys) | Sort-Object) -join ', ')）" } }

        # family 别名：id 转 PascalCase，避免不同主题之间同名冲突
        $pascal = (($Id -split '-') | ForEach-Object { if ($_) { $_.Substring(0, 1).ToUpperInvariant() + $_.Substring(1) } }) -join ''
        $bodyFamily = "${pascal}Body"
        $titleFamily = "${pascal}Title"

        $css = $tpl.Replace('{{THEME_NAME}}', $Name).Replace('{{THEME_ID}}', $Id).Replace('{{ACCENT}}', $Accent).
                    Replace('{{BODY_FAMILY}}', $bodyFamily).Replace('{{TITLE_FAMILY}}', $titleFamily).
                    Replace('{{BODY_FONT_NAME}}', $fonts[$BodyFont].name).Replace('{{TITLE_FONT_NAME}}', $fonts[$TitleFont].name)
        $themeFonts = @(
            [ordered]@{ family = $bodyFamily; font = $BodyFont },
            [ordered]@{ family = $titleFamily; font = $TitleFont }
        )
    }
    Write-TextUtf8 (Join-Path $dest 'theme.css') $css
    $json = [ordered]@{
        id          = $Id
        name        = $Name
        badge       = $Badge
        version     = '1.0.0'
        description = $Description
        tags        = $Tags
        menuColor   = $(if ($MenuColor) { $MenuColor } else { 'Cyan' })
        badgeColor  = $(if ($BadgeColor) { $BadgeColor } else { 'DarkYellow' })
        accentColor = $Accent
        order       = $resolvedOrder
        test        = [bool]$Test
        fonts       = $themeFonts
    }
}
Write-TextUtf8 (Join-Path $dest 'theme.json') (($json | ConvertTo-Json -Depth 5) + "`n")

Write-Host "[完成] 已创建 themes\$Id  (order=$resolvedOrder)" -ForegroundColor Green
Write-Host "  编辑样式：themes\$Id\theme.css"
Write-Host "  预览生成：powershell -NoProfile -ExecutionPolicy Bypass -File tools\build.ps1 -Theme $Id -NoPause$(if ($Test) { ' -IncludeTest' })"
