BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/ReportGenerator.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileScanner.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileCategorizer.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
}

Describe "Get-FileReport"{
    It "Count all files" {
        New-Item -Path $TestDrive -Name "Test.txt" -ItemType File
        New-Item -Path $TestDrive -Name "Test.pdf" -ItemType File
        $ReturnValue = Get-ScannedFile -Path $TestDrive
        if ($null -ne $ReturnValue) {
            $CategoryReturn = Get-FileCategory -Files $ReturnValue
            $Report = Get-FileReport -Files $CategoryReturn
            $Report.TotalFiles | Should-Be 2
        }
    }

    It "Calculates total size and per-category statistics" {
        $Files = @(
            [PSCustomObject]@{ Name = "a.txt"; Length = 10; Category = "Documents" }
            [PSCustomObject]@{ Name = "b.pdf"; Length = 15; Category = "Documents" }
            [PSCustomObject]@{ Name = "c.png"; Length = 7; Category = "Images" }
        )

        $Report = Get-FileReport -Files $Files

        $Report.TotalFiles | Should-Be 3
        $Report.TotalSize | Should-Be 32
        ($Report.Categories | Where-Object Category -eq "Documents").FileCount | Should-Be 2
        ($Report.Categories | Where-Object Category -eq "Documents").TotalSize | Should-Be 25
        ($Report.Categories | Where-Object Category -eq "Images").FileCount | Should-Be 1
        ($Report.Categories | Where-Object Category -eq "Images").TotalSize | Should-Be 7
        ($null -ne $Report.GeneratedAt) | Should-BeTrue
    }
}
