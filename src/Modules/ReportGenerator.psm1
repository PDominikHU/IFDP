Import-Module (Join-Path $PSScriptRoot "../Core/Logger.psm1")
function Get-FileReport {
    <#
    .SYNOPSIS
    Builds summary statistics from categorized file objects.

    .DESCRIPTION
    Calculates total file count and size, generation time, and file count and
    size for each category. Returns the report as a PowerShell object.

    .PARAMETER Files
    One or more file objects with Length and Category properties.

    .OUTPUTS
    PSCustomObject with TotalFiles, TotalSize, GeneratedAt, and Categories properties.

    .EXAMPLE
    $files = Get-FileCategory -Files (Get-ScannedFile -Path "C:\Data")
    Get-FileReport -Files $files
    #>
    [CmdletBinding()]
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

Export-ModuleMember -Function Get-FileReport
