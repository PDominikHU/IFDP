Import-Module (Join-Path $PSScriptRoot "../Core/Logger.psm1")
function Find-DuplicateFiles {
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

Export-ModuleMember -Function Find-DuplicateFiles