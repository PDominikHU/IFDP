BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/ReportExporter.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
}

Describe "Export-FileReport" {
    BeforeEach {
        Remove-Item -Path $TestDrive/* -Recurse -Force -ErrorAction SilentlyContinue
    }

    It "Exports the complete report as JSON" {
        $Path = Join-Path $TestDrive "report.json"
        $Report = [PSCustomObject]@{
            TotalFiles = 2
            TotalSize = 42
            GeneratedAt = "2026-01-01T10:00:00"
            Categories = @(
                [PSCustomObject]@{ Category = "Documents"; FileCount = 2; TotalSize = 42 }
            )
        }

        Export-FileReport -Report $Report -Format JSON -FileOutput $Path
        $ExportedReport = Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json

        $ExportedReport.TotalFiles | Should-Be 2
        $ExportedReport.TotalSize | Should-Be 42
        $ExportedReport.Categories[0].Category | Should-Be "Documents"
    }

    It "Does not create an output file with WhatIf" {
        $Path = Join-Path $TestDrive "preview.json"
        $Report = [PSCustomObject]@{
            TotalFiles = 0
            TotalSize = 0
            GeneratedAt = Get-Date
            Categories = @()
        }

        Export-FileReport -Report $Report -Format JSON -FileOutput $Path -WhatIf

        Test-Path -LiteralPath $Path | Should-BeFalse
    }

    It "Exports category rows as semicolon-delimited CSV" {
        $Path = Join-Path $TestDrive "report.csv"
        $Report = [PSCustomObject]@{
            TotalFiles = 1
            TotalSize = 12
            GeneratedAt = Get-Date
            Categories = @(
                [PSCustomObject]@{ Category = "Images"; FileCount = 1; TotalSize = 12 }
            )
        }

        Export-FileReport -Report $Report -Format CSV -FileOutput $Path
        $Rows = @(Import-Csv -LiteralPath $Path -Delimiter ';')

        $Rows.Count | Should-Be 1
        $Rows[0].Category | Should-Be "Images"
        $Rows[0].FileCount | Should-Be "1"
        $Rows[0].TotalSize | Should-Be "12"
    }

    It "Exports an HTML report with summary and category data" {
        $Path = Join-Path $TestDrive "report.html"
        $Report = [PSCustomObject]@{
            TotalFiles = 1
            TotalSize = 12
            GeneratedAt = Get-Date
            Categories = @(
                [PSCustomObject]@{ Category = "Documents"; FileCount = 1; TotalSize = 12 }
            )
        }

        Export-FileReport -Report $Report -Format HTML -FileOutput $Path
        $Html = Get-Content -LiteralPath $Path -Raw

        ($Html.Contains("File Processing Report")) | Should-BeTrue
        ($Html.Contains("Total Files:")) | Should-BeTrue
        ($Html.Contains("Documents")) | Should-BeTrue
    }
}
