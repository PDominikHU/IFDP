BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/DuplicateFinder.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileScanner.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
}

Describe "Find-DuplicateFile"{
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

        $ReturnValue = Get-ScannedFile -Path $TestDrive
        $DupReturn = @(Find-DuplicateFile -Files $ReturnValue)
        $DupReturn.Count | Should-Be 1
        $DupReturn[0].FileCount | Should-Be 2
        $DupReturn[0].FilePaths.Count | Should-Be 2
    }
    It "No duplicates found"{
        New-Item -Path $TestDrive -Name "Test.txt" -ItemType File
        Set-Content -Path $TestDrive/Test.txt -Value "Vmim"
        New-Item -Path $TestDrive -Name "Test2.txt" -ItemType File
        Set-Content -Path $TestDrive/Test2.txt -Value "Vmi"
        New-Item -Path $TestDrive -Name "Test3.txt" -ItemType File
        Set-Content -Path $TestDrive/Test3.txt -Value "Vmimas"

        $ReturnValue = Get-ScannedFile -Path $TestDrive
        $DupReturn = @(Find-DuplicateFile -Files $ReturnValue)
        $DupReturn.Count | Should-Be 0
    }

    It "Returns both paths for files with matching content" {
        New-Item -Path $TestDrive -Name "First.txt" -ItemType File | Out-Null
        Set-Content -Path (Join-Path $TestDrive "First.txt") -Value "same content"
        New-Item -Path $TestDrive -Name "Second.txt" -ItemType File | Out-Null
        Set-Content -Path (Join-Path $TestDrive "Second.txt") -Value "same content"

        $Files = Get-ScannedFile -Path $TestDrive
        $Duplicates = @(Find-DuplicateFile -Files $Files)

        $Duplicates.Count | Should-Be 1
        $Duplicates[0].FileCount | Should-Be 2
        ($Duplicates[0].FilePaths -contains (Join-Path $TestDrive "First.txt")) | Should-BeTrue
        ($Duplicates[0].FilePaths -contains (Join-Path $TestDrive "Second.txt")) | Should-BeTrue
    }
}
