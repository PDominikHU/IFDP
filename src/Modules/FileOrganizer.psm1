Import-Module (Join-Path $PSScriptRoot "../Core/Logger.psm1")
Import-Module (Join-Path $PSScriptRoot "../Core/Validator.psm1")
function Move-OrganizedFiles {
    param (
        [Parameter(Mandatory=$true)][object[]]$Files,
        [Parameter(Mandatory=$true)][string]$Destination
    )
    $OrganizedPath = Join-Path $Destination "Organized"
    if (-not (Test-ValidPath -Path $OrganizedPath)){
        $null = New-Item -Path $Destination -Name "Organized" -ItemType Directory
        }

    foreach ($File in $Files){
        $CategoryPath = Join-Path $OrganizedPath $File.Category
        
        if (-not (Test-ValidPath -Path $CategoryPath)){
           $null = New-Item -Path $OrganizedPath -Name $File.Category -ItemType Directory
        }
    }

    foreach ($File in $Files) {
    $CategoryPath = Join-Path $OrganizedPath $File.Category
    $TargetPath = Join-Path $CategoryPath $File.Name

    if (Test-ValidPath -Path $TargetPath) {
        Write-ApplicationLogWarning -Value "File already exists, skipping: $TargetPath"
        continue
    }

    Move-Item -Path $File.FullName -Destination $CategoryPath -ErrorAction Stop
}
}