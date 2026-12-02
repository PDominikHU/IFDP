<#
.SYNOPSIS
Runs a selected file-processing operation.

.DESCRIPTION
Internal entry point invoked by Start.ps1. Supports previewing operations that
write files by forwarding -WhatIf to the responsible command. Logs module-load
and validation errors with their details, checks input and output access, and
records elapsed time for each selected operation.

.PARAMETER Path
Directory to process.

.PARAMETER Operation
Operation to run: Scan, Categorize, FindDuplicates, Organize, Rollback, or Report.

.PARAMETER Format
Report format: JSON, CSV, or HTML. Defaults to JSON.

.PARAMETER FileOutput
Path where the report file is written. Defaults to report.json.

.PARAMETER Verbose
Displays detailed progress and validation messages.

.EXAMPLE
.\src\Main.ps1 -Path .\data -Operation Report -Format JSON -FileOutput .\report.json
#>
[CmdletBinding(SupportsShouldProcess = $true)]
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
    $RequiredModules = @(
        [PSCustomObject]@{ Name = 'Validator.psm1'; Path = (Join-Path $PSScriptRoot 'Core/Validator.psm1') }
        [PSCustomObject]@{ Name = 'Logger.psm1'; Path = (Join-Path $PSScriptRoot 'Core/Logger.psm1') }
        [PSCustomObject]@{ Name = 'FileScanner.psm1'; Path = (Join-Path $PSScriptRoot 'Modules/FileScanner.psm1') }
        [PSCustomObject]@{ Name = 'FileCategorizer.psm1'; Path = (Join-Path $PSScriptRoot 'Modules/FileCategorizer.psm1') }
        [PSCustomObject]@{ Name = 'DuplicateFinder.psm1'; Path = (Join-Path $PSScriptRoot 'Modules/DuplicateFinder.psm1') }
        [PSCustomObject]@{ Name = 'FileOrganizer.psm1'; Path = (Join-Path $PSScriptRoot 'Modules/FileOrganizer.psm1') }
        [PSCustomObject]@{ Name = 'ReportGenerator.psm1'; Path = (Join-Path $PSScriptRoot 'Modules/ReportGenerator.psm1') }
        [PSCustomObject]@{ Name = 'ReportExporter.psm1'; Path = (Join-Path $PSScriptRoot 'Modules/ReportExporter.psm1') }
    )

foreach ($RequiredModule in $RequiredModules) {
    Write-Verbose "Loading module $($RequiredModule.Name)."
    try {
        Import-Module -Name $RequiredModule.Path -ErrorAction Stop
    }
    catch {
        $ImportFailure = $_
        $ErrorMessage = "Couldn't load module $($RequiredModule.Name) from '$($RequiredModule.Path)': $($ImportFailure.Exception.Message)"

        if (Get-Command -Name Write-ApplicationLogError -ErrorAction SilentlyContinue) {
            try {
                Write-ApplicationLogError -Value $ErrorMessage
            }
            catch {
                Write-Warning "Could not log the module import error: $($_.Exception.Message)"
            }
        }

        throw [System.InvalidOperationException]::new($ErrorMessage, $ImportFailure.Exception)
    }
}

Write-Verbose "Validating input directory '$Path'."

if (-not (Test-ValidPath -Path $Path)) {
    $ErrorMessage = "Path does not exist: $Path"
    try { Write-ApplicationLogError -Value $ErrorMessage }
    catch { Write-Warning "Could not log the path validation error: $($_.Exception.Message)" }
    throw $ErrorMessage
}

if (-not (Test-ValidFolder -Path $Path)) {
    $ErrorMessage = "Path is not a directory: $Path"
    try { Write-ApplicationLogError -Value $ErrorMessage }
    catch { Write-Warning "Could not log the path validation error: $($_.Exception.Message)" }
    throw $ErrorMessage
}

if (-not (Test-Access -Path $Path -Access Read)) {
    $ErrorMessage = "The current user does not have read access to directory: $Path"
    try { Write-ApplicationLogError -Value $ErrorMessage }
    catch { Write-Warning "Could not log the access validation error: $($_.Exception.Message)" }
    throw $ErrorMessage
}

