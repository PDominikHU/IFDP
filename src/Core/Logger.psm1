$DefaultLogPath = Join-Path $PSScriptRoot "../../logs/application.log"
Import-Module (Join-Path $PSScriptRoot "Validator.psm1")

function Write-ApplicationLog {
<#
.SYNOPSIS
   rovid Lorem
.DESCRIPTION
   Hosszu Lorem
.PARAMETER Path
   Path Lorem
.PARAMETER Level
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
        [string]$Level,

        [Parameter(Mandatory=$true)]
        [string]$Value
    )

    Initialize-LogFolder -Path $Path
    Initialize-LogFile -Path $Path

    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "[$Timestamp] [$Level] $Value" | Out-File -FilePath $Path -Append -ErrorAction Stop
}

function Write-ApplicationLogInfo {
    param (
        [Parameter()]
        [string]$Path = $DefaultLogPath,

        [Parameter(Mandatory=$true)]
        [string]$Value
    )

    Write-ApplicationLog -Path $Path -Level INFO -Value $Value
}

function Write-ApplicationLogWarning {
    param (
        [Parameter()]
        [string]$Path = $DefaultLogPath,

        [Parameter(Mandatory=$true)]
        [string]$Value
    )

    Write-ApplicationLog -Path $Path -Level WARNING -Value $Value
}

function Write-ApplicationLogError {
    param (
        [Parameter()]
        [string]$Path = $DefaultLogPath,

        [Parameter(Mandatory=$true)]
        [string]$Value
    )

    Write-ApplicationLog -Path $Path -Level ERROR -Value $Value
}

function Initialize-LogFolder {
    param (
        [Parameter(Mandatory=$true)]
        [string]$Path
    )

    $LogFolder = Split-Path -Path $Path -Parent

    if (-not (Test-ValidFolder -Path $LogFolder)) {
        try {
            New-Item -Path $LogFolder -ItemType Directory -Force -ErrorAction Stop | Out-Null
            Write-Information "There was no Logs folder, created one." -InformationAction Continue
        }
        catch {
            throw "Couldn't create log folder: $($_.Exception.Message)"
        }
    }
}

function Initialize-LogFile {
    param (
        [Parameter(Mandatory=$true)]
        [string]$Path
    )

    if (-not (Test-ValidPath -Path $Path)) {
        try {
            New-Item -Path $Path -ItemType File -Force -ErrorAction Stop | Out-Null
            Write-Information "There was no Logs file, created one." -InformationAction Continue
        }
        catch {
            throw "Couldn't create log file: $($_.Exception.Message)"
        }
    }
}

Export-ModuleMember -Function Write-ApplicationLog, Write-ApplicationLogInfo, Write-ApplicationLogWarning, Write-ApplicationLogError