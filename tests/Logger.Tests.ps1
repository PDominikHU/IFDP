BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Core/Logger.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
}

Describe "Write-ApplicationLog" {
    BeforeEach {
    $path = Join-Path $TestDrive 'application.log'

    if (Test-Path $path) {
        Remove-Item $path
    }
}
    It "Creates the report file" {
        $path = Join-Path $TestDrive 'application.log'
        Test-Path -Path $path | Should-BeFalse
        Write-ApplicationLog -Path $TestDrive\application.log -Level "INFO" -Value "Lorem"
        Test-Path -Path $path | Should-BeTrue
    }

    It "Writes one line"{
        $path = Join-Path $TestDrive 'application.log'
        Write-ApplicationLog -Path $TestDrive\application.log -Level "INFO" -Value "Lorem"
        (Get-Content -Path $path).Count | Should-Be 1
    }
}

Describe "Additional application log behavior" {
    BeforeEach {
        Remove-Item -Path $TestDrive/* -Recurse -Force -ErrorAction SilentlyContinue
    }

    It "Creates a missing parent directory" {
        $path = Join-Path (Join-Path $TestDrive "new-logs") "application.log"

        Write-ApplicationLog -Path $path -Level "WARNING" -Value "Folder creation check"

        Test-Path -Path $path | Should-BeTrue
    }

    It "Appends entries with timestamp, level, and message" {
        $path = Join-Path $TestDrive "application.log"

        Write-ApplicationLog -Path $path -Level "INFO" -Value "First entry"
        Write-ApplicationLog -Path $path -Level "ERROR" -Value "Second entry"
        $Lines = Get-Content -Path $path

        $Lines.Count | Should-Be 2
        ($Lines[0] -match '^\[\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\] \[INFO\] First entry$') | Should-BeTrue
        ($Lines[1] -match '^\[\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\] \[ERROR\] Second entry$') | Should-BeTrue
    }

    It "Writes messages through the INFO, WARNING, and ERROR helper functions" {
        $path = Join-Path $TestDrive "application.log"

        Write-ApplicationLogInfo -Path $path -Value "Info helper"
        Write-ApplicationLogWarning -Path $path -Value "Warning helper"
        Write-ApplicationLogError -Path $path -Value "Error helper"
        $Lines = Get-Content -Path $path

        $Lines.Count | Should-Be 3
        ($Lines[0] -match '\[INFO\] Info helper$') | Should-BeTrue
        ($Lines[1] -match '\[WARNING\] Warning helper$') | Should-BeTrue
        ($Lines[2] -match '\[ERROR\] Error helper$') | Should-BeTrue
    }
}
