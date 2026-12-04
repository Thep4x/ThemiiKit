# =====================================================================
#  导入字体到 fonts\<id>\，自动读取字体内部名称生成 font.json（localNames）
#    powershell -File tools\add-font.ps1 -Path D:\下载\MyFont.ttf -License D:\下载\OFL.txt
#    可选：-Id my-font  -Name "显示名"  -Source https://...  -LicenseType OFL-1.1  -Force
# =====================================================================
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Path,
    [string]$License,
    [string]$Id,
    [string]$Name,
    [string]$Source = '',
    [string]$LicenseType = '',
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
. "$PSScriptRoot\lib\common.ps1"

if (-not (Test-Path -LiteralPath $Path)) { throw "字体文件不存在：$Path" }
$src = (Resolve-Path -LiteralPath $Path).ProviderPath
$fmt = Get-FontFormat $src
if (-not $fmt) { throw '仅支持 .ttf / .otf / .woff / .woff2' }

if (-not $Id) {
    $Id = ([System.IO.Path]::GetFileNameWithoutExtension($src).ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
}
if ($Id -notmatch $script:IdPattern) { throw "id「$Id」不合法：只能用小写字母、数字、连字符（2~48 位），请用 -Id 指定" }

$dest = Join-Path $script:FontsDir $Id
if ((Test-Path -LiteralPath (Join-Path $dest 'font.json')) -and -not $Force) { throw "字体 $Id 已存在，如需覆盖请加 -Force" }
New-Item -ItemType Directory -Force -Path $dest | Out-Null

$fileName = [System.IO.Path]::GetFileName($src)
Copy-Item -LiteralPath $src -Destination (Join-Path $dest $fileName) -Force

$licName = ''
if ($License) {
    if (-not (Test-Path -LiteralPath $License)) { throw "授权文件不存在：$License" }
    $licName = [System.IO.Path]::GetFileName($License)
    Copy-Item -LiteralPath $License -Destination (Join-Path $dest $licName) -Force
}

# ---- 读取 name 表：完整名(4) → PostScript 名(6) → 家族名(16/1)，去重
$localNames = New-Object System.Collections.Generic.List[string]
$copyright = ''
if ($fmt -in 'truetype', 'opentype') {
    $names = Read-SfntNames $src
    $rank = { param($n) if ($n.Lang -eq 0x0409 -or $n.Platform -eq 1) { 0 } else { 1 } }   # 英文优先
    foreach ($nid in 4, 6, 16, 1) {
        foreach ($n in ($names | Where-Object { $_.NameId -eq $nid } | Sort-Object { & $rank $_ })) {
            $v = $n.Value.Trim([char]0).Trim()
            if ($v -and $v -notmatch '^[?\s_]+$' -and -not $localNames.Contains($v)) { $localNames.Add($v) }
        }
    }
    if (-not $Name) {
        $zh = $names | Where-Object { $_.NameId -eq 1 -and $_.Lang -eq 0x0804 } | Select-Object -First 1
        $en = $names | Where-Object { $_.NameId -eq 1 } | Select-Object -First 1
        $Name = if ($zh) { $zh.Value } elseif ($en) { $en.Value } else { $Id }
    }
    $c = $names | Where-Object { $_.NameId -eq 0 -and ($_.Lang -eq 0x0409 -or $_.Platform -eq 1) } | Select-Object -First 1
    if ($c) { $copyright = $c.Value }
    if (-not $LicenseType) {
        $l = $names | Where-Object { $_.NameId -eq 13 } | Select-Object -First 1
        if ($l -and $l.Value -match 'Open Font License') { $LicenseType = 'OFL-1.1' }
    }
} else {
    Write-Host '[提示] WOFF/WOFF2 无法自动读取内部名称，请手动在 font.json 的 localNames 中填写。' -ForegroundColor Yellow
}
if (-not $Name) { $Name = $Id }

$manifest = [ordered]@{
    id          = $Id
    name        = $Name
    file        = $fileName
    license     = $licName
    licenseType = $LicenseType
    source      = $Source
    localNames  = @($localNames)
}
Write-TextUtf8 (Join-Path $dest 'font.json') (($manifest | ConvertTo-Json -Depth 5) + "`n")

Write-Host "[完成] 已导入字体 fonts\$Id" -ForegroundColor Green
Write-Host "  显示名：$Name"
Write-Host "  localNames：$($localNames -join ' | ')"
if ($copyright) { Write-Host "  版权：$copyright" -ForegroundColor DarkGray }
if (-not $licName) { Write-Host '[警告] 未提供授权文件，validate / pack 会报错。请补充 -License 或手动放入并填写 font.json 的 license。' -ForegroundColor Yellow }
Write-Host ''
Write-Host "在主题 theme.json 的 fonts 中引用：{ `"family`": `"你的别名`", `"font`": `"$Id`" }" -ForegroundColor Cyan
