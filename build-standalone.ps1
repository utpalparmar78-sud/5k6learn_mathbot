# Builds frontend/standalone.html: one file with all CSS, JS and fonts inlined.
# Useful when a host can serve only a single HTML file.
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$frontend = Join-Path $root 'frontend'
$utf8 = New-Object System.Text.UTF8Encoding($false)

$html = [System.IO.File]::ReadAllText((Join-Path $frontend 'index.html'), [System.Text.Encoding]::UTF8)

# ---- CSS + fonts ----
$cssFiles = @('fonts.css', 'base.css', 'palettes.css', 'layout.css', 'components.css')
$cssAll = New-Object System.Text.StringBuilder
foreach ($f in $cssFiles) {
    $css = [System.IO.File]::ReadAllText((Join-Path $frontend (Join-Path 'css' $f)), [System.Text.Encoding]::UTF8)
    if ($css -match '</style') { throw "Cannot inline CSS containing </style: $f" }
    if ($f -eq 'fonts.css') {
        foreach ($font in @('bricolage-grotesque-1.woff2', 'instrument-sans-2.woff2', 'jetbrains-mono-3.woff2', 'jetbrains-mono-4.woff2')) {
            $bytes = [System.IO.File]::ReadAllBytes((Join-Path $frontend (Join-Path 'fonts' $font)))
            $b64 = [Convert]::ToBase64String($bytes)
            $css = $css.Replace('../fonts/' + $font, 'data:font/woff2;base64,' + $b64)
        }
    }
    [void]$cssAll.Append("/* ---- css/$f ---- */`n")
    [void]$cssAll.Append($css)
    [void]$cssAll.Append("`n")
}

$linkBlock = '<link rel="stylesheet" href="css/fonts.css">' + "`n" +
             '<link rel="stylesheet" href="css/base.css">' + "`n" +
             '<link rel="stylesheet" href="css/palettes.css">' + "`n" +
             '<link rel="stylesheet" href="css/layout.css">' + "`n" +
             '<link rel="stylesheet" href="css/components.css">'

if (-not $html.Contains($linkBlock)) { throw 'CSS link block not found in index.html' }
$html = $html.Replace($linkBlock, "<style>`n" + $cssAll.ToString() + '</style>')

# ---- JavaScript ----
$jsFiles = @('js/vendor/math.js', 'js/api.js', 'js/config.js', 'js/engine.js',
             'js/graph.js', 'js/history.js', 'js/ui.js', 'js/app.js')
$jsAll = New-Object System.Text.StringBuilder
foreach ($f in $jsFiles) {
    $js = [System.IO.File]::ReadAllText((Join-Path $frontend $f), [System.Text.Encoding]::UTF8)
    if ($js -match '</script') { throw "Cannot inline JS containing </script: $f" }
    [void]$jsAll.Append("/* ---- $f ---- */`n")
    [void]$jsAll.Append($js)
    [void]$jsAll.Append("`n")
}

$scriptBlock = '<script src="js/vendor/math.js"></script>' + "`n" +
               '<script src="js/api.js"></script>' + "`n" +
               '<script src="js/config.js"></script>' + "`n" +
               '<script src="js/engine.js"></script>' + "`n" +
               '<script src="js/graph.js"></script>' + "`n" +
               '<script src="js/history.js"></script>' + "`n" +
               '<script src="js/ui.js"></script>' + "`n" +
               '<script src="js/app.js"></script>'

if (-not $html.Contains($scriptBlock)) { throw 'Script tag block not found in index.html' }
$html = $html.Replace($scriptBlock, "<script>`n" + $jsAll.ToString() + '</script>')

$out = Join-Path $frontend 'standalone.html'
[System.IO.File]::WriteAllText($out, $html, $utf8)
"Wrote $out ($(([System.IO.File]::ReadAllBytes($out)).Length) bytes)"
