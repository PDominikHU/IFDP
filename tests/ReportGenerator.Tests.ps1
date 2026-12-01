BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/ReportGenerator.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileScanner.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileCategorizer.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
}

Describe "New-FileReport"{
    It "Count all files" {
        New-Item -Path $TestDrive -Name "Test.txt" -ItemType File
        New-Item -Path $TestDrive -Name "Test.pdf" -ItemType File
        $ReturnValue = Get-Files -Path $TestDrive
        if ($null -ne $ReturnValue) {
            $CategoryReturn = Get-FileCategory -Files $ReturnValue
            $Report = New-FileReport -Files $CategoryReturn
            $Report.TotalFiles | Should-Be 2
        }
    }
}