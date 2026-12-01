BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileScanner.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    New-Item -Path $TestDrive -Name "Test.txt" -ItemType File
    New-Item -Path $TestDrive -Name "Test2.txt" -ItemType File
    New-Item -Path $TestDrive -Name "TestFolder" -ItemType Directory
}

Describe "Get-Files" {
    It "List all files in a folder"{
        $Test = Get-Files -Path $TestDrive
        $Test.Count | Should-Be 2
    }
    It "Returns empty result when folder is empty"{
        Get-Files -Path $TestDrive/TestFolder | Should-BeNull
    }
}