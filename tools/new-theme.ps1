# =====================================================================
#  新建主题骨架 themes\<id>\（theme.json + theme.css）
#    从模板：powershell -File tools\new-theme.ps1 -Id mint-pixel -Name "薄荷像素" -BodyFont zlabs-pixel-12px -TitleFont poxiao-pixel
#    复制已有主题再改：powershell -File tools\new-theme.ps1 -Id choco-dark -Name "黑巧夜间" -From choco-toffee-pixel
#    可选：-Description "..."  -Accent "#rrggbb"  -Test（标记为测试主题，不进菜单/压缩包）
# =====================================================================
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Id,
    [Parameter(Mandatory)][string]$Name,
    [string]$From,
    [string]$BodyFont,
    [string]$TitleFont,
    [string]$Description = '',
    [string]$Accent = '#888888',
    [switch]$Test
)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
. "$PSScriptRoot\lib\common.ps1"

if ($Id -notmatch $script:IdPattern) { throw "id「$Id」不合法：只能用小写字母、数字、连字符（2~48 位）" }
$dest = Join-Path $script:ThemesDir $Id
if (Test-Path -LiteralPath $dest) { throw "主题目录已存在：themes\$Id" }
if ($Accent -notmatch '^#[0-9a-fA-F]{6}$') { throw 'Accent 必须为 #RRGGBB' }

$fonts = Get-AllFonts

if ($From) {
    $base = Find-Theme $From -IncludeTest
    if ($null -eq $base) { throw "找不到要复制的主题：$From" }
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Copy-Item -LiteralPath $base.CssPath -Destination (Join-Path $dest 'theme.css')
    $json = [ordered]@{
        id          = $Id
        name        = $Name
        version     = '0.1.0'
        description = $(if ($Description) { $Description } else { Get-Prop $base 'description' '' })
        tags        = Get-Prop $base 'tags' ''
        accentColor = $(if ($PSBoundParameters.ContainsKey('Accent')) { $Accent } else { Get-Prop $base 'accentColor' $Accent })
        order       = 100
        test        = [bool]$Test
        fonts       = @(Get-Prop $base 'fonts' @())
    }
} else {
    if (-not $BodyFont) { $BodyFont = @($fonts.Keys | Sort-Object)[0] }
    if (-not $TitleFont) { $TitleFont = $BodyFont }
    foreach ($f in $BodyFont, $TitleFont) { if (-not $fonts.ContainsKey($f)) { throw "字体不存在：$f（可用：$((@($fonts.Keys) | Sort-Object) -join ', ')）" } }

    # family 别名：id 转 PascalCase，避免不同主题之间同名冲突
    $pascal = (($Id -split '-') | ForEach-Object { if ($_) { $_.Substring(0, 1).ToUpperInvariant() + $_.Substring(1) } }) -join ''
    $bodyFamily = "${pascal}Body"
    $titleFamily = "${pascal}Title"

    $tpl = Read-TextUtf8 (Join-Path $PSScriptRoot 'templates\theme.css')
    $css = $tpl.Replace('{{THEME_NAME}}', $Name).Replace('{{THEME_ID}}', $Id).Replace('{{ACCENT}}', $Accent).
                Replace('{{BODY_FAMILY}}', $bodyFamily).Replace('{{TITLE_FAMILY}}', $titleFamily).
                Replace('{{BODY_FONT_NAME}}', $fonts[$BodyFont].name).Replace('{{TITLE_FONT_NAME}}', $fonts[$TitleFont].name)
    Write-TextUtf8 (Join-Path $dest 'theme.css') $css
    $json = [ordered]@{
        id          = $Id
        name        = $Name
        version     = '0.1.0'
        description = $Description
        tags        = ''
        accentColor = $Accent
        order       = 100
        test        = [bool]$Test
        fonts       = @(
            [ordered]@{ family = $bodyFamily; font = $BodyFont },
            [ordered]@{ family = $titleFamily; font = $TitleFont }
        )
    }
}
Write-TextUtf8 (Join-Path $dest 'theme.json') (($json | ConvertTo-Json -Depth 5) + "`n")

Write-Host "[完成] 已创建 themes\$Id" -ForegroundColor Green
Write-Host "  编辑样式：themes\$Id\theme.css"
Write-Host "  预览生成：powershell -File tools\build.ps1 -Theme $Id -NoPause$(if ($Test) { ' -IncludeTest' })"
