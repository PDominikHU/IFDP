Import-Module (Join-Path $PSScriptRoot "../Core/Logger.psm1")
function Get-ScannedFile {
    <#
    .SYNOPSIS
    Lists files directly inside a directory.

    .DESCRIPTION
    Returns file metadata objects for files in the supplied directory. The scan
    is not recursive; files in child directories are not included.

    .PARAMETER Path
    Directory to scan.

    .OUTPUTS
    PSCustomObject with Name, Length, LastWriteTime, Extension, and FullName properties.

    .EXAMPLE
    Get-ScannedFile -Path "C:\Data"
    #>
    [CmdletBinding()]
    param (
       [Parameter(Mandatory=$true)][string]$Path
    )
    Write-ApplicationLogInfo -Value "File scanning started: $Path"
    try {
        $File = Get-ChildItem -Path $Path -File -ErrorAction Stop
    }
    catch {
        Write-ApplicationLogError -Value "File scanning failed: $($_.Exception.Message)"
        throw
    }

    if ($null -eq $File){
        Write-ApplicationLogWarning -Value "Folder was empty."
        return
    }
    $FileCount = $File.Count
    $FileObjects = ConvertTo-FileObject -File $File
    Write-ApplicationLogInfo -Value "File scanning completed. Found $FileCount file(s)"
    $FileObjects
}
function ConvertTo-FileObject {
    param (
       [Parameter(Mandatory=$true)][object]$File
    )
    $File | ForEach-Object -Process {
        $FileObject = [PSCustomObject]@{
            Name = $_.Name
            Length = $_.Length
            LastWriteTime = $_.LastWriteTime
            Extension = $_.Extension
            FullName = $_.FullName
        }
        $FileObject
    }
}

Export-ModuleMember -Function Get-ScannedFile
