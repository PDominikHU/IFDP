function Test-ValidPath {
    <#
    .SYNOPSIS
    rovid Lorem
    .DESCRIPTION
    Hosszu Lorem
    .PARAMETER Path
    Path Lorem
    .OUTPUTS
    System.Boolean
    .EXAMPLE
    Test-ValidPath -Path "C:\Users"

    Returns True if path exists, otherwise False.
    #>
    param (
        [Parameter(Mandatory=$true)][string]$Path
    )

    Test-Path -Path $Path
}

function Test-ValidFolder {
      <#
    .SYNOPSIS
    rovid Lorem
    .DESCRIPTION
    Hosszu Lorem
    .PARAMETER Path
    Path Lorem
    .OUTPUTS
    System.Boolean
    .EXAMPLE
    Test-ValidFolder -Path "C:\Users"

    Returns True if path is a folder, otherwise False.
    #>
    param (
        [Parameter(Mandatory=$true)][string]$Path
    )

    Test-Path -Path $Path -PathType Container
}

function Test-Access {
      <#
    .SYNOPSIS
    rovid Lorem
    .DESCRIPTION
    Hosszu Lorem
    .PARAMETER Path
    Path Lorem
    .OUTPUTS
    System.Boolean
    .EXAMPLE
    Test-Access -Path "C:\Users"

    Returns True if user has access to folder, otherwise False.
    #>
    param (
        [Parameter(Mandatory=$true)][string]$Path
    )
    Get-Acl -Path $Path
}

Export-ModuleMember -Function Test-ValidPath, Test-ValidFolder, Test-Access