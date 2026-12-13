# Unpack only the viewmodel and game sounds. Leave the source archive untouched.
param([string]$SourceFolder = (Join-Path $PSScriptRoot '../gd_game_assets'))
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$destination = Join-Path $PSScriptRoot '../assets/first_person/sidearms/liminalprops'
[void][IO.Directory]::CreateDirectory($destination)
$archive = [IO.Compression.ZipFile]::OpenRead((Join-Path $SourceFolder 'first_person/sidearms/liminalprops/LiminalProps_TT33_Free_v1.zip'))
try {
    foreach ($name in 'TT33.glb','TT33_Fire.wav','TT33_Mag_In.wav','TT33_Mag_Out.wav','TT33_Slide_Back.wav','TT33_Slide_Forward.wav','LICENSE.txt') {
        $entry = $archive.Entries | Where-Object { $_.Name -eq $name }
        if ($entry.Count -ne 1) { throw "Expected one $name in the free archive" }
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, (Join-Path $destination $name), $true)
    }
} finally {
    $archive.Dispose()
}
