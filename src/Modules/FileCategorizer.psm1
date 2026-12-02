Import-Module (Join-Path $PSScriptRoot "../Core/Logger.psm1")
function Get-FileCategory {
    <#
    .SYNOPSIS
    Assigns a configured category to each file object.

    .DESCRIPTION
    Reads extension-to-category mappings from config/file-categories.json and
    adds a Category property to each input object. Unmatched extensions receive
    the category Other. The function returns the updated objects.

    .PARAMETER Files
    One or more file objects with an Extension property.

    .OUTPUTS
    PSCustomObject with the original file properties and a Category property.

    .EXAMPLE
    $files = Get-ScannedFile -Path "C:\Data"
    Get-FileCategory -Files $files
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)][object]$Files
    )
    Write-ApplicationLogInfo -Value "Trying to read categories config."
    $DefaultPath = Join-Path $PSScriptRoot "../../config/file-categories.json"
    try {
        $JsonValue = Get-Content $DefaultPath -Raw | ConvertFrom-Json -ErrorAction Stop
    }
    catch {
        Write-ApplicationLogError -Value "Categories config couldn't be read."
        throw
    }
    $Categories = $JsonValue.PSObject.Properties
    Write-ApplicationLogInfo -Value "Categories config successfully read."

    Write-ApplicationLogInfo -Value "File categorization started"
    try {
        foreach ($File in $Files){
            $File | Add-Member -MemberType NoteProperty -Name "Category" -Value "Other" -Force
            foreach ($Category in $Categories){
                if ($File.Extension -in $Category.Value){
                    $File | Add-Member -MemberType NoteProperty -Name "Category" -Value $Category.Name -Force
                    break
                }
            }
        }
    }
    catch {
        Write-ApplicationLogError -Value "Categorization failed."
        throw
    }
    $CategoryCount = $Files.Count
    Write-ApplicationLogInfo -Value "Categorization completed. Processed: $CategoryCount files(s)"
    $Files
}

Export-ModuleMember -Function Get-FileCategory
