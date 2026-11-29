BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileScanner.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
}

Describe "Scan-Files" {
    It "List all files" {
        Scan-Files -path $TestDrive
    }

}