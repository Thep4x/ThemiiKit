# =====================================================================
#  校验所有主题与字体：清单字段、字体引用、授权文件、CSS 括号、隐私路径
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
$themes = Get-AllThemes -IncludeTest:$IncludeTest
$fonts  = Get-AllFonts

Write-Host ("主题 {0} 个，字体 {1} 个" -f $themes.Count, $fonts.Count)
foreach ($t in $themes) {
    $fl = (@(Get-Prop $t 'fonts' @()) | ForEach-Object { "$($_.family)=$($_.font)" }) -join ', '
    if (-not $fl) { $fl = '系统自带字体' }
    $tag = if (Get-Prop $t 'test' $false) { ' [test]' } else { '' }
    Write-Host ("  - {0}  v{1}{2}  [{3}]" -f $t.id, $t.version, $tag, $fl)
}

# 实际试生成一次（两种模式），确保构建链路无异常
foreach ($t in $themes) {
    foreach ($m in 'asset', 'local') {
        try { $null = Build-ThemeCss $t $fonts $m }
        catch { $issues += New-Issue 'ERROR' "themes/$($t.FolderName)" "生成失败（$m）：$($_.Exception.Message)" }
    }
}

# 未被任何主题引用的字体（含测试主题）
$used = @{}
foreach ($t in (Get-AllThemes -IncludeTest)) { foreach ($e in @(Get-Prop $t 'fonts' @())) { $used[$e.font] = $true } }
foreach ($id in $fonts.Keys) { if (-not $used.ContainsKey($id)) { $issues += New-Issue 'WARN' "fonts/$id" '未被任何主题使用（打包时会自动排除）' } }

Write-Host ''
if ($issues.Count -eq 0) { Write-Host '校验通过：0 个问题。' -ForegroundColor Green; exit 0 }
Write-Issues $issues
$err = @($issues | Where-Object { $_.Level -eq 'ERROR' }).Count
$warn = $issues.Count - $err
Write-Host ''
Write-Host ("ERROR {0} 个，WARN {1} 个" -f $err, $warn) -ForegroundColor $(if ($err) { 'Red' } else { 'Yellow' })
if ($err -gt 0) { exit 1 } else { exit 0 }
