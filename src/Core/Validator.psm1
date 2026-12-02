function Test-ValidPath {
    <#
    .SYNOPSIS
    Checks whether a filesystem path exists.

    .DESCRIPTION
    Returns true for an existing file or directory and false when the path does not exist.

    .PARAMETER Path
    File or directory path to check.

    .OUTPUTS
    System.Boolean

    .EXAMPLE
    Test-ValidPath -Path "C:\Data\report.csv"
    #>
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param (
        [Parameter(Mandatory = $true)][string]$Path
    )

    Test-Path -LiteralPath $Path
}

function Test-ValidFolder {
    <#
    .SYNOPSIS
    Checks whether a path exists and is a directory.

    .DESCRIPTION
    Returns true only when the supplied path is a filesystem directory.

    .PARAMETER Path
    Directory path to check.

    .OUTPUTS
    System.Boolean

    .EXAMPLE
    Test-ValidFolder -Path "C:\Data"
    #>
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param (
        [Parameter(Mandatory = $true)][string]$Path
    )

    Test-Path -LiteralPath $Path -PathType Container
}

function Test-Access {
    <#
    .SYNOPSIS
    Checks whether the current user can read or write a filesystem path.

    .DESCRIPTION
    Performs the requested operation rather than only inspecting ACL entries.
    For a directory write check, it briefly creates and deletes a uniquely named
    probe file. For a file write check, it opens the file for writing without
    changing its contents. Returns false if the path is missing or the operation
    cannot be performed.

    .PARAMETER Path
    Existing file or directory to check.

    .PARAMETER Access
    Operation to check: Read or Write. Defaults to Read.

    .OUTPUTS
    System.Boolean

    .EXAMPLE
    Test-Access -Path "C:\Data" -Access Read

    .EXAMPLE
    Test-Access -Path "C:\Data\report.csv" -Access Write
    #>
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param (
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter()]
        [ValidateSet('Read', 'Write')]
        [string]$Access = 'Read'
    )

    $Stream = $null
    $ProbePath = $null
    $AccessGranted = $false

    try {
        $Item = Get-Item -LiteralPath $Path -Force -ErrorAction Stop

        if ($Access -eq 'Read') {
            if ($Item.PSIsContainer) {
                $null = Get-ChildItem -LiteralPath $Item.FullName -Force -ErrorAction Stop | Select-Object -First 1
            }
            else {
                $ShareMode = [System.IO.FileShare]::ReadWrite -bor [System.IO.FileShare]::Delete
                $Stream = [System.IO.File]::Open(
                    $Item.FullName,
                    [System.IO.FileMode]::Open,
                    [System.IO.FileAccess]::Read,
                    $ShareMode
                )
                $Stream.Dispose()
                $Stream = $null
            }
        }
        elseif ($Item.PSIsContainer) {
            $ProbeName = ".access-check-$([guid]::NewGuid().ToString('N')).tmp"
            $ProbePath = Join-Path $Item.FullName $ProbeName
            $Stream = [System.IO.File]::Open(
                $ProbePath,
                [System.IO.FileMode]::CreateNew,
                [System.IO.FileAccess]::Write,
                [System.IO.FileShare]::None
            )
            $Stream.Dispose()
            $Stream = $null
            [System.IO.File]::Delete($ProbePath)
            $ProbePath = $null
        }
        else {
            $ShareMode = [System.IO.FileShare]::ReadWrite -bor [System.IO.FileShare]::Delete
            $Stream = [System.IO.File]::Open(
                $Item.FullName,
                [System.IO.FileMode]::Open,
                [System.IO.FileAccess]::Write,
                $ShareMode
            )
            $Stream.Dispose()
            $Stream = $null
        }

        $AccessGranted = $true
    }
    catch {
        $AccessGranted = $false
    }
    finally {
        if ($null -ne $Stream) {
            $Stream.Dispose()
        }

        if ($null -ne $ProbePath -and (Test-Path -LiteralPath $ProbePath -PathType Leaf)) {
            try {
                [System.IO.File]::Delete($ProbePath)
            }
            catch {
                $AccessGranted = $false
            }
        }
    }

    $AccessGranted
}

Export-ModuleMember -Function Test-ValidPath, Test-ValidFolder, Test-Access
