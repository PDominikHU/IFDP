Import-Module (Join-Path $PSScriptRoot "../Core/Logger.psm1")
Import-Module (Join-Path $PSScriptRoot "../Core/Validator.psm1")
function Move-OrganizedFiles {
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
    param (
        [Parameter(Mandatory = $true)]
        [object[]]$Files,

        [Parameter(Mandatory = $true)]
        [string]$Destination
    )
    $OrganizedPath = Join-Path $Destination "Organized"
    Write-ApplicationLogInfo -Value "File organization started."
    try {
        if (-not (Test-ValidPath -Path $OrganizedPath)) {
            if ($PSCmdlet.ShouldProcess($OrganizedPath, "Create directory")) {
                $null = New-Item -Path $Destination -Name "Organized" -ItemType Directory -ErrorAction Stop
            }
        }
        foreach ($File in $Files) {
            $CategoryPath = Join-Path $OrganizedPath $File.Category

            if (-not (Test-ValidPath -Path $CategoryPath)) {
                if ($PSCmdlet.ShouldProcess($CategoryPath, "Create category directory")) {
                    $null = New-Item -Path $OrganizedPath -Name $File.Category -ItemType Directory -ErrorAction Stop
                }
            }
        }
        foreach ($File in $Files) {
            $CategoryPath = Join-Path $OrganizedPath $File.Category
            $TargetPath = Join-Path $CategoryPath $File.Name

            if (Test-ValidPath -Path $TargetPath) {
                Write-ApplicationLogWarning -Value "File already exists, skipping: $TargetPath"
                continue
            }

            if ($PSCmdlet.ShouldProcess($TargetPath, "Move file from $($File.FullName)")) {
                Move-Item -Path $File.FullName -Destination $CategoryPath -ErrorAction Stop
                Write-ApplicationLogInfo -Value "File moved successfully: $($File.FullName) -> $TargetPath"
            }
        }
        Write-ApplicationLogInfo -Value "File organization completed."
    }
    catch {
        Write-ApplicationLogError -Value "File organization failed: $($_.Exception.Message)"
        throw
    }
}
Export-ModuleMember -Function Move-OrganizedFiles
