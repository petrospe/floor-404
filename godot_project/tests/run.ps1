param([switch]$Capture, [string]$Godot = 'C:\Gamedev\Tools\Godot\Godot_v4.7.2-stable_win64.exe', [int]$TimeoutSeconds = 180, [switch]$CaptureSix)
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path "$PSScriptRoot\..").Path
$live = Join-Path $env:APPDATA 'Godot\app_userdata\Floor 404\savegame.json'
function Get-LiveDigest {
    if (Test-Path -LiteralPath $live) { return (Get-FileHash -LiteralPath $live).Hash }
    return 'absent'
}
$before = Get-LiveDigest
Write-Host "Live save before $before"
$id = 'f404-' + [guid]::NewGuid().ToString('N').Substring(0, 16)
$temp = (New-Item -ItemType Directory -Path (Join-Path ([IO.Path]::GetTempPath()) $id)).FullName
$start = New-Object Diagnostics.ProcessStartInfo
$start.FileName = $Godot
$start.WorkingDirectory = $project
$start.UseShellExecute = $false
$start.EnvironmentVariables['APPDATA'] = $temp
$start.EnvironmentVariables['F404_TEST'] = $temp
$mode = '--headless'
$start.EnvironmentVariables.Remove('F404_CAPTURE_SIX')
if ($Capture -or $CaptureSix) {
    $mode = '--windowed --resolution 1280x720 --audio-driver Dummy'
    $start.EnvironmentVariables['F404_CAPTURE'] = [IO.Path]::GetFullPath("$project\..\docs\screenshots\phase4b\final_acceptance")
    if ($CaptureSix) {
        $start.EnvironmentVariables['F404_CAPTURE_SIX'] = '1'
        $start.EnvironmentVariables['F404_CAPTURE'] = [IO.Path]::GetFullPath("$project\..\docs\screenshots\phase5b")
    }
} else { $start.EnvironmentVariables.Remove('F404_CAPTURE') }
$start.Arguments = "$mode --quit-after 3000 --fixed-fps 60 --log-file `"$temp\run.log`" res://tests/regression.tscn"
try {
    $process = [Diagnostics.Process]::Start($start)
    if (!$process.WaitForExit($TimeoutSeconds * 1000)) {
        $process.Kill()
        $null = $process.WaitForExit(5000)
        throw 'Godot timed out'
    }
    $log = Get-Content "$temp\run.log" -Raw
    Write-Host (($log -split "\n" | Where-Object { $_ -match "^(REGRESSION|FAIL|SCRIPT ERROR|ERROR:)" }) -join [Environment]::NewLine)
    if ($process.ExitCode -ne 0 -or $log -notmatch 'REGRESSION PASS' -or $log -match '(?m)^(SCRIPT )?ERROR:(?! Failed to read the root certificate store\.)') {
        throw "Regression failed. See $temp\run.log"
    }
} finally {
    $after = Get-LiveDigest
    Write-Host "Live save after  $after"
    if ($before -ne $after) { throw 'Live save changed' }
}
if ($temp -eq [IO.Path]::GetFullPath((Join-Path ([IO.Path]::GetTempPath()) $id))) {
    Remove-Item -LiteralPath $temp -Recurse -Force
}
