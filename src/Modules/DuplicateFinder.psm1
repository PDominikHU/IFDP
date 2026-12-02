Import-Module (Join-Path $PSScriptRoot "../Core/Logger.psm1")
function Find-DuplicateFile {
    <#
    .SYNOPSIS
    Finds files with identical content.

    .DESCRIPTION
    Calculates a file hash for each input object and returns one structured
    object per hash group containing more than one file. Files that cannot be
    read are logged and skipped.

    .PARAMETER Files
    One or more file objects with a FullName property.

    .OUTPUTS
    PSCustomObject with Hash, FileCount, and FilePaths properties.

    .EXAMPLE
    $files = Get-ScannedFile -Path "C:\Data"
    Find-DuplicateFile -Files $files
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param (
        [Parameter(Mandatory=$true)][object]$Files
    )
    $FileHashes = @()
    Write-ApplicationLogInfo -Value "Started finding duplicates."
    foreach ($File in $Files.FullName){
    try {

            $FileHashes += Get-FileHash $File -ErrorAction Stop
    }
    catch {
        Write-ApplicationLogError -Value "There was an error trying to find duplicates. $File"
        continue
    }
    }
    $Duplicates = @($FileHashes | Group-Object -Property Hash | Where-Object -Property Count -gt 1)
    if ($Duplicates.Count -gt 0){
        Write-ApplicationLogInfo -Value "Duplicates found."
    } else {
        Write-ApplicationLogInfo -Value "Couldn't find duplicates."
    }

    $DuplicateFileCount = 0
    foreach ($DuplicateGroup in $Duplicates) {
        $DuplicateFileCount += $DuplicateGroup.Count
    }
    Write-ApplicationLogInfo -Value "Finished duplicate finding. Found $DuplicateFileCount files in duplicate groups."

    foreach ($DuplicateGroup in $Duplicates) {
        [PSCustomObject]@{
            Hash      = $DuplicateGroup.Name
            FileCount = $DuplicateGroup.Count
            FilePaths = @($DuplicateGroup.Group.Path)
        }
    }
}

Export-ModuleMember -Function Find-DuplicateFile
