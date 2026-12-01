[CmdletBinding()]
param (
    [Parameter(Mandatory=$true)][string]$Path,
    [Parameter(Mandatory=$true)]
    [ValidateSet('Scan','Categorize','FindDuplicates','Organize','Report')]
    [string]$Operation
)
try {
    Import-Module $PSScriptRoot\Core\Validator.psm1 -ErrorAction Stop
}
catch {
    throw "Couldn't load module Validator.psm1"
}

try {
    Import-Module $PSScriptRoot\Core\Logger.psm1 -ErrorAction Stop
}
catch {
    throw "Couldn't load module Logger.psm1"
}

try {
    Import-Module $PSScriptRoot\Modules\FileScanner.psm1 -ErrorAction Stop
}
catch {
    throw "Couldn't load module FileScanner.psm1"
}

try {
    Import-Module $PSScriptRoot\Modules\FileCategorizer.psm1 -ErrorAction Stop
}
catch {
    throw "Couldn't load module FileCategorizer.psm1"
}

try {
    Import-Module $PSScriptRoot\Modules\DuplicateFinder.psm1 -ErrorAction Stop
}
catch {
    throw "Couldn't load module DuplicateFinder.psm1"
}

try {
    Import-Module $PSScriptRoot\Modules\FileOrganizer.psm1 -ErrorAction Stop
}
catch {
    throw "Couldn't load module FileOrganizer.psm1"
}

try {
    Import-Module $PSScriptRoot\Modules\ReportGenerator.psm1 -ErrorAction Stop
}
catch {
    throw "Couldn't load module ReportGenerator.psm1"
}


if (-not (Test-ValidPath -Path $Path)) {
    throw "Path does not exist: $Path"
}

if (-not (Test-ValidFolder -Path $Path)) {
    throw "Path is not a directory: $Path"
}

switch ($Operation) {
    'Scan' {
        Get-Files -Path $Path
    }

    'Categorize' {
        $ReturnValue = Get-Files -Path $Path
        if ($null -ne $ReturnValue) {
            Get-FileCategory -Files $ReturnValue
        }
    }

    'FindDuplicates' {
        $ReturnValue = Get-Files -Path $Path
        if ($null -ne $ReturnValue) {
            Find-DuplicateFiles -Files $ReturnValue
        }
    }

    'Organize' {
        $ReturnValue = Get-Files -Path $Path
        if ($null -ne $ReturnValue) {
            $CategoryReturn = Get-FileCategory -Files $ReturnValue
            Move-OrganizedFiles -Files $CategoryReturn -Destination $Path
        }
    }

    'Report' {
        $ReturnValue = Get-Files -Path $Path
        if ($null -ne $ReturnValue) {
            $CategoryReturn = Get-FileCategory -Files $ReturnValue
            New-FileReport -Files $CategoryReturn
        }
    }
}
