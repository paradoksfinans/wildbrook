# Builds the page in docs/ (GitHub Pages) from the last Web export in .wasdengine/web and the files in web/.
$root = Split-Path $PSScriptRoot
$from = Join-Path $root '.wasdengine\web'
$to = Join-Path $root 'docs'
$build = Get-Date -Format 'yyyyMMddHHmm'
$exe = "wildbrook-$build"
$utf = New-Object Text.UTF8Encoding $false
New-Item -ItemType Directory -Force $to | Out-Null
Get-ChildItem $to -File -Filter 'wildbrook-*' | Remove-Item
foreach ($end in 'js', 'wasm', 'pck', 'audio.worklet.js', 'audio.position.worklet.js') { Copy-Item "$from\index.$end" "$to\$exe.$end" }
foreach ($f in 'icon-180.png', 'icon-512.png', 'bild.jpg', 'manifest.webmanifest') { Copy-Item "$PSScriptRoot\$f" "$to\$f" }
$config = [regex]::Match([IO.File]::ReadAllText("$from\index.html"), 'const GODOT_CONFIG = (\{.*\});').Groups[1].Value
if (-not $config) { throw 'No config in the exported page.' }
$config = $config.Replace('"executable":"index"', "`"executable`":`"$exe`"").Replace('"index.pck"', "`"$exe.pck`"").Replace('"index.wasm"', "`"$exe.wasm`"")
foreach ($f in 'index.html', 'sw.js') {
	$text = [IO.File]::ReadAllText("$PSScriptRoot\$f").Replace('@CONFIG@', $config).Replace('@EXE@', $exe).Replace('@BUILD@', $build)
	[IO.File]::WriteAllText("$to\$f", $text, $utf)
}
foreach ($f in '.nojekyll', '.gdignore') { [IO.File]::WriteAllText("$to\$f", '') }
"$exe in docs/"