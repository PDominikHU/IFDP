BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileScanner.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    New-Item -Path $TestDrive -Name "Test.txt" -ItemType File
    New-Item -Path $TestDrive -Name "Test2.txt" -ItemType File
    New-Item -Path $TestDrive -Name "TestFolder" -ItemType Directory
}

Describe "Get-ScannedFile" {
    It "List all files in a folder"{
        $Test = Get-ScannedFile -Path $TestDrive
        $Test.Count | Should-Be 2
    }
    It "Returns empty result when folder is empty"{
        Get-ScannedFile -Path $TestDrive/TestFolder | Should-BeNull
    }

    It "Returns file information as PowerShell objects" {
        $Files = Get-ScannedFile -Path $TestDrive
        $File = $Files | Where-Object Name -eq "Test.txt"

        $File.Name | Should-Be "Test.txt"
        $File.Extension | Should-Be ".txt"
        $File.FullName | Should-Be (Join-Path $TestDrive "Test.txt")
        ($File.PSObject.Properties.Name -contains "Length") | Should-BeTrue
        ($File.PSObject.Properties.Name -contains "LastWriteTime") | Should-BeTrue
    }

    It "Does not include files inside subfolders" {
        New-Item -Path $TestDrive/TestFolder -Name "Nested.txt" -ItemType File | Out-Null

        $Files = Get-ScannedFile -Path $TestDrive

        ($Files.Name -contains "Nested.txt") | Should-BeFalse
    }
}
