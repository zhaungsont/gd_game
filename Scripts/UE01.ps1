# Run with PowerShell 7 from this checkout. The art and launch overrides stay local.
[CmdletBinding()]
param(
    [ValidateSet('Prepare','Import','Create','Setup','Select','Template','Test','Package','Play')]
    [string]$Action='Play',
    [ValidatePattern('^L_Taipei[A-Za-z0-9_]+$')]
    [string]$Level='L_TaipeiStreet',
    [string]$EngineRoot=$env:UE_5_9_ROOT,
    [string]$Blender="$env:ProgramFiles\Blender Foundation\Blender 5.2\blender.exe",
    [string]$Archive
)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$project=Join-Path $root 'Taipei.uproject'
if (!$Archive) { $Archive=Join-Path $root 'LocalBuilds\UE02' }
if (!$EngineRoot) {
    $EngineRoot=@("$env:USERPROFILE\Epic Games\UE_5.9", "$env:ProgramFiles\Epic Games\UE_5.9") |
        Where-Object { Test-Path -LiteralPath "$_\Engine\Build\Build.version" } | Select-Object -First 1
}
$map="/Game/Taipei/PrivateLibrary/Street/$Level"
$file="$root\Content\Taipei\PrivateLibrary\Street\$Level.umap"
$logs=Join-Path $root 'Saved\Logs'
[void][IO.Directory]::CreateDirectory($logs)
function Invoke-StreetEditor([string]$Label,[string]$FileName,[string]$Expected,[switch]$PlayTest) {
    $scriptFile=("$PSScriptRoot\$FileName").Replace([char]92,[char]47)
    $bin="$EngineRoot\Engine\Binaries\Win64"
    $log="$logs\UE01-$Label.log"
    $ueArgs=@($project,'-nullrhi','-unattended','-nosound','-nosplash','-nop4','-NoLiveCoding',"-abslog=$log")
    if ($PlayTest) {
        $exe="$bin\UnrealEditor.exe"
        $ueArgs+="-ExecutePythonScript=$scriptFile"
    } else {
        $exe="$bin\UnrealEditor-Cmd.exe"
        $ueArgs+=@('-run=pythonscript',"-script=$scriptFile")
    }
    $p=Start-Process -FilePath $exe -WindowStyle Hidden -WorkingDirectory $root -Wait -PassThru -ArgumentList ($ueArgs | ForEach-Object {'"'+$_+'"'})
    if ($p.ExitCode -ne 0 -or !(Select-String -LiteralPath $log -SimpleMatch -Pattern $Expected -Quiet) -or
        (Select-String -LiteralPath $log -Pattern 'LogPython: Error:|UE01 FAIL' -Quiet)) {
        throw "Street check failed. See $log"
    }
    Select-String -LiteralPath $log -Pattern 'UE01 OK|STREET DONE|STREET Import done|UE01 PASS' | ForEach-Object { $_.Line }
}
function Set-StreetMap([string]$Package) {
    $dir=Join-Path $root 'Config\Windows'
    [void][IO.Directory]::CreateDirectory($dir)
    $path=Join-Path $dir 'WindowsEngine.ini'
    $overrides=@"
[/Script/EngineSettings.GameMapsSettings]
EditorStartupMap=$Package
GameDefaultMap=$Package

[/Script/Engine.UserInterfaceSettings]
bAllowHighDPIInGameMode=True

[SystemSettings]
r.Streaming.PoolSize=3072
r.Shadow.Virtual.ResolutionLodBiasDirectional=0
r.Shadow.Virtual.ResolutionLodBiasDirectionalMoving=0

[/Script/NavigationSystem.RecastNavMesh]
RuntimeGeneration=Dynamic
AgentRadius=34.0
AgentHeight=180.0
AgentMaxSlope=43.0
bForceRebuildOnLoad=True
"@
    if (Test-Path -LiteralPath $path) {
        $old=Get-Content -LiteralPath $path -Raw
        $same=$old -replace '(?m)^(EditorStartupMap|GameDefaultMap)=/Game/[^\r\n]+',('$1='+$Package)
        # Accept previous generated profiles while protecting edits made in the editor.
        $new=$overrides.Trim() -replace '\r',''
        $prior=$new -replace '(?m)^r\.Shadow\.Virtual\.ResolutionLodBiasDirectional(Moving)?=0\n',''
        $first=$prior.Split('[/Script/NavigationSystem.RecastNavMesh]')[0].Trim()
        if (($same.Trim() -replace '\r','') -notin @($new,$prior,$first)) {
            throw "Preserving custom settings in $path. Select the startup map in Project Settings."
        }
    }
    Set-Content -LiteralPath $path -Value $overrides -Encoding utf8NoBOM
    $audio=Join-Path $dir 'WindowsGame.ini'
    if (!(Test-Path -LiteralPath $audio) -and $Package -like '*L_Taipei*') {
        Set-Content -LiteralPath $audio -Value @('[/Script/UnrealEd.ProjectPackagingSettings]', '+DirectoriesToAlwaysCook=(Path="/Game/Taipei/PrivateLibrary/Street/Audio")', '+DirectoriesToAlwaysCook=(Path="/Game/Taipei/PrivateLibrary/Encounter")') -Encoding utf8NoBOM
    }
    "Local startup map $Package"
}
switch ($Action) {
    'Play' {
        $game=Join-Path $Archive 'Windows\Taipei.exe'
        if (!(Test-Path -LiteralPath $game)) { throw 'Use Package first or set -Archive to an existing build directory.' }
        Start-Process -FilePath $game -WorkingDirectory (Split-Path $game -Parent) -ArgumentList '-windowed -ForceRes -ResX=1920 -ResY=1080'
    }
    'Prepare' {
        & "$PSScriptRoot\StreetSigns.ps1" -Project $root
        foreach ($tool in 'PrepareStreet','StreetKit','PrepareEncounter') {
            $flags='--background --factory-startup --disable-autoexec --python-exit-code 1 --python "'+$PSScriptRoot+'\'+$tool+'.py" -- "'+$root+'" "'+$logs+'"'
            $p=Start-Process -FilePath $Blender -WindowStyle Hidden -ArgumentList $flags -Wait -PassThru -RedirectStandardOutput "$logs\$tool.log" -RedirectStandardError "$logs\$tool.err"
            if ($p.ExitCode -ne 0) {throw "Blender failed. See $logs\$tool.err"}
        }
    }
    'Import' {
        $previous=$env:STREET_MODELS
        try {
            foreach ($manifest in 'models','street') {
                $env:STREET_MODELS=$manifest
                Invoke-StreetEditor $manifest ImportStreet.py 'STREET Import done'
            }
            Invoke-StreetEditor Encounter ImportEncounter.py 'STREET DONE encounter'
        } finally { $env:STREET_MODELS=$previous }
    }
    'Setup' { Invoke-StreetEditor Setup SetupEncounter.py 'STREET PASS nav' }
    'Create' {
        if (Test-Path -LiteralPath $file) { throw "Existing $Level preserved. Set -Level to a fresh L_Taipei name." }
        $previous=$env:STREET_LEVEL
        try {
            $env:STREET_LEVEL=$Level
            Invoke-StreetEditor Create BuildStreet.py 'STREET DONE'
        } finally { $env:STREET_LEVEL=$previous }
    }
    'Select' {
        if (!(Test-Path -LiteralPath $file)) { throw "Missing $file" }
        Set-StreetMap "$map.$Level"
    }
    'Template' { Set-StreetMap '/Game/FirstPerson/Lvl_FirstPerson.Lvl_FirstPerson' }
    'Test' { Invoke-StreetEditor Test StreetSmoke.py 'UE01 PASS street smoke' -PlayTest }
    'Package' {
        if (!(Test-Path -LiteralPath $file)) { throw "Missing $file" }
        Set-StreetMap "$map.$Level"
        $params=@('BuildCookRun',"-project=$project",'-nop4','-utf8output','-unattended','-platform=Win64',
            '-clientconfig=Development','-build','-cook',"-map=$map",
            "-CookDir=$root\Content\Taipei\PrivateLibrary\Street\Audio","-CookDir=$root\Content\Taipei\PrivateLibrary\Encounter",'-stage','-pak','-iostore','-package',
            '-archive',"-archivedirectory=$Archive",'-NoDebugInfo')
        & "$EngineRoot\Engine\Build\BatchFiles\RunUAT.bat" @params
        if ($LASTEXITCODE -ne 0) { throw "Packaging failed with exit $LASTEXITCODE" }
    }
}
