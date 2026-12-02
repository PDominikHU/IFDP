Import-Module (Join-Path $PSScriptRoot "../Core/Logger.psm1")
function Find-DuplicateFile {
    <#
    .SYNOPSIS
    Finds files with identical content.

    .DESCRIPTION
    Calculates a file hash for each input object and returns paths belonging to
    hash groups containing more than one file. Files that cannot be read are
    logged and skipped.

    .PARAMETER Files
    One or more file objects with a FullName property.

    .OUTPUTS
    System.String containing paths to duplicate files.

    .EXAMPLE
    $files = Get-ScannedFile -Path "C:\Data"
    Find-DuplicateFile -Files $files
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)][object]$Files
    )
    $Cucc = @()
    Write-ApplicationLogInfo -Value "Started finding duplicates."
    foreach ($File in $Files.FullName){
    try {

            $Cucc += Get-FileHash $File -ErrorAction Stop
    }
    catch {
        Write-ApplicationLogError -Value "There was an error trying to find duplicates. $File"
        continue
    }
    }
    $Duplicates = $Cucc | Group-Object -Property Hash | Where-Object -Property Count -gt 1
    if ($Duplicates.Count -gt 0){
        Write-ApplicationLogInfo -Value "Duplicates found."
    } else {
        Write-ApplicationLogInfo -Value "Couldn't find duplicates."
    }
    $DupCount = $Duplicates.Group.Count
    Write-ApplicationLogInfo -Value "Finished duplicate finding. Found $DupCount duplicates"
    $Duplicates.Group.Path
}

Export-ModuleMember -Function Find-DuplicateFile
