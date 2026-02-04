[CmdletBinding()]
param(
    [string]$DataPath = (Join-Path $PSScriptRoot '..' 'data' 'attack-map.json')
)

$scriptPath = Join-Path $PSScriptRoot '..' 'src' 'AttackMapper.ps1'

if (-not (Test-Path -Path $scriptPath)) {
    throw "App script not found: $scriptPath"
}

& $scriptPath -DataPath $DataPath
