BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/DuplicateFinder.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileScanner.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
}

Describe "Find-DuplicateFiles"{
    BeforeEach {
        Remove-Item -Path $TestDrive/* -Recurse -Force
    }
    It "Two files with the same HASH" {
        New-Item -Path $TestDrive -Name "Test.txt" -ItemType File
        Set-Content -Path $TestDrive/Test.txt -Value "Vmi"
        New-Item -Path $TestDrive -Name "Test2.txt" -ItemType File
        Set-Content -Path $TestDrive/Test2.txt -Value "Vmi"
        New-Item -Path $TestDrive -Name "Test3.txt" -ItemType File
        Set-Content -Path $TestDrive/Test3.txt -Value "Vmimas"

        $ReturnValue = Get-Files -Path $TestDrive
        $DupReturn = Find-DuplicateFiles -Files $ReturnValue
        $DupReturn.Count | Should-Be 2
    }
    It "No duplicates found"{
        New-Item -Path $TestDrive -Name "Test.txt" -ItemType File
        Set-Content -Path $TestDrive/Test.txt -Value "Vmim"
        New-Item -Path $TestDrive -Name "Test2.txt" -ItemType File
        Set-Content -Path $TestDrive/Test2.txt -Value "Vmi"
        New-Item -Path $TestDrive -Name "Test3.txt" -ItemType File
        Set-Content -Path $TestDrive/Test3.txt -Value "Vmimas"
        
        $ReturnValue = Get-Files -Path $TestDrive
        $DupReturn = Find-DuplicateFiles -Files $ReturnValue
        $DupReturn.Count | Should-Be 0
    }
}