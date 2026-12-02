$DefaultLogPath = Join-Path $PSScriptRoot "../../logs/application.log"
Import-Module (Join-Path $PSScriptRoot "Validator.psm1")

function Write-ApplicationLog {
    <#
    .SYNOPSIS
    Writes a timestamped application log entry.

    .DESCRIPTION
    Creates the parent directory and log file if needed, then appends one line
    containing the timestamp, severity level, and message.

    .PARAMETER Path
    Log file path. Defaults to logs/application.log in the project.

    .PARAMETER Level
    Entry severity: INFO, WARNING, or ERROR.

    .PARAMETER Value
    Message text to write.

    .OUTPUTS
    None.

    .EXAMPLE
    Write-ApplicationLog -Level ERROR -Value "Could not scan the folder"
    #>
    [CmdletBinding()]
    param (
        [Parameter()]
        [string]$Path = $DefaultLogPath,

        [Parameter(Mandatory = $true)]
        [ValidateSet('INFO', 'WARNING', 'ERROR')]
        [string]$Level,

        [Parameter(Mandatory = $true)]
        [string]$Value
    )

    Initialize-LogFolder -Path $Path
    Initialize-LogFile -Path $Path

    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "[$Timestamp] [$Level] $Value" | Out-File -FilePath $Path -Append -ErrorAction Stop
}

function Write-ApplicationLogInfo {
    <#
    .SYNOPSIS
    Writes an INFO-level application log entry.

    .PARAMETER Path
    Optional log file path. Defaults to the application log.

    .PARAMETER Value
    Message text to write.

    .EXAMPLE
    Write-ApplicationLogInfo -Value "File scan started"
    #>
    [CmdletBinding()]
    param (
        [Parameter()]
        [string]$Path = $DefaultLogPath,

        [Parameter(Mandatory = $true)]
        [string]$Value
    )

    Write-ApplicationLog -Path $Path -Level INFO -Value $Value
}

function Write-ApplicationLogWarning {
    <#
    .SYNOPSIS
    Writes a WARNING-level application log entry.

    .PARAMETER Path
    Optional log file path. Defaults to the application log.

    .PARAMETER Value
    Message text to write.

    .EXAMPLE
    Write-ApplicationLogWarning -Value "Unsupported extension was skipped"
    #>
    [CmdletBinding()]
    param (
        [Parameter()]
        [string]$Path = $DefaultLogPath,

        [Parameter(Mandatory = $true)]
        [string]$Value
    )

    Write-ApplicationLog -Path $Path -Level WARNING -Value $Value
}

function Write-ApplicationLogError {
    <#
    .SYNOPSIS
    Writes an ERROR-level application log entry.

    .PARAMETER Path
    Optional log file path. Defaults to the application log.

    .PARAMETER Value
    Message text to write.

    .EXAMPLE
    Write-ApplicationLogError -Value "File could not be opened"
    #>
    [CmdletBinding()]
    param (
        [Parameter()]
        [string]$Path = $DefaultLogPath,

        [Parameter(Mandatory = $true)]
        [string]$Value
    )

    Write-ApplicationLog -Path $Path -Level ERROR -Value $Value
}

function Initialize-LogFolder {
    param (
        [Parameter(Mandatory = $true)]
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
        [Parameter(Mandatory = $true)]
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
