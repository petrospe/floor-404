param(
    [ValidatePattern('^\d+\.\d+\.\d+$')][string]$Version = '0.6.2',
    [string]$Godot = 'C:\Gamedev\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe',
    [string]$Compiler = "$env:LOCALAPPDATA\Programs\Inno Setup 7\ISCC.exe"
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$src = "$root\godot_project"
$stage = "$root\.cache\windows\build-$([guid]::NewGuid().ToString('N'))"
$project = "$stage\project"
$payload = "$stage\payload"
$out = "$root\releases\v$Version"
$templates = "$env:APPDATA\Godot\export_templates\4.7.2.stable"
foreach ($path in @($Godot,$Compiler,"$templates\windows_release_x86_64.exe")) {
    if (!(Test-Path -LiteralPath $path)) { throw "Missing $path" }
}
if ((& $Godot --version) -notlike '4.7.2.stable*') { throw 'Expected Godot 4.7.2 stable' }
New-Item -ItemType Directory -Force $project,$payload,$out | Out-Null
Write-Host "Staging $stage"
foreach ($item in 'audio','models','scripts','scenes','project.godot','export_presets.cfg') {
    Copy-Item -LiteralPath "$src\$item" -Destination $project -Recurse
}
$settings = [IO.File]::ReadAllText("$project\project.godot").Replace('enabled=PackedStringArray("res://addons/blendkit/plugin.cfg")','enabled=PackedStringArray()')
[IO.File]::WriteAllText("$project\project.godot",$settings.Replace('config/name="Floor 404"',('config/name="Floor 404"' + [Environment]::NewLine + 'config/version="' + $Version + '"')))
[IO.File]::WriteAllText("$project\icon.svg",'<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256"><rect width="256" height="256" rx="34" fill="#14171b"/><path d="M32 46H224M32 208H224" stroke="#dac69d" stroke-width="8"/><path d="M60 78L30 146H85M70 111V174M106 82H149V174H106ZM201 78L171 146H226M211 111V174" fill="none" stroke="#f4e3bf" stroke-width="13"/></svg>')
function Invoke-EngineStep([string]$Name,[string[]]$Options) {
    $log = "$stage\$Name.log"
    & $Godot --headless --path $project --log-file $log @Options *> "$stage\$Name.console"
    if ($LASTEXITCODE -ne 0 -or (Select-String -Path $log -Pattern '^(SCRIPT )?ERROR:(?! Failed to read the root certificate store)')) {
        Get-Content "$stage\$Name.console" -Tail 16
        throw "Failed $Name. Inspect $log"
    }
}
Invoke-EngineStep 'import' @('--import')
Invoke-EngineStep 'metadata' @('--script',"$PSScriptRoot\metadata.gd",'--',$payload)
Invoke-EngineStep 'export' @('--export-release','Windows Desktop',"$payload\Floor404.exe")
foreach ($name in 'Floor404.exe','Floor404.pck','Floor404.ico','Godot-Licenses.txt') {
    if (!(Test-Path -LiteralPath "$payload\$name")) { throw "Missing $name" }
}
Copy-Item "$src\audio\*.license.txt" $payload
Copy-Item "$root\LICENSE" "$payload\LICENSE.txt"
[IO.File]::WriteAllLines("$payload\Compatibility.cmd",@('@echo off','start "" /D "%~dp0" "%~dp0Floor404.exe" --rendering-method gl_compatibility --rendering-driver opengl3'))
[IO.File]::WriteAllLines("$payload\README.txt",@(
    "Floor 404  v$Version  |  Private Windows x64 playtest",
    'Extract the entire ZIP before starting Floor404.exe. Keep all files together.',
    'For OpenGL 3.3 run Compatibility.cmd or the Compatibility Start menu shortcut.',
    'Choose High (default), Medium or Low under Graphics. Press Esc during play to return to the menu or cancel.',
    'Move with WASD, look with the mouse, use E to interact.',
    'Starts fullscreen. Press F11 or Alt+Enter to switch between fullscreen and windowed mode.',
    'Saves are shared with other builds under %APPDATA%\Godot\app_userdata\Floor 404.',
    'Use Continue to keep progress. New Game replaces progress.',
    'Uninstalling leaves saves in place. Do not redistribute this test build.'
))
[IO.File]::WriteAllLines("$payload\CHANGELOG.txt",@("v$Version",
    'Choose High, Medium or Low graphics in the title menu. Your choice is saved separately from progress.',
    'Press Esc during play for Exit to Menu or Cancel. Use Quit on the title screen to close the game.',
    'Updated corridor lighting, dynamic shadows and ceiling lights to reduce light leaks and square shadows.',
    'Improved CRT displays, server racks, wall corners, windows, door trim and elevator interiors.',
    'Updated restrooms, stocked shelves, fire extinguishers and wall-mounted electrical boxes.',
    'Fixed the floating Floor 4 cabinet note and the wall above the Floor 5 stair door.',
    'The S5 door now starts closed on return and can be reopened after unlocking.',
    'Playable floors 3 through 6. S5 stairs, auxiliary startup and lighting transfer.','Floor 7 is not available in this build.'))
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = "$stage\Floor404_Portable_v$Version.zip"
[IO.Compression.ZipFile]::CreateFromDirectory($payload,$zip,[IO.Compression.CompressionLevel]::Fastest,$false)
& $Compiler '--quiet' "--define=GameVersion=$Version" "--define=Payload=$payload" "--output-dir=$stage" "$PSScriptRoot\Floor404.iss"
if ($LASTEXITCODE -ne 0) { throw 'Installer compile failed' }
$hashes = foreach ($file in @($zip,"$stage\Floor404_Setup_v$Version.exe","$payload\README.txt","$payload\CHANGELOG.txt")) {
    Copy-Item -LiteralPath $file -Destination $out -Force
    $digest = Get-FileHash -LiteralPath $file
    "$($digest.Hash)  $([IO.Path]::GetFileName($file))"
}
$hashes | Set-Content "$out\SHA256SUMS.txt" -Encoding ASCII
Write-Host "Release $out"
