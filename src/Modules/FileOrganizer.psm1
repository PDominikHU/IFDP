Import-Module (Join-Path $PSScriptRoot "../Core/Logger.psm1")
Import-Module (Join-Path $PSScriptRoot "../Core/Validator.psm1")

function Save-UndoHistory {
    param (
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][object[]]$History
    )

    $UndoJson = ConvertTo-Json -InputObject @($History) -Depth 5
    Set-Content -LiteralPath $Path -Value $UndoJson -Encoding utf8 -ErrorAction Stop
}

function Move-OrganizedFile {
    <#
    .SYNOPSIS
    Moves files into category subdirectories.

    .DESCRIPTION
    Creates an Organized directory under Destination, then moves each input
    file into a subdirectory named for its Category. Original and destination
    paths are stored in Organized/.undo.json for later rollback. Existing target
    files are skipped. Supports -WhatIf and -Confirm.

    .PARAMETER Files
    File objects with Name, FullName, and Category properties.

    .PARAMETER Destination
    Directory under which the Organized directory is created.

    .OUTPUTS
    None.

    .EXAMPLE
    Move-OrganizedFile -Files $categorizedFiles -Destination "C:\Data" -WhatIf
    #>
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
    param (
        [Parameter(Mandatory = $true)]
        [object[]]$Files,

        [Parameter(Mandatory = $true)]
        [string]$Destination
    )

    $OrganizedPath = Join-Path $Destination "Organized"
    $UndoLogPath = Join-Path $OrganizedPath ".undo.json"
    $UndoHistory = @()

    if (Test-Path -LiteralPath $UndoLogPath -PathType Leaf) {
        try {
            $UndoHistory = @(Get-Content -LiteralPath $UndoLogPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop)
        }
        catch {
            throw "The rollback history could not be read from '$UndoLogPath': $($_.Exception.Message)"
        }
    }

    try {
        if (-not (Test-ValidPath -Path $OrganizedPath)) {
            if ($PSCmdlet.ShouldProcess($OrganizedPath, "Create directory")) {
                $null = New-Item -Path $Destination -Name "Organized" -ItemType Directory -ErrorAction Stop
            }
        }

        foreach ($File in $Files) {
            $CategoryPath = Join-Path $OrganizedPath $File.Category
            if (-not (Test-ValidPath -Path $CategoryPath)) {
                if ($PSCmdlet.ShouldProcess($CategoryPath, "Create category directory")) {
                    $null = New-Item -Path $OrganizedPath -Name $File.Category -ItemType Directory -ErrorAction Stop
                }
            }
        }

        foreach ($File in $Files) {
            $CategoryPath = Join-Path $OrganizedPath $File.Category
            $TargetPath = Join-Path $CategoryPath $File.Name

            if (Test-ValidPath -Path $TargetPath) {
                Write-ApplicationLogWarning -Value "File already exists, skipping: $TargetPath"
                continue
            }

            if ($PSCmdlet.ShouldProcess($TargetPath, "Move file from $($File.FullName)")) {
                $UndoHistory += [PSCustomObject]@{
                    Source      = $File.FullName
                    Destination = $TargetPath
                }

                Save-UndoHistory -Path $UndoLogPath -History $UndoHistory
                Move-Item -LiteralPath $File.FullName -Destination $CategoryPath -ErrorAction Stop
                Write-ApplicationLogInfo -Value "File moved successfully: $($File.FullName) -> $TargetPath"
            }
        }

        Write-ApplicationLogInfo -Value "File organization completed."
    }
    catch {
        Write-ApplicationLogError -Value "File organization failed: $($_.Exception.Message)"
        throw
    }
}

function Undo-OrganizedFile {
    <#
    .SYNOPSIS
    Restores files moved by Move-OrganizedFile.

    .DESCRIPTION
    Reads original and destination paths from Organized/.undo.json and processes
    the entries in reverse order. Files are skipped if their original path is
    occupied or the organized copy is missing. Empty category directories and
    the history file are left in place. Supports -WhatIf and -Confirm.

    .PARAMETER Destination
    Directory containing the Organized directory and rollback history.

    .OUTPUTS
    None.

    .EXAMPLE
    Undo-OrganizedFile -Destination "C:\Data" -WhatIf
    #>
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true)]
        [string]$Destination
    )

    $UndoLogPath = Join-Path (Join-Path $Destination "Organized") ".undo.json"
    if (-not (Test-Path -LiteralPath $UndoLogPath -PathType Leaf)) {
        Write-ApplicationLogWarning -Value "No rollback history was found at: $UndoLogPath"
        return
    }

    try {
        $UndoHistory = @(Get-Content -LiteralPath $UndoLogPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop)
    }
    catch {
        Write-ApplicationLogError -Value "Rollback history could not be read: $($_.Exception.Message)"
        throw "Rollback history is invalid or unreadable: $UndoLogPath"
    }

    for ($Index = $UndoHistory.Count - 1; $Index -ge 0; $Index--) {
        $Entry = $UndoHistory[$Index]
        $SourcePath = [string]$Entry.Source
        $OrganizedFilePath = [string]$Entry.Destination

        if ([string]::IsNullOrWhiteSpace($SourcePath) -or [string]::IsNullOrWhiteSpace($OrganizedFilePath)) {
            Write-ApplicationLogWarning -Value "Skipping invalid rollback record at index $Index."
            continue
        }

        $OriginalExists = Test-Path -LiteralPath $SourcePath -PathType Leaf
        $OrganizedFileExists = Test-Path -LiteralPath $OrganizedFilePath -PathType Leaf

        if ($OriginalExists -and -not $OrganizedFileExists) {
            Write-ApplicationLogInfo -Value "File is already at its original path: $SourcePath"
            continue
        }
        if (-not $OrganizedFileExists) {
            Write-ApplicationLogWarning -Value "Cannot roll back; organized file is missing: $OrganizedFilePath"
            continue
        }
        if ($OriginalExists) {
            Write-ApplicationLogWarning -Value "Cannot roll back because the original path already exists; skipping to avoid overwrite: $SourcePath"
            continue
        }

        if ($PSCmdlet.ShouldProcess($SourcePath, "Restore file from $OrganizedFilePath")) {
            try {
                Move-Item -LiteralPath $OrganizedFilePath -Destination $SourcePath -ErrorAction Stop
                Write-ApplicationLogInfo -Value "File restored: $OrganizedFilePath -> $SourcePath"
            }
            catch {
                Write-ApplicationLogError -Value "Rollback failed for '$OrganizedFilePath': $($_.Exception.Message)"
                throw
            }
        }
    }
}

Export-ModuleMember -Function Move-OrganizedFile, Undo-OrganizedFile
