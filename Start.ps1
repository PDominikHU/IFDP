<#
.SYNOPSIS
Lists, categorizes, organizes, and reports on files in a directory.

.DESCRIPTION
Starts the Intelligent File & Data Processor. Path is scanned for files and
Operation selects what to do. Organize, Rollback, and Report support -WhatIf.

.PARAMETER Path
Directory to process. The scan currently includes direct files only.

.PARAMETER Operation
Operation to run: Scan, Categorize, FindDuplicates, Organize, Rollback, or Report.

.PARAMETER Format
Report format: JSON, CSV, or HTML. Used by Report; defaults to JSON.

.PARAMETER FileOutput
Report output path. Used by Report; defaults to report.json in the current directory.

.PARAMETER Verbose
Displays detailed progress and validation messages.

.EXAMPLE
.\Start.ps1 -Path .\data -Operation Scan

.EXAMPLE
.\Start.ps1 -Path .\data -Operation Report -Format HTML -FileOutput .\report.html -WhatIf
#>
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

try {
    & "$PSScriptRoot\src\Main.ps1" -Path $Path -Operation $Operation -Format $Format -FileOutput $FileOutput -WhatIf:$WhatIfPreference -Verbose:$VerbosePreference
    $global:LASTEXITCODE = 0
}
catch {
    $global:LASTEXITCODE = 1
    throw
}
