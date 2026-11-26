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
        Write-ApplicationLog -Path $TestDrive\application.log -CriticalLevel "INFO" -Value "Lorem"
        Test-Path -Path $path | Should-BeTrue
    }

    It "Writes one line"{
        $path = Join-Path $TestDrive 'application.log'
        Write-ApplicationLog -Path $TestDrive\application.log -CriticalLevel "INFO" -Value "Lorem"
        (Get-Content -Path $path).Count | Should-Be 1
    }

}

Describe "Write-ApplicationLogInfo" {

}

Describe "Write-ApplicationLogWarning" {

}

Describe "Write-ApplicationLogError" {

}