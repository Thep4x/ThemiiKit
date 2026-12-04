# =====================================================================
#  打包分享压缩包 → dist\<Name>-<日期>.zip
#    powershell -File tools\pack.ps1
#    powershell -File tools\pack.ps1 -Themes choco-toffee-pixel,mint-pixel   # 只打包指定主题
#  · 先跑完整校验，有 ERROR 拒绝打包
#  · 只带上：入口 bat、使用说明、build.ps1 + lib、所选主题、被引用的字体
#  · 排除：测试主题、未引用字体、output\、dist\、.agents\、作者工具
#  · 打包后再次扫描压缩包内文本的隐私信息，并用 / 作为路径分隔符（mac 解压不乱）
# =====================================================================
[CmdletBinding()]
param(
    [string[]]$Themes,
    [string]$Name = 'ThemiiKit-银河烤制站',
    [string]$OutDir
)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
. "$PSScriptRoot\lib\common.ps1"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

if (-not $OutDir) { $OutDir = Join-Path $script:KitRoot 'dist' }

# ---- 1. 校验
$issues = Test-Kit
$errs = @($issues | Where-Object { $_.Level -eq 'ERROR' })
if ($issues.Count) { Write-Issues $issues }
if ($errs.Count) { Write-Host "存在 $($errs.Count) 个 ERROR，已取消打包。" -ForegroundColor Red; exit 1 }

# ---- 2. 选主题与字体
$all = Get-AllThemes
if ($Themes) {
    $Themes = @($Themes | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $picked = @()
    foreach ($id in $Themes) {
        $t = $all | Where-Object { $_.id -eq $id }
        if (-not $t) { Write-Host "找不到主题（或为测试主题）：$id" -ForegroundColor Red; exit 1 }
        $picked += $t
    }
} else { $picked = $all }
if ($picked.Count -eq 0) { Write-Host '没有可打包的主题。' -ForegroundColor Red; exit 1 }

$fonts = Get-AllFonts
$fontIds = @($picked | ForEach-Object { @(Get-Prop $_ 'fonts' @()) } | ForEach-Object { $_.font } | Sort-Object -Unique)

$files = New-Object System.Collections.Generic.List[string]
foreach ($rel in '安装主题.bat', '使用说明.txt', 'tools\build.ps1', 'tools\lib\common.ps1') { $files.Add((Join-Path $script:KitRoot $rel)) }
foreach ($t in $picked) { $files.Add($t.ManifestPath); $files.Add($t.CssPath) }
foreach ($fid in $fontIds) { Get-ChildItem -LiteralPath $fonts[$fid].Dir -File | ForEach-Object { $files.Add($_.FullName) } }
foreach ($f in $files) { if (-not (Test-Path -LiteralPath $f)) { Write-Host "缺少文件：$(Get-RelPath $f)" -ForegroundColor Red; exit 1 } }

# ---- 3. 写 zip
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$zipPath = Join-Path $OutDir ("{0}-{1}.zip" -f $Name, (Get-Date -Format 'yyyyMMdd'))
if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
$zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($f in $files) {
        $entry = $Name + '/' + ((Get-RelPath $f) -replace '\\', '/')
        $null = [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f, $entry, [System.IO.Compression.CompressionLevel]::Optimal)
    }
} finally { $zip.Dispose() }

# ---- 4. 复检压缩包
$leaks = @()
$zip = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
try {
    foreach ($e in $zip.Entries) {
        if ($e.FullName -match '\.(txt|css|json|ps1|bat|md)$') {
            $sr = New-Object System.IO.StreamReader($e.Open(), $script:Utf8NoBom)
            try { $text = $sr.ReadToEnd() } finally { $sr.Dispose() }
            # common.ps1 自身包含隐私匹配规则，跳过
            if ($e.FullName -like '*/tools/lib/common.ps1') { continue }
            foreach ($l in (Find-PrivacyLeaks $text)) { $leaks += "$($e.FullName): $l" }
        }
    }
    $count = $zip.Entries.Count
} finally { $zip.Dispose() }
if ($leaks.Count) {
    Remove-Item -LiteralPath $zipPath -Force
    Write-Host '[错误] 压缩包内发现隐私信息，已删除压缩包：' -ForegroundColor Red
    $leaks | ForEach-Object { Write-Host "   $_" -ForegroundColor Red }
    exit 1
}

$size = [math]::Round((Get-Item -LiteralPath $zipPath).Length / 1MB, 2)
Write-Host ''
Write-Host "[完成] $(Get-RelPath $zipPath)  （$count 个文件，$size MB）" -ForegroundColor Green
Write-Host ('  主题：' + (($picked | ForEach-Object { $_.name }) -join '、'))
Write-Host ('  字体：' + $(if ($fontIds.Count -gt 0) { $fontIds -join '、' } else { '无（系统自带字体）' }))
exit 0
