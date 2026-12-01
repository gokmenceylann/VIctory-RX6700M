#Requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$GameExe,
    [string]$BcpackTables,
    [ValidateSet('SeriesX', 'SeriesS')][string]$Console = 'SeriesX',
    [switch]$Execute,
    [switch]$PrepareShaders,
    [switch]$Diagnostics
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$profile = if ($Diagnostics) { 'diag' } else { 'release' }
$binary = Join-Path $repo "target/$profile/jaxe.exe"
if (!(Test-Path -LiteralPath $binary -PathType Leaf)) {
    throw "Build $binary before launching."
}
$game = Get-Item -LiteralPath $GameExe
if ($game.PSIsContainer -or $game.Extension -ne '.exe') {
    throw 'GameExe must point to the executable in your separate title copy.'
}
if ($BcpackTables) {
    $tables = Get-Item -LiteralPath $BcpackTables
    if ($tables.PSIsContainer) { throw 'BcpackTables must be a file.' }
    # Binary layout shared with jaxe-formats::bcpack::TABLES_SIZE.
    $expectedTableBytes = 77982
    if ($tables.Length -ne $expectedTableBytes) {
        throw "BCPack tablo boyutu hatalı. Beklenen $expectedTableBytes bayt, seçilen $($tables.Length) bayt."
    }
}
$state = Join-Path $env:LOCALAPPDATA 'VIctory-RX6700M'
$logs = Join-Path $state 'logs'
New-Item -ItemType Directory -Path $logs -Force | Out-Null

$start = [Diagnostics.ProcessStartInfo]::new($binary)
$start.UseShellExecute = $false
$start.WorkingDirectory = $state
foreach ($name in @($start.Environment.Keys)) {
    if ($name -match '^(JAXE|VICTORY)_') { [void]$start.Environment.Remove($name) }
}
$settings = @{
    JAXE_GAME_DIR = $game.DirectoryName
    JAXE_CACHE_DIR = Join-Path $state 'cache'
    JAXE_DATA_DIR = Join-Path $state 'data'
    JAXE_LOG_FILE = Join-Path $logs ('run-{0:yyyyMMdd-HHmmssfff}-{1}.log' -f [DateTime]::Now, $PID)
    JAXE_D3D12_ADAPTER = 'RX 6700M'
    JAXE_RESIDENCY = '1'
    JAXE_HELPER_PRIORITY = '0'
    JAXE_PIPELINE_WORKERS = '4'
    JAXE_SUBMIT_FRAMES = '1'
    JAXE_FRAMEGEN_AHEAD = '0'
    JAXE_FIDELITYFX_FRAMEGEN = '0'
    JAXE_STAGING_BAR = '0'
    JAXE_SEND_BAR = '0'
    JAXE_WINDOWS_BAR_MB = '0'
    JAXE_AMBIENT = '0.75'
    JAXE_AMBIENT_AIR = '1.5'
    JAXE_AMBIENT_REFLECT = '1.0'
}
if ($BcpackTables) { $settings.JAXE_BCPACK_TABLES = $tables.FullName }
if ($Diagnostics) { $settings.JAXE_D3D12_DRED = 'light' }
foreach ($name in $settings.Keys) { $start.Environment[$name] = $settings[$name] }

function Invoke-Jaxe([string[]]$arguments) {
    $start.ArgumentList.Clear()
    foreach ($argument in $arguments) { $start.ArgumentList.Add($argument) }
    $process = [Diagnostics.Process]::Start($start)
    try {
        $process.WaitForExit()
        return $process.ExitCode
    } finally {
        $process.Dispose()
    }
}

if ($PrepareShaders) {
    Write-Host 'Shader önbelleği hazırlanıyor…'
    $warmExit = Invoke-Jaxe @('shaders', '--jobs', '4', $game.DirectoryName)
    if ($warmExit -ne 0 -or !$Execute) { exit $warmExit }
    # Keep the precompile and game logs separate because jaxe truncates logs on startup.
    $start.Environment['JAXE_LOG_FILE'] = Join-Path $logs ('game-{0:yyyyMMdd-HHmmssfff}-{1}.log' -f [DateTime]::Now, $PID)
}

$consoleName = if ($Console -eq 'SeriesS') { 'series-s' } else { 'series-x' }
$runArgs = @('run', $game.FullName, '--console', $consoleName)
if ($Execute) { $runArgs += '--execute' }
if ($Execute -and !$BcpackTables) {
    Write-Warning 'BCPack tablosu seçilmedi. Oyun açılacak, BCPack sıkıştırmalı dokular yüklenemeyebilir.'
}
exit (Invoke-Jaxe $runArgs)
