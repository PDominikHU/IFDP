Import-Module (Join-Path $PSScriptRoot "../Core/Logger.psm1")
function New-FileReport {
    param (
        [Parameter(Mandatory=$true)][object[]]$Files
    )
    Write-ApplicationLogInfo -Value "Report generating started."
    try {
        $Measured = $Files | Measure-Object -Property Length -Sum
        $Groups = $Files | Group-Object -Property Category
        $CategoryReports = @()
        foreach ($Group in $Groups){
            $CategoryMeasured = $Group.Group | Measure-Object -Property Length -Sum
            $CategoryObject = [PSCustomObject]@{
                Category = $Group.Name
                FileCount = $Group.Count
                TotalSize = $CategoryMeasured.Sum
            }
            $CategoryReports += $CategoryObject
        }
        $ReportObject = [PSCustomObject]@{
            TotalFiles = $Measured.Count
            TotalSize = $Measured.Sum
            GeneratedAt = Get-Date
            Categories = $CategoryReports
        }
        Write-ApplicationLogInfo -Value "Report generated successfully"
        $ReportObject
    }
    catch {
         Write-ApplicationLogError -Value "Report generation failed: $($_.Exception.Message)"
        throw
    }
}

Export-ModuleMember -Function New-FileReport