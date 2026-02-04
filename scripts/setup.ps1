[CmdletBinding()]
param()

Write-Host "MITRE attack mapper - setup" -ForegroundColor Cyan

$psVersion = $PSVersionTable.PSVersion.ToString()
Write-Host "PowerShell version: $psVersion"

$executionPolicy = Get-ExecutionPolicy -Scope CurrentUser
Write-Host "CurrentUser execution policy: $executionPolicy"

if ($executionPolicy -eq 'Undefined' -or $executionPolicy -eq 'Restricted') {
    Write-Warning "Scripts may be blocked. Consider running: Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned"
}

Write-Host "Setup complete." -ForegroundColor Green
