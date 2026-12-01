BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileOrganizer.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileScanner.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileCategorizer.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Core/Validator.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
}

Describe "Move-OrganizedFiles"{
    BeforeEach {
        Remove-Item -Path $TestDrive/* -Recurse -Force
    }
    It "Organized folder created if not already."{
        New-Item -Path $TestDrive -Name "Test.pdf" -ItemType File
        $ReturnValue = Get-Files -Path $TestDrive
        if ($null -ne $ReturnValue) {
            $CategoryReturn = Get-FileCategory -Files $ReturnValue
            Move-OrganizedFiles -Files $CategoryReturn -Destination $TestDrive
        }
        Test-ValidFolder -Path $TestDrive/Organized | Should-BeTrue
    }
    It "Documents folder should be crated inside Organized"{
        New-Item -Path $TestDrive -Name "Test.pdf" -ItemType File
        $ReturnValue = Get-Files -Path $TestDrive
        if ($null -ne $ReturnValue) {
            $CategoryReturn = Get-FileCategory -Files $ReturnValue
            Move-OrganizedFiles -Files $CategoryReturn -Destination $TestDrive
        }
        Test-ValidFolder -Path $TestDrive/Organized/Documents | Should-BeTrue
    }
}