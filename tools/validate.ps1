# =====================================================================
#  校验所有主题与字体：清单字段、字体引用、授权文件、CSS 括号、隐私路径、GBK 兼容
#    powershell -File tools\validate.ps1            # 不含测试主题
#    powershell -File tools\validate.ps1 -IncludeTest
#  有 ERROR 时退出码为 1。
# =====================================================================
[CmdletBinding()]
param([switch]$IncludeTest)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
. "$PSScriptRoot\lib\common.ps1"

$issues = Test-Kit -IncludeTest:$IncludeTest

# 容错读取有效清单用于展示与试构建（坏 JSON 已由 Test-Kit 记录为 ERROR，不在此处崩栈）
$fonts = @{}
foreach ($dir in @(Get-ChildItem -LiteralPath $script:FontsDir -Directory -ErrorAction SilentlyContinue)) {
    $m = Join-Path $dir.FullName 'font.json'
    if (-not (Test-Path -LiteralPath $m)) { continue }
    try {
        $f = Read-JsonFile $m
        $f | Add-Member -NotePropertyName Dir          -NotePropertyValue $dir.FullName -Force
        $f | Add-Member -NotePropertyName FolderName   -NotePropertyValue $dir.Name -Force
        $f | Add-Member -NotePropertyName ManifestPath -NotePropertyValue $m -Force
        $file = Get-Prop $f 'file' ''
        $f | Add-Member -NotePropertyName FilePath     -NotePropertyValue $(if ($file) { Join-Path $dir.FullName $file } else { $null }) -Force
        $fonts[(Get-Prop $f 'id' $dir.Name)] = $f
    } catch {}
}

$themes = @()
foreach ($dir in @(Get-ChildItem -LiteralPath $script:ThemesDir -Directory -ErrorAction SilentlyContinue)) {
    $m = Join-Path $dir.FullName 'theme.json'
    if (-not (Test-Path -LiteralPath $m)) { continue }
    try {
        $t = Read-JsonFile $m
        $t | Add-Member -NotePropertyName Dir          -NotePropertyValue $dir.FullName -Force
        $t | Add-Member -NotePropertyName FolderName   -NotePropertyValue $dir.Name -Force
        $t | Add-Member -NotePropertyName ManifestPath -NotePropertyValue $m -Force
        $t | Add-Member -NotePropertyName CssPath      -NotePropertyValue (Join-Path $dir.FullName 'theme.css') -Force
        if ((Get-Prop $t 'test' $false) -and -not $IncludeTest) { continue }
        $themes += $t
    } catch {}
}
$themes = @($themes | Sort-Object @{ e = { Get-ThemeOrder $_ } }, @{ e = { Get-Prop $_ 'id' $_.FolderName } })

Write-Host ("主题 {0} 个，字体 {1} 个" -f $themes.Count, $fonts.Count)
foreach ($t in $themes) {
    $fl = (@(Get-Prop $t 'fonts' @()) | ForEach-Object { "$($_.family)=$($_.font)" }) -join ', '
    if (-not $fl) { $fl = '系统自带字体' }
    $tag = if (Get-Prop $t 'test' $false) { ' [test]' } else { '' }
    $ord = Get-ThemeOrder $t
    $ordStr = if ($ord -eq [int]::MaxValue) { 'auto' } else { "$ord" }
    Write-Host ("  - {0}  v{1}{2}  (order={3})  [{4}]" -f (Get-Prop $t 'id' $t.FolderName), (Get-Prop $t 'version' '?'), $tag, $ordStr, $fl)
}

# 实际试生成一次（两种模式），确保构建链路无异常
foreach ($t in $themes) {
    if (-not (Test-Path -LiteralPath $t.CssPath)) { continue }
    foreach ($m in 'asset', 'local') {
        try { $null = Build-ThemeCss $t $fonts $m }
        catch { $issues += New-Issue 'ERROR' "themes/$($t.FolderName)" "生成失败（$m）：$($_.Exception.Message)" }
    }
}

# 未被任何主题引用的字体（含测试主题）
$used = @{}
foreach ($dir in @(Get-ChildItem -LiteralPath $script:ThemesDir -Directory -ErrorAction SilentlyContinue)) {
    $m = Join-Path $dir.FullName 'theme.json'
    if (-not (Test-Path -LiteralPath $m)) { continue }
    try {
        $th = Read-JsonFile $m
        foreach ($e in @(Get-Prop $th 'fonts' @())) { if ($e.font) { $used[$e.font] = $true } }
    } catch {}
}
foreach ($id in $fonts.Keys) { if (-not $used.ContainsKey($id)) { $issues += New-Issue 'WARN' "fonts/$id" '未被任何主题使用（打包时会自动排除）' } }

Write-Host ''
if ($issues.Count -eq 0) { Write-Host '校验通过：0 个问题。' -ForegroundColor Green; exit 0 }
Write-Issues $issues
$err = @($issues | Where-Object { $_.Level -eq 'ERROR' }).Count
$warn = $issues.Count - $err
Write-Host ''
Write-Host ("ERROR {0} 个，WARN {1} 个" -f $err, $warn) -ForegroundColor $(if ($err) { 'Red' } else { 'Yellow' })
if ($err -gt 0) { exit 1 } else { exit 0 }
