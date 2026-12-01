Import-Module (Join-Path $PSScriptRoot "../Core/Logger.psm1")
function Get-Files {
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

Export-ModuleMember -Function Get-Files