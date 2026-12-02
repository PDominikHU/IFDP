BeforeAll {
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileOrganizer.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileScanner.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Modules/FileCategorizer.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
    $ModulePath = Join-Path $PSScriptRoot "../src/Core/Validator.psm1"
    Import-Module $ModulePath -Force -ErrorAction Stop
}

Describe "Move-OrganizedFile"{
    BeforeEach {
        Remove-Item -Path $TestDrive/* -Recurse -Force
    }
    It "Organized folder created if not already."{
        New-Item -Path $TestDrive -Name "Test.pdf" -ItemType File
        $ReturnValue = Get-ScannedFile -Path $TestDrive
        if ($null -ne $ReturnValue) {
            $CategoryReturn = Get-FileCategory -Files $ReturnValue
            Move-OrganizedFile -Files $CategoryReturn -Destination $TestDrive
        }
        Test-ValidFolder -Path $TestDrive/Organized | Should-BeTrue
    }
    It "Documents folder should be crated inside Organized"{
        New-Item -Path $TestDrive -Name "Test.pdf" -ItemType File
        $ReturnValue = Get-ScannedFile -Path $TestDrive
        if ($null -ne $ReturnValue) {
            $CategoryReturn = Get-FileCategory -Files $ReturnValue
            Move-OrganizedFile -Files $CategoryReturn -Destination $TestDrive
        }
        Test-ValidFolder -Path $TestDrive/Organized/Documents | Should-BeTrue
    }
}

Describe "Organize and rollback file operations" {
    BeforeEach {
        Remove-Item -Path $TestDrive/* -Recurse -Force -ErrorAction SilentlyContinue
    }

    It "Moves a file and records its original and destination paths" {
        New-Item -Path $TestDrive -Name "MoveMe.pdf" -ItemType File | Out-Null
        $Files = Get-ScannedFile -Path $TestDrive
        $CategorizedFiles = Get-FileCategory -Files $Files

        Move-OrganizedFile -Files $CategorizedFiles -Destination $TestDrive

        Test-Path -LiteralPath (Join-Path $TestDrive "MoveMe.pdf") | Should-BeFalse
        Test-Path -LiteralPath (Join-Path $TestDrive "Organized/Documents/MoveMe.pdf") | Should-BeTrue
        $HistoryPath = Join-Path $TestDrive "Organized/.undo.json"
        $History = @(Get-Content -LiteralPath $HistoryPath -Raw | ConvertFrom-Json)
        $History[0].Source | Should-Be (Join-Path $TestDrive "MoveMe.pdf")
        $History[0].Destination | Should-Be (Join-Path $TestDrive "Organized/Documents/MoveMe.pdf")
    }

    It "Does not move files or create folders with WhatIf" {
        New-Item -Path $TestDrive -Name "Preview.pdf" -ItemType File | Out-Null
        $Files = Get-ScannedFile -Path $TestDrive
        $CategorizedFiles = Get-FileCategory -Files $Files

        Move-OrganizedFile -Files $CategorizedFiles -Destination $TestDrive -WhatIf

        Test-Path -LiteralPath (Join-Path $TestDrive "Preview.pdf") | Should-BeTrue
        Test-Path -LiteralPath (Join-Path $TestDrive "Organized") | Should-BeFalse
    }

    It "Rollback restores the moved file" {
        New-Item -Path $TestDrive -Name "RestoreMe.pdf" -ItemType File | Out-Null
        $Files = Get-ScannedFile -Path $TestDrive
        $CategorizedFiles = Get-FileCategory -Files $Files
        Move-OrganizedFile -Files $CategorizedFiles -Destination $TestDrive

        Undo-OrganizedFile -Destination $TestDrive -Confirm:$false

        Test-Path -LiteralPath (Join-Path $TestDrive "RestoreMe.pdf") | Should-BeTrue
        Test-Path -LiteralPath (Join-Path $TestDrive "Organized/Documents/RestoreMe.pdf") | Should-BeFalse
    }

    It "Does not restore files with WhatIf" {
        New-Item -Path $TestDrive -Name "PreviewRollback.pdf" -ItemType File | Out-Null
        $Files = Get-ScannedFile -Path $TestDrive
        $CategorizedFiles = Get-FileCategory -Files $Files
        Move-OrganizedFile -Files $CategorizedFiles -Destination $TestDrive

        Undo-OrganizedFile -Destination $TestDrive -WhatIf

        Test-Path -LiteralPath (Join-Path $TestDrive "PreviewRollback.pdf") | Should-BeFalse
        Test-Path -LiteralPath (Join-Path $TestDrive "Organized/Documents/PreviewRollback.pdf") | Should-BeTrue
    }

    It "Does not overwrite a file at the original path during rollback" {
        New-Item -Path $TestDrive -Name "Collision.pdf" -ItemType File | Out-Null
        Set-Content -Path (Join-Path $TestDrive "Collision.pdf") -Value "original content"
        $Files = Get-ScannedFile -Path $TestDrive
        $CategorizedFiles = Get-FileCategory -Files $Files
        Move-OrganizedFile -Files $CategorizedFiles -Destination $TestDrive

        Set-Content -Path (Join-Path $TestDrive "Collision.pdf") -Value "new content"
        Undo-OrganizedFile -Destination $TestDrive -Confirm:$false

        (Get-Content -Path (Join-Path $TestDrive "Collision.pdf") -Raw).Trim() | Should-Be "new content"
        Test-Path -LiteralPath (Join-Path $TestDrive "Organized/Documents/Collision.pdf") | Should-BeTrue
    }
}
