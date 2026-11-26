BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Core/Validator.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    New-Item -Path "$TestDrive\script.ps1" -ItemType File
}

Describe "Test-ValidPath"{
    It "Returns True when path exits"{
        Test-ValidPath -Path $TestDrive | Should-Be $true
    }
    It "Returns False when path doesn't exits"{
        Test-ValidPath -Path $TestDrive\nemletezomappa | Should-Be $false
    }
}

Describe "Test-ValidFolder"{
    It "Returns True when path is a folder"{
        Test-ValidFolder -Path $TestDrive | Should-Be $true
    }
    It "Returns False when path isn't a folder"{
        Test-ValidFolder -Path $TestDrive\script.ps1 | Should-Be $false
    }
}