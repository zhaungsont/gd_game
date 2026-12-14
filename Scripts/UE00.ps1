# Run from PowerShell 7. Use -EngineRoot to select a custom Epic installation.
[CmdletBinding()]
param(
    [ValidateSet('Build','Open','Import','Test','Package','VerifyAssets','Codex')]
    [string]$Action = 'Open',
    [string]$EngineRoot = $env:UE_5_9_ROOT,
    [switch]$IncludeLocalFixture
)
$ErrorActionPreference = 'Stop'
$projectDir = Split-Path -Parent $PSScriptRoot
$project = Join-Path $projectDir 'Taipei.uproject'
if (!$EngineRoot) {
    $EngineRoot = @("$env:USERPROFILE\Epic Games\UE_5.9", "$env:ProgramFiles\Epic Games\UE_5.9") |
        Where-Object { Test-Path -LiteralPath "$_\Engine\Build\Build.version" } | Select-Object -First 1
}
function Assert-Exit([string]$Task, [int]$Code) {
    if ($Code -ne 0) { throw "$Task failed with code $Code" }
}

Push-Location -LiteralPath $projectDir
try {
    if ($Action -eq 'VerifyAssets') {
        $inventory = Import-Csv -LiteralPath "$PSScriptRoot\AssetInventory.csv"
        $bad = foreach ($item in $inventory) {
            $root = if ($item.Path.StartsWith('concept_art/')) { $projectDir } else { "$projectDir\SourceAssets" }
            if ($item.Path -notmatch '^(assets|source_art|gd_game_assets|concept_art)/' -or $item.Path.Contains('..')) {
                throw 'Unexpected inventory path'
            }
            $file = Join-Path $root $item.Path
            if (!(Test-Path -LiteralPath $file -PathType Leaf) -or (Get-FileHash -LiteralPath $file).Hash -ne $item.SHA256) {
                $item.Path
            }
        }
        if ($bad) { $bad; throw 'Missing or modified UE00 sources' }
        "Verified $($inventory.Count) baseline source and reference files"
        return
    }
    if ($Action -eq 'Codex') {
        # Scope the MCP endpoint to this invocation, even if a project is not yet trusted.
        & codex -c 'mcp_servers.unreal-mcp.url="http://127.0.0.1:8000/mcp"'
        Assert-Exit 'Codex' $LASTEXITCODE
        return
    }
    if (!$EngineRoot) { throw 'Set UE_5_9_ROOT or pass -EngineRoot with the UE_5.9 installation folder.' }
    $engine = Join-Path $EngineRoot 'Engine'
    $bin = Join-Path $engine 'Binaries\Win64'
    $batch = Join-Path $engine 'Build\BatchFiles'
    $config = Get-Content -LiteralPath "$engine\Build\Build.version" -Raw | ConvertFrom-Json
    if ($config.MajorVersion -ne 5 -or $config.MinorVersion -ne 9) { throw 'UE 5.9 is required for this baseline' }
    if ($Action -eq 'Package') {
        $params = @('BuildCookRun', "-project=$project", '-nop4', '-utf8output', '-unattended',
            '-platform=Win64', '-clientconfig=Development', '-build', '-cook', '-map=/Game/FirstPerson/Lvl_FirstPerson',
            '-stage', '-pak', '-iostore', '-package', '-archive', "-archivedirectory=$projectDir\LocalBuilds", '-NoDebugInfo')
        if ($IncludeLocalFixture) {
            $fixture = "$projectDir\Content\Taipei\PrivateLibrary\UE00"
            if (!(Test-Path "$fixture\tw_recycling_bins.uasset")) { throw 'Run the Import action first' }
            $params += "-CookDir=$fixture"
        }
        & "$batch\RunUAT.bat" @params
        Assert-Exit 'Package' $LASTEXITCODE
        return
    }
    if ($Action -eq 'Build' -or !(Test-Path "$projectDir\Binaries\Win64\UnrealEditor-Taipei.dll")) {
        & "$batch\Build.bat" TaipeiEditor Win64 Development "-Project=$project" -WaitMutex -NoHotReloadFromIDE -MaxParallelActions=6
        Assert-Exit 'Editor build' $LASTEXITCODE
        if ($Action -eq 'Build') { return }
    }
    if ($Action -eq 'Open') {
        # This action is the interactive launcher.
        Start-Process -FilePath "$bin\UnrealEditor.exe" -ArgumentList ('"' + $project + '"') -WorkingDirectory $projectDir
        return
    }
    $common = @($project, '-unattended', '-nop4', '-nosplash', '-nosound', '-NoLiveCoding', '-nullrhi')
    $scripts = $PSScriptRoot.Replace([char]92, [char]47)
    if ($Action -eq 'Import') {
        $argv = $common + @('-run=pythonscript', "-script=$scripts/ImportRecycling.py")
        $marker = 'UE00 PASS mesh='
    } else {
        $argv = $common + @("-ExecutePythonScript=$scripts/EditorSmoke.py")
        $marker = 'UE00 PASS editor smoke'
    }
    $log = "$projectDir\Saved\Logs\UE00-$Action.log"
    [void][IO.Directory]::CreateDirectory((Split-Path -Parent $log))
    $argv += "-abslog=$log"
    $exe = if ($Action -eq 'Import') { "$bin\UnrealEditor-Cmd.exe" } else { "$bin\UnrealEditor.exe" }
    $proc = Start-Process -FilePath $exe -ArgumentList ($argv | ForEach-Object { '"'+$_+'"' }) -WindowStyle Hidden -PassThru -Wait
    Assert-Exit $Action $proc.ExitCode
    Select-String -LiteralPath $log -Pattern 'LogPython: UE00' | ForEach-Object { $_.Line }
    if (!(Select-String -LiteralPath $log -SimpleMatch $marker -Quiet) -or
        (Select-String -LiteralPath $log -Pattern ': Error:|UE00 FAIL' -Quiet)) { throw "Check $log" }
} finally {
    Pop-Location
}
