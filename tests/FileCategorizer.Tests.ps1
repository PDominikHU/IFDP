BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileCategorizer.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileScanner.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
}

Describe "Get-FileCategory" {
     BeforeEach {
        Remove-Item -Path $TestDrive/* -Recurse -Force
     }
    It "Should get the Category Document"{
        New-Item -Path $TestDrive -Name "Test.pdf" -ItemType File
        $ReturnValue = Get-Files -Path $TestDrive
        $ReturnFromCategorizer = Get-FileCategory -Files $ReturnValue
        $ReturnFromCategorizer.Category | Should-Be "Documents"
    }

    It "Should get the Category Other"{
        New-Item -Path $TestDrive -Name "Test4.xyz" -ItemType File
        $ReturnValue = Get-Files -Path $TestDrive
        $ReturnFromCategorizer = Get-FileCategory -Files $ReturnValue
        $ReturnFromCategorizer.Category | Should-Be "Other"
    }
}