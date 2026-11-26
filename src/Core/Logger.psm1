$DefaultLogPath = Join-Path $PSScriptRoot "../../logs/application.log"
function Write-ApplicationLog {
    <#
    .SYNOPSIS
    rovid Lorem
    .DESCRIPTION
    Hosszu Lorem
    .PARAMETER Path
    Path Lorem
    .PARAMETER CriticalLevel
    Level Lorem
    .PARAMETER Value
    Value Lorem
    .OUTPUTS
    System.Boolean
    .EXAMPLE
    Test-ValidPath -Path "C:\Users"

    Returns True if path exists, otherwise False.
    #>
   param (
        [Parameter()]
        [string]$Path = $DefaultLogPath,

        [Parameter(Mandatory=$true)]
        [ValidateSet('INFO','WARNING','ERROR')]
        [string]$CriticalLevel,

        [Parameter(Mandatory=$true)]
        [string]$Value
    )
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "[$Timestamp] [$CriticalLevel] $Value" | Out-File -FilePath $Path -Append
}

function Write-ApplicationLogInfo{
   param (
        [Parameter()][string]$Path = $DefaultLogPath,
        [Parameter(Mandatory=$true)][string]$Value
    )
    $Value | Out-File -FilePath $Path -Append
}

function Write-ApplicationLogWarning {
   param (
        [Parameter()][string]$Path = $DefaultLogPath,
        [Parameter(Mandatory=$true)][string]$Value
    )
    $Value | Out-File -FilePath $Path -Append
}

function Write-ApplicationLogError {
   param (
        [Parameter()][string]$Path = $DefaultLogPath,
        [Parameter(Mandatory=$true)][string]$Value
    )
    $Value | Out-File -FilePath $Path -Append
}

Export-ModuleMember -Function Write-ApplicationLog