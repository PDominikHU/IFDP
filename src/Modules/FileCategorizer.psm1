function Get-FileCategory {
    param (
        [Parameter(Mandatory=$true)][object]$Files
    )
    $DefaultPath = Join-Path $PSScriptRoot "../../config/file-categories.json"
    $JsonValue = Get-Content $DefaultPath -Raw | ConvertFrom-Json
    $Categories = $JsonValue.PSObject.Properties

    foreach ($File in $Files){
        $File | Add-Member -MemberType NoteProperty -Name "Category" -Value "Other" -Force
        foreach ($Category in $Categories){
            if ($File.Extension -in $Category.Value){
                $File | Add-Member -MemberType NoteProperty -Name "Category" -Value $Category.Name -Force
                break
            } 
        }
    }
    $Files
}