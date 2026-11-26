[CmdletBinding()]
param (
    [Parameter(Mandatory=$true)][string]$Path,
    [Parameter(Mandatory=$true)]
    [ValidateSet('Scan','Categorize','FindDuplicates','Organize','Report')]
    [string]$Operation
)

& "$PSScriptRoot\src\Main.ps1" -Path $Path -Operation $Operation