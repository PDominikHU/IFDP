# Intelligent File & Data Processor

List files, categorize them, find duplicates, organize files, restore an organization, and export reports with PowerShell.

## Requirements

- PowerShell
- Pester for tests

## Usage

```powershell
.\Start.ps1 -Path <path> -Operation <operation>
```

`Path` is the folder to process. The scanner currently processes files directly inside that folder, not files in subfolders.

`Operation` can be one of:

| Operation        | Description                                          |
| ---------------- | ---------------------------------------------------- |
| `Scan`           | Lists files in the selected folder.                  |
| `Categorize`     | Assigns a category to each file.                     |
| `FindDuplicates` | Finds files with matching content hashes.            |
| `Organize`       | Moves files into category folders under `Organized`. |
| `Rollback`       | Restores files moved by `Organize`.                  |
| `Report`         | Creates and exports a summary report.                |

Some examples:

```powershell
.\Start.ps1 -Path .\src -Operation Scan
.\Start.ps1 -Path .\src -Operation Categorize
.\Start.ps1 -Path .\src -Operation FindDuplicates
.\Start.ps1 -Path .\src -Operation Organize
.\Start.ps1 -Path .\src -Operation Organize -WhatIf
.\Start.ps1 -Path .\src -Operation Rollback -WhatIf
.\Start.ps1 -Path .\src -Operation Rollback
.\Start.ps1 -Path .\src -Operation Report
.\Start.ps1 -Path .\src -Operation Report -Format HTML -FileOutput .\report.html
.\Start.ps1 -Path .\src -Operation Report -Format CSV -FileOutput .\report.csv -WhatIf
.\Start.ps1 -Path .\src -Operation Scan -Verbose
```

For `Report`, `Format` accepts `JSON`, `CSV`, or `HTML` and defaults to `JSON`. `FileOutput` defaults to `report.json`. Relative output paths are resolved from the current PowerShell working directory. `-WhatIf` previews report creation without writing or replacing the report file.

JSON and HTML include overall statistics and category statistics. CSV contains the per-category rows.

`Organize` stores each original and organized file path in `Organized/.undo.json`. Run `Rollback` with the same folder path to restore the moved files. Empty category folders and the rollback history file remain. Rollback skips files if the original path is already occupied. Use `-WhatIf` to preview the restore.

Add `-Verbose` to display details about module loading, validation, the selected operation, and its elapsed time. The launcher sets `$LASTEXITCODE` to `0` after a successful operation and `1` when an operation fails. Failures still produce a PowerShell error, so they remain visible in the console.

`FindDuplicates` returns one object per duplicate-content group with its hash, file count, and file paths. Each operation's elapsed time is written to the application log in milliseconds. The selected input directory must be readable; `Organize` and `Rollback` also require write access. For `Report`, the output directory must already exist and be writable.

## Config

There is a config file located `config/file-categories.json` where you can change what file extension goes in which category.

## Test

### Pester test

```powershell
Invoke-Pester ./tests
```

### PSScriptAnalyzer

```powershell
Invoke-ScriptAnalyzer -Path . -Recurse
```