if (($Operation -eq 'Organize' -or $Operation -eq 'Rollback') -and -not $WhatIfPreference) {
    if (-not (Test-Access -Path $Path -Access Write)) {
        $ErrorMessage = "The current user does not have write access to directory: $Path"
        try { Write-ApplicationLogError -Value $ErrorMessage }
        catch { Write-Warning "Could not log the write access validation error: $($_.Exception.Message)" }
        throw $ErrorMessage
    }
}

if ($Operation -eq 'Report') {
    Write-Verbose "Validating $Format report output path '$FileOutput'."
    try {
        if ([string]::IsNullOrWhiteSpace($FileOutput)) {
            throw 'The report output path cannot be empty.'
        }

        $FileOutput = [System.IO.Path]::GetFullPath($FileOutput)
        if (Test-Path -LiteralPath $FileOutput -PathType Container) {
            throw "The report output path refers to a directory: $FileOutput"
        }

        $OutputDirectory = Split-Path -Path $FileOutput -Parent
        if (-not (Test-ValidFolder -Path $OutputDirectory)) {
            throw "The report output directory does not exist: $OutputDirectory"
        }

        if (-not $WhatIfPreference) {
            $WritablePath = if (Test-Path -LiteralPath $FileOutput -PathType Leaf) { $FileOutput } else { $OutputDirectory }
            if (-not (Test-Access -Path $WritablePath -Access Write)) {
                throw "The current user does not have write access to report output: $WritablePath"
            }
        }
    }
    catch {
        $OutputError = $_
        $ErrorMessage = "Invalid report output path '$FileOutput': $($OutputError.Exception.Message)"
        try { Write-ApplicationLogError -Value $ErrorMessage }
        catch { Write-Warning "Could not log the report path validation error: $($_.Exception.Message)" }
        throw [System.ArgumentException]::new($ErrorMessage, $OutputError.Exception)
    }
}

$Stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
Write-Verbose "Starting operation '$Operation' for '$Path'."
try {
    switch ($Operation) {
        'Scan' {
            Get-ScannedFile -Path $Path
        }

        'Categorize' {
            $ReturnValue = Get-ScannedFile -Path $Path
            if ($null -ne $ReturnValue) {
                Get-FileCategory -Files $ReturnValue
            }
        }

        'FindDuplicates' {
            $ReturnValue = Get-ScannedFile -Path $Path
            if ($null -ne $ReturnValue) {
                Find-DuplicateFile -Files $ReturnValue
            }
        }

        'Organize' {
            $ReturnValue = Get-ScannedFile -Path $Path
            if ($null -ne $ReturnValue) {
                $CategoryReturn = Get-FileCategory -Files $ReturnValue
                Move-OrganizedFile -Files $CategoryReturn -Destination $Path -WhatIf:$WhatIfPreference
            }
        }

        'Rollback' {
            Undo-OrganizedFile -Destination $Path -WhatIf:$WhatIfPreference
        }

        'Report' {
            $ReturnValue = Get-ScannedFile -Path $Path
            if ($null -ne $ReturnValue) {
                $CategoryReturn = Get-FileCategory -Files $ReturnValue
                $ReportToExport = Get-FileReport -Files $CategoryReturn
                Export-FileReport -Report $ReportToExport -Format $Format -FileOutput $FileOutput -WhatIf:$WhatIfPreference
            }
        }
    }
    Write-Verbose "Operation '$Operation' completed successfully."
}
catch {
    $OperationFailure = $_
    $ErrorMessage = "Operation '$Operation' failed: $($OperationFailure.Exception.Message)"
    try { Write-ApplicationLogError -Value $ErrorMessage }
    catch { Write-Warning "Could not log the operation error: $($_.Exception.Message)" }
    Write-Verbose "Operation '$Operation' failed: $($OperationFailure.Exception.Message)"
    throw [System.InvalidOperationException]::new($ErrorMessage, $OperationFailure.Exception)
}
finally {
    $Stopwatch.Stop()
    $ElapsedMilliseconds = [Math]::Round($Stopwatch.Elapsed.TotalMilliseconds, 2)
    Write-Verbose "Operation '$Operation' elapsed time: $ElapsedMilliseconds ms."
    try {
        Write-ApplicationLogInfo -Value "Operation '$Operation' elapsed time: $ElapsedMilliseconds ms"
    }
    catch {
        Write-Warning "Could not write operation timing to the application log: $($_.Exception.Message)"
    }
}
