[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param (
    [Parameter(Mandatory=$true)][string]$Path,
    [Parameter(Mandatory=$true)]
    [ValidateSet('Scan','Categorize','FindDuplicates','Organize','Rollback','Report')]
    [string]$Operation,
    [Parameter()]
    [ValidateSet('JSON','CSV','HTML')]
    [string]$Format = "JSON",
    [Parameter()][string]$FileOutput = "report.json"
)

& "$PSScriptRoot\src\Main.ps1" -Path $Path -Operation $Operation -Format $Format -FileOutput $FileOutput -WhatIf:$WhatIfPreference
