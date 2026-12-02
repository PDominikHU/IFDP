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
        $ReturnValue = Get-ScannedFile -Path $TestDrive
        $ReturnFromCategorizer = Get-FileCategory -Files $ReturnValue
        $ReturnFromCategorizer.Category | Should-Be "Documents"
    }

    It "Should get the Category Other"{
        New-Item -Path $TestDrive -Name "Test4.xyz" -ItemType File
        $ReturnValue = Get-ScannedFile -Path $TestDrive
        $ReturnFromCategorizer = Get-FileCategory -Files $ReturnValue
        $ReturnFromCategorizer.Category | Should-Be "Other"
    }

    It "Categorizes multiple known extensions" {
        New-Item -Path $TestDrive -Name "Picture.png" -ItemType File | Out-Null
        New-Item -Path $TestDrive -Name "Script.ps1" -ItemType File | Out-Null
        New-Item -Path $TestDrive -Name "Data.csv" -ItemType File | Out-Null

        $Files = Get-ScannedFile -Path $TestDrive
        $CategorizedFiles = Get-FileCategory -Files $Files

        ($CategorizedFiles | Where-Object Name -eq "Picture.png").Category | Should-Be "Images"
        ($CategorizedFiles | Where-Object Name -eq "Script.ps1").Category | Should-Be "Scripts"
        ($CategorizedFiles | Where-Object Name -eq "Data.csv").Category | Should-Be "Data"
    }
}
