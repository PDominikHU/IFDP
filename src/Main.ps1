[CmdletBinding()]
param (
    [Parameter(Mandatory=$true)][string]$Path,
    [Parameter(Mandatory=$true)]
    [ValidateSet('Scan','Categorize','FindDuplicates','Organize','Report')]
    [string]$Operation
)
try {
    Import-Module $PSScriptRoot\Core\Validator.psm1 -ErrorAction Stop
}
catch {
    throw "Couldn't load module Validator.psm1"
}

try {
    Import-Module $PSScriptRoot\Core\Logger.psm1 -ErrorAction Stop
}
catch {
    throw "Couldn't load module Logger.psm1"
}

try {
    Import-Module $PSScriptRoot\Modules\FileScanner.psm1 -ErrorAction Stop
}
catch {
    throw "Couldn't load module FileScanner.psm1"
}


Write-Information "Path: $Path" -InformationAction Continue
Write-Information "Operation: $Operation" -InformationAction Continue

if (-not (Test-ValidPath -Path $Path)) {
    throw "Path does not exist: $Path"
}

if (-not (Test-ValidFolder -Path $Path)) {
    throw "Path is not a directory: $Path"
}

Write-Information "Path validation successful." -InformationAction Continue

Write-ApplicationLogError -Value "Kaki"

Get-Files -Path $Path

