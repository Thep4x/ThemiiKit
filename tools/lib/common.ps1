# =====================================================================
#  ThemeKit 公共函数库（被 tools\*.ps1 点引用：. "$PSScriptRoot\lib\common.ps1"）
#  兼容 Windows PowerShell 5.1；所有文本读写统一 UTF-8（无 BOM）。
# =====================================================================

$script:KitRoot   = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).ProviderPath
$script:ThemesDir = Join-Path $script:KitRoot 'themes'
$script:FontsDir  = Join-Path $script:KitRoot 'fonts'
$script:OutputDir = Join-Path $script:KitRoot 'output'
$script:Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$script:IdPattern = '^[a-z0-9][a-z0-9-]{1,47}$'

# 打包前 / 校验时禁止出现在源文件中的隐私特征（本机绝对路径、已生成的 asset URL）
$script:PrivacyPatterns = @(
    '(?i)[A-Z]:[/\\]Users[/\\]',
    '(?i)[A-Z]%3A(?:%5C|%2F)',
    '(?i)/Users/[^/\s"]+/',
    '(?i)asset\.localhost/[A-Z]'
)

# ---------------------------------------------------------------- 基础 IO
function Read-TextUtf8([string]$Path) {
    return [System.IO.File]::ReadAllText($Path, $script:Utf8NoBom)
}

function Write-TextUtf8([string]$Path, [string]$Text) {
    $dir = Split-Path -Parent $Path
    if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    [System.IO.File]::WriteAllText($Path, $Text, $script:Utf8NoBom)
}

function Read-JsonFile([string]$Path) {
    try { return (Read-TextUtf8 $Path) | ConvertFrom-Json }
    catch { throw "JSON 解析失败：$Path —— $($_.Exception.Message)" }
}

function Get-Prop($Obj, [string]$Name, $Default = $null) {
    if ($null -ne $Obj -and $Obj.PSObject.Properties[$Name] -and $null -ne $Obj.$Name) { return $Obj.$Name }
    return $Default
}

function Get-RelPath([string]$Path) {
    if ($Path.StartsWith($script:KitRoot, [StringComparison]::OrdinalIgnoreCase)) {
        return $Path.Substring($script:KitRoot.Length).TrimStart('\', '/')
    }
    return $Path
}

# 安全解析主题 order：未填 / 空串 / 非整数一律兜底到末尾（[int]::MaxValue），确保自动补位在最后且永不崩溃
function Get-ThemeOrder($Theme) {
    if ($null -eq $Theme -or -not $Theme.PSObject.Properties['order'] -or $null -eq $Theme.order) { return [int]::MaxValue }
    $raw = [string]$Theme.order
    if ([string]::IsNullOrWhiteSpace($raw)) { return [int]::MaxValue }
    $n = 0
    if ([int]::TryParse($raw.Trim(), [ref]$n)) { return $n }
    return [int]::MaxValue
}

# 自动计算下一个顺延 order（已有主题最大 order + 10，向上对齐整十；用于 new-theme.ps1）
function Get-NextThemeOrder([switch]$IncludeTest) {
    $max = 0
    foreach ($t in (Get-AllThemes -IncludeTest:$IncludeTest)) {
        $ord = Get-ThemeOrder $t
        if ($ord -lt [int]::MaxValue -and $ord -gt $max) { $max = $ord }
    }
    if ($max -le 0) { return 10 }
    return ([int]([math]::Floor($max / 10) * 10) + 10)
}

# 检查文本是否 100% 可被 Windows GBK (CP936) 控制台编码，返回不兼容字符列表
function Find-NonGbkChars([string]$Text) {
    if (-not $Text) { return @() }
    $gbk = [System.Text.Encoding]::GetEncoding(936, [System.Text.EncoderExceptionFallback]::new(), [System.Text.DecoderExceptionFallback]::new())
    $bad = New-Object System.Collections.Generic.List[string]
    foreach ($ch in $Text.ToCharArray()) {
        try { [void]$gbk.GetBytes([string]$ch) }
        catch {
            $tag = ("'{0}'(U+{1:X4})" -f $ch, [int]$ch)
            if (-not $bad.Contains($tag)) { $bad.Add($tag) }
        }
    }
    return @($bad)
}

# ---------------------------------------------------------------- 字体 / 主题清单
function Get-FontFormat([string]$File) {
    switch ([System.IO.Path]::GetExtension($File).ToLowerInvariant()) {
        '.ttf'   { 'truetype' }
        '.otf'   { 'opentype' }
        '.woff2' { 'woff2' }
        '.woff'  { 'woff' }
        default  { $null }
    }
}

# 返回 @{ id = 字体对象 }；字体对象 = font.json 内容 + Dir / FilePath / LicensePath / ManifestPath
function Get-AllFonts {
    $map = @{}
    if (-not (Test-Path -LiteralPath $script:FontsDir)) { return $map }
    foreach ($dir in Get-ChildItem -LiteralPath $script:FontsDir -Directory) {
        $manifest = Join-Path $dir.FullName 'font.json'
        if (-not (Test-Path -LiteralPath $manifest)) { continue }
        $f = Read-JsonFile $manifest
        $f | Add-Member -NotePropertyName Dir          -NotePropertyValue $dir.FullName -Force
        $f | Add-Member -NotePropertyName FolderName   -NotePropertyValue $dir.Name -Force
        $f | Add-Member -NotePropertyName ManifestPath -NotePropertyValue $manifest -Force
        $file = Get-Prop $f 'file' ''
        $f | Add-Member -NotePropertyName FilePath     -NotePropertyValue $(if ($file) { Join-Path $dir.FullName $file } else { $null }) -Force
        $lic = Get-Prop $f 'license' ''
        $f | Add-Member -NotePropertyName LicensePath  -NotePropertyValue $(if ($lic) { Join-Path $dir.FullName $lic } else { $null }) -Force
        $id = Get-Prop $f 'id' $dir.Name
        $map[$id] = $f
    }
    return $map
}

# 返回按 order、id 排序的主题列表；未填 order 自动排在末尾；默认隐藏 test=true 的测试主题
function Get-AllThemes([switch]$IncludeTest) {
    $list = @()
    if (-not (Test-Path -LiteralPath $script:ThemesDir)) { return ,$list }
    foreach ($dir in Get-ChildItem -LiteralPath $script:ThemesDir -Directory) {
        $manifest = Join-Path $dir.FullName 'theme.json'
        if (-not (Test-Path -LiteralPath $manifest)) { continue }
        $t = Read-JsonFile $manifest
        $t | Add-Member -NotePropertyName Dir          -NotePropertyValue $dir.FullName -Force
        $t | Add-Member -NotePropertyName FolderName   -NotePropertyValue $dir.Name -Force
        $t | Add-Member -NotePropertyName ManifestPath -NotePropertyValue $manifest -Force
        $t | Add-Member -NotePropertyName CssPath      -NotePropertyValue (Join-Path $dir.FullName 'theme.css') -Force
        if ((Get-Prop $t 'test' $false) -and -not $IncludeTest) { continue }
        $list += $t
    }
    $sorted = @($list | Sort-Object @{ e = { Get-ThemeOrder $_ } }, @{ e = { Get-Prop $_ 'id' $_.FolderName } })
    return ,$sorted
}

function Find-Theme([string]$Id, [switch]$IncludeTest) {
    foreach ($t in (Get-AllThemes -IncludeTest:$IncludeTest)) {
        if ((Get-Prop $t 'id' $t.FolderName) -eq $Id) { return $t }
    }
    return $null
}

# ---------------------------------------------------------------- CSS 生成
function ConvertTo-CssString([string]$s) {
    return '"' + ($s -replace '\\', '\\' -replace '"', '\"') + '"'
}

function ConvertTo-AssetUrl([string]$AbsPath, [string]$Scheme) {
    return "${Scheme}://asset.localhost/" + [System.Uri]::EscapeDataString($AbsPath)
}

# 生成单个 @font-face 块
function New-SingleFontFaceBlock($Entry, $Font, [string]$AssetFilePath, [string]$UnicodeRange, [string]$Mode) {
    $srcs = @()
    foreach ($n in @(Get-Prop $Font 'localNames' @())) {
        if ($n) { $srcs += 'local(' + (ConvertTo-CssString $n) + ')' }
    }
    if ($Mode -eq 'asset' -and $AssetFilePath) {
        $abs = (Resolve-Path -LiteralPath $AssetFilePath).ProviderPath
        $fmt = Get-FontFormat $abs
        foreach ($scheme in 'http', 'https') {
            $srcs += 'url(' + (ConvertTo-CssString (ConvertTo-AssetUrl $abs $scheme)) + ') format("' + $fmt + '")'
        }
    }
    # 兜底：防止 local 模式下 localNames 为空时拼出非法的 src: ;
    if ($srcs.Count -eq 0) {
        $fallback = Get-Prop $Font 'name' (Get-Prop $Entry 'family' 'sans-serif')
        $srcs += 'local(' + (ConvertTo-CssString $fallback) + ')'
    }
    $lines = @('@font-face {')
    $lines += '  font-family: ' + (ConvertTo-CssString $Entry.family) + ';'
    $lines += '  src: ' + ($srcs -join (",`n       ")) + ';'
    $lines += '  font-weight: ' + (Get-Prop $Entry 'weight' '100 900') + ';'
    $lines += '  font-style: '  + (Get-Prop $Entry 'style' 'normal') + ';'
    $lines += '  font-display: ' + (Get-Prop $Entry 'display' 'swap') + ';'
    if ($UnicodeRange) { $lines += "  unicode-range: $UnicodeRange;" }
    $lines += '}'
    return ($lines -join "`n")
}

# Mode: asset = local() + 本机绝对路径（免装字体；若 font.json 含 subsets 则按 unicode-range 分片按需加载）；
#       local = 仅 local()（需已安装字体，CSS 可安全分享）
function New-FontFaceCss($Entry, $Font, [string]$Mode) {
    $entryRange = Get-Prop $Entry 'unicodeRange' ''
    $subsets = @(Get-Prop $Font 'subsets' @())
    if ($Mode -eq 'asset' -and -not $entryRange -and $subsets.Count -gt 0) {
        # CSS Fonts 4 规则：同名 @font-face 按声明逆序优先匹配。
        # 先声明生僻字兜底（不含 Emoji 区段），再逆序声明分片（使首屏核心分片 ui.woff2 排在最后 = 最高优先级）。
        $blocks = @()
        $fbRange = Get-Prop $Font 'fallbackUnicodeRange' ''
        if ($fbRange -and $Font.FilePath) {
            $blocks += New-SingleFontFaceBlock $Entry $Font $Font.FilePath $fbRange 'asset'
        }
        for ($i = $subsets.Count - 1; $i -ge 0; $i--) {
            $sub = $subsets[$i]
            $subFile = Get-Prop $sub 'file' ''
            if (-not $subFile) { continue }
            $subPath = Join-Path $Font.Dir $subFile
            $subRange = Get-Prop $sub 'unicodeRange' ''
            $blocks += New-SingleFontFaceBlock $Entry $Font $subPath $subRange 'asset'
        }
        if ($blocks.Count -gt 0) { return ($blocks -join "`n") }
    }
    return (New-SingleFontFaceBlock $Entry $Font $Font.FilePath $entryRange $Mode)
}

function Build-ThemeCss($Theme, $Fonts, [string]$Mode = 'asset') {
    $id = Get-Prop $Theme 'id' $Theme.FolderName
    $accent = Get-Prop $Theme 'accentColor' ''
    $fontEntries = @(Get-Prop $Theme 'fonts' @())
    $modeLabel = if ($fontEntries.Count -eq 0) { '系统自带' } elseif ($Mode -eq 'asset') { '免装字体' } else { '系统字体' }
    $header = @(
        '/* =====================================================================',
        "   ☆ ThemiiKit · 银河烤制站 | $(Get-Prop $Theme 'name' $id)   [$id]",
        "   [LR-烤炉报告] 已按「$modeLabel」模式新鲜烤制出炉～",
        "   如需改配方，请编辑 themes/$id/theme.css 后重新双击「安装主题.bat」。"
    )
    if ($accent) { $header += "   [LR-小贴士] 在「设置 → 主题设置」把主题色设为 $accent，流量折线图也会同步变色哦！" }
    $header += '   ===================================================================== */'

    $faces = @()
    foreach ($entry in $fontEntries) {
        $font = $Fonts[$entry.font]
        if ($null -eq $font) { throw "主题 $id 引用了不存在的字体：$($entry.font)" }
        $faces += New-FontFaceCss $entry $font $Mode
    }
    $body = (Read-TextUtf8 $Theme.CssPath).TrimStart()
    $bodyNoComments = [regex]::Replace($body, '/\*[\s\S]*?\*/', '')
    $parts = @($header -join "`n")
    if ($faces.Count -gt 0) {
        $parts += ($faces -join "`n")
    } elseif ($bodyNoComments -notmatch '(?im)^\s*@(keyframes|font-face|charset|import)\b') {
        # 剥离注释后再判定，避开注释里写到 @font-face 导致漏补兜底 @keyframes（防 Clash Verge @scope 包裹）
        $parts += '@keyframes themiikit-ready { from { opacity: 1; } to { opacity: 1; } }'
    }
    $parts += $body
    return ($parts -join "`n`n")
}

# ---------------------------------------------------------------- 字体名读取（TTF/OTF name 表）
function Read-SfntNames([string]$Path) {
    $b = [System.IO.File]::ReadAllBytes($Path)
    $u16 = { param($o) ([int]$b[$o] -shl 8) -bor [int]$b[$o + 1] }
    $u32 = { param($o) ([long]$b[$o] -shl 24) -bor ([long]$b[$o + 1] -shl 16) -bor ([long]$b[$o + 2] -shl 8) -bor [long]$b[$o + 3] }
    $tag0 = [System.Text.Encoding]::ASCII.GetString($b, 0, 4)
    if ($tag0 -eq 'ttcf') { throw '暂不支持 TTC 字体集合，请先拆分为单个 TTF。' }
    $numTables = & $u16 4
    $nameOff = -1
    for ($i = 0; $i -lt $numTables; $i++) {
        $o = 12 + $i * 16
        if ([System.Text.Encoding]::ASCII.GetString($b, $o, 4) -eq 'name') { $nameOff = & $u32 ($o + 8); break }
    }
    if ($nameOff -lt 0) { throw "未找到 name 表：$Path" }
    $count = & $u16 ($nameOff + 2)
    $store = $nameOff + (& $u16 ($nameOff + 4))
    $out = @()
    for ($i = 0; $i -lt $count; $i++) {
        $r = $nameOff + 6 + $i * 12
        $plat = & $u16 $r; $lang = & $u16 ($r + 4); $nid = & $u16 ($r + 6)
        $len = & $u16 ($r + 8); $off = & $u16 ($r + 10)
        if ($plat -eq 3 -or $plat -eq 0) { $val = [System.Text.Encoding]::BigEndianUnicode.GetString($b, $store + $off, $len) }
        elseif ($plat -eq 1) { $val = [System.Text.Encoding]::ASCII.GetString($b, $store + $off, $len) }
        else { continue }
        $out += [PSCustomObject]@{ Platform = $plat; Lang = $lang; NameId = $nid; Value = $val }
    }
    return $out
}

# ---------------------------------------------------------------- 校验
function New-Issue([string]$Level, [string]$Target, [string]$Message) {
    return [PSCustomObject]@{ Level = $Level; Target = $Target; Message = $Message }
}

function Test-CssBraces([string]$Css) {
    $s = [regex]::Replace($Css, '/\*[\s\S]*?\*/', '')
    $s = [regex]::Replace($s, '"(?:\\.|[^"\\])*"|''(?:\\.|[^''\\])*''', '""')
    $depth = 0
    foreach ($ch in $s.ToCharArray()) {
        if ($ch -eq '{') { $depth++ } elseif ($ch -eq '}') { $depth--; if ($depth -lt 0) { return $false } }
    }
    return ($depth -eq 0)
}

function Find-PrivacyLeaks([string]$Text) {
    $hits = @()
    foreach ($p in $script:PrivacyPatterns) {
        foreach ($m in [regex]::Matches($Text, $p)) { $hits += $m.Value }
    }
    return $hits
}

# 返回问题列表（Level = ERROR / WARN）；逐目录隔离异常，单个坏 JSON 不会阻断其余目录校验
function Test-Kit([switch]$IncludeTest) {
    $issues = @()
    $validColors = [Enum]::GetNames([ConsoleColor])

    # ---- fonts（逐目录解析，避免单个坏 JSON 吞掉所有检查）
    $fonts = @{}
    foreach ($dir in @(Get-ChildItem -LiteralPath $script:FontsDir -Directory -ErrorAction SilentlyContinue)) {
        $t = "fonts/$($dir.Name)"
        $manifest = Join-Path $dir.FullName 'font.json'
        if (-not (Test-Path -LiteralPath $manifest)) {
            $issues += New-Issue 'ERROR' $t '缺少 font.json（可用 tools\add-font.ps1 生成）'
            continue
        }
        try {
            $f = Read-JsonFile $manifest
        } catch {
            $issues += New-Issue 'ERROR' $t $_.Exception.Message
            continue
        }
        $f | Add-Member -NotePropertyName Dir          -NotePropertyValue $dir.FullName -Force
        $f | Add-Member -NotePropertyName FolderName   -NotePropertyValue $dir.Name -Force
        $f | Add-Member -NotePropertyName ManifestPath -NotePropertyValue $manifest -Force
        $file = Get-Prop $f 'file' ''
        $f | Add-Member -NotePropertyName FilePath     -NotePropertyValue $(if ($file) { Join-Path $dir.FullName $file } else { $null }) -Force
        $lic = Get-Prop $f 'license' ''
        $f | Add-Member -NotePropertyName LicensePath  -NotePropertyValue $(if ($lic) { Join-Path $dir.FullName $lic } else { $null }) -Force
        $id = Get-Prop $f 'id' ''
        if (-not $id) { $issues += New-Issue 'ERROR' $t 'font.json 缺少字段：id'; $id = $dir.Name }
        if ($id -ne $dir.Name) { $issues += New-Issue 'ERROR' $t "id「$id」必须与文件夹名一致" }
        if ($id -notmatch $script:IdPattern) { $issues += New-Issue 'ERROR' $t "id「$id」只能使用小写字母、数字和连字符" }
        if (-not $f.FilePath -or -not (Test-Path -LiteralPath $f.FilePath)) { $issues += New-Issue 'ERROR' $t "字体文件不存在：$(Get-Prop $f 'file' '(未填写)')" }
        elseif (-not (Get-FontFormat $f.FilePath)) { $issues += New-Issue 'ERROR' $t "不支持的字体格式：$($f.file)" }
        if (-not $f.LicensePath -or -not (Test-Path -LiteralPath $f.LicensePath)) { $issues += New-Issue 'ERROR' $t '缺少授权文件（分发字体必须附带 license）' }
        if (@(Get-Prop $f 'localNames' @()).Count -eq 0) { $issues += New-Issue 'WARN' $t 'localNames 为空，「已安装字体」模式将无法精确匹配' }
        foreach ($sub in @(Get-Prop $f 'subsets' @())) {
            $sf = Get-Prop $sub 'file' ''
            $sur = Get-Prop $sub 'unicodeRange' ''
            if (-not $sf) { $issues += New-Issue 'ERROR' $t 'subsets 每一项都需要 file'; continue }
            $sp = Join-Path $dir.FullName $sf
            if (-not (Test-Path -LiteralPath $sp)) { $issues += New-Issue 'ERROR' $t "字体分片不存在：$sf" }
            elseif (-not (Get-FontFormat $sp)) { $issues += New-Issue 'ERROR' $t "不支持的分片字体格式：$sf" }
            if (-not $sur) { $issues += New-Issue 'WARN' $t "字体分片缺少 unicodeRange：$sf" }
        }
        $fonts[$id] = $f
    }

    # ---- themes（逐目录解析）
    $seenNames = @{}
    foreach ($dir in @(Get-ChildItem -LiteralPath $script:ThemesDir -Directory -ErrorAction SilentlyContinue)) {
        $t = "themes/$($dir.Name)"
        $manifest = Join-Path $dir.FullName 'theme.json'
        if (-not (Test-Path -LiteralPath $manifest)) {
            $issues += New-Issue 'ERROR' $t '缺少 theme.json'
            continue
        }
        try {
            $th = Read-JsonFile $manifest
        } catch {
            $issues += New-Issue 'ERROR' $t $_.Exception.Message
            continue
        }
        $th | Add-Member -NotePropertyName Dir          -NotePropertyValue $dir.FullName -Force
        $th | Add-Member -NotePropertyName FolderName   -NotePropertyValue $dir.Name -Force
        $th | Add-Member -NotePropertyName ManifestPath -NotePropertyValue $manifest -Force
        $th | Add-Member -NotePropertyName CssPath      -NotePropertyValue (Join-Path $dir.FullName 'theme.css') -Force
        if ((Get-Prop $th 'test' $false) -and -not $IncludeTest) { continue }

        $id = Get-Prop $th 'id' ''
        foreach ($req in 'id', 'name', 'version', 'fonts') {
            if (-not $th.PSObject.Properties[$req] -or $null -eq $th.$req) { $issues += New-Issue 'ERROR' $t "theme.json 缺少字段：$req" }
        }
        if ($id -and $id -ne $th.FolderName) { $issues += New-Issue 'ERROR' $t "id「$id」必须与文件夹名一致" }
        if ($id -and $id -notmatch $script:IdPattern) { $issues += New-Issue 'ERROR' $t "id「$id」只能使用小写字母、数字和连字符" }
        $nm = Get-Prop $th 'name' ''
        if ($nm) { if ($seenNames.ContainsKey($nm)) { $issues += New-Issue 'WARN' $t "主题名称与 $($seenNames[$nm]) 重复" } else { $seenNames[$nm] = $t } }
        $accent = Get-Prop $th 'accentColor' ''
        if ($accent -and $accent -notmatch '^#[0-9a-fA-F]{6}$') { $issues += New-Issue 'WARN' $t "accentColor 应为 #RRGGBB：$accent" }

        # order 合法性（允许省略；若填写则应为整数）
        if ($th.PSObject.Properties['order'] -and $null -ne $th.order -and -not [string]::IsNullOrWhiteSpace([string]$th.order)) {
            $tmpOrd = 0
            if (-not [int]::TryParse(([string]$th.order).Trim(), [ref]$tmpOrd)) {
                $issues += New-Issue 'WARN' $t "order 应为整数（当前值：$($th.order)），否则将自动排到末尾"
            }
        }
        # 控制台配色名合法性
        foreach ($cf in 'menuColor', 'badgeColor') {
            $cv = Get-Prop $th $cf ''
            if ($cv -and $cv -notin $validColors) {
                $issues += New-Issue 'WARN' $t "$cf「$cv」不是合法的 ConsoleColor 名称（将回退默认色）"
            }
        }
        # 终端展示字段 GBK (CP936) 兼容性检查，防止旧版 Windows 控制台乱码/豆腐块
        foreach ($df in 'name', 'badge', 'description', 'tags') {
            $dv = [string](Get-Prop $th $df '')
            if ($dv) {
                $nonGbk = Find-NonGbkChars $dv
                if ($nonGbk.Count -gt 0) {
                    $issues += New-Issue 'WARN' $t "$df 含非 GBK 字符（旧版 Windows 终端可能乱码）：$($nonGbk -join ', ')"
                }
            }
        }

        $css = $null
        if (-not (Test-Path -LiteralPath $th.CssPath)) { $issues += New-Issue 'ERROR' $t '缺少 theme.css' }
        else {
            $css = Read-TextUtf8 $th.CssPath
            if (-not (Test-CssBraces $css)) { $issues += New-Issue 'ERROR' $t 'theme.css 花括号不配对（可能缺少 } 或注释未闭合）' }
            if ([regex]::Replace($css, '/\*[\s\S]*?\*/', '') -match '@font-face') { $issues += New-Issue 'WARN' $t 'theme.css 中包含 @font-face；字体应在 theme.json 的 fonts 中声明，由脚本生成' }
            foreach ($leak in (Find-PrivacyLeaks $css)) { $issues += New-Issue 'ERROR' $t "theme.css 含本机路径/隐私信息：$leak" }
        }
        $families = @{}
        foreach ($e in @(Get-Prop $th 'fonts' @())) {
            $fam = Get-Prop $e 'family' ''; $fid = Get-Prop $e 'font' ''
            if (-not $fam -or -not $fid) { $issues += New-Issue 'ERROR' $t 'fonts 每一项都需要 family 和 font'; continue }
            if ($families.ContainsKey($fam)) { $issues += New-Issue 'ERROR' $t "family 别名重复：$fam" }
            $families[$fam] = $true
            if (-not $fonts.ContainsKey($fid)) { $issues += New-Issue 'ERROR' $t "引用了不存在的字体：$fid（fonts/$fid/font.json）" }
            if ($css -and $css -notmatch ('[''"]' + [regex]::Escape($fam) + '[''"]')) { $issues += New-Issue 'WARN' $t "theme.css 中未使用 family 别名 `"$fam`"" }
        }
    }

    # ---- 其它 json 中的隐私
    foreach ($j in @(Get-ChildItem -LiteralPath $script:ThemesDir, $script:FontsDir -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -eq '.json' })) {
        foreach ($leak in (Find-PrivacyLeaks (Read-TextUtf8 $j.FullName))) { $issues += New-Issue 'ERROR' (Get-RelPath $j.FullName) "含本机路径/隐私信息：$leak" }
    }
    return ,$issues
}

function Write-Issues($Issues) {
    foreach ($i in $Issues) {
        $color = if ($i.Level -eq 'ERROR') { 'Red' } else { 'Yellow' }
        Write-Host ("[{0}] {1}: {2}" -f $i.Level, $i.Target, $i.Message) -ForegroundColor $color
    }
}
