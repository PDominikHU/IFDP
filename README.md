# Intelligent File & Data Processor

List files, categorize them, find duplicates, organize and make reports with Powershell.

## Requirements

- Powershell
- Pester for tests

## Usage

```powershell
.\Start.ps1 -Path <path> -Operation <operation>
```

path = The folder you want the script to run in.
operation = Choose one from the list:
Scan = List all the files in the folder.
Categorize = Assigns category to each file.
FindDuplicates = Find duplicate files in the folder.
Organize = Move the files into their category folder.
Rollback = Restore files moved by Organize.
Report = Creates a summary report of the files in the selected folder.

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
```

`Organize` stores each original and organized file path in `Organized/.undo.json`. Run `Rollback` with the same folder path to restore the moved files. Empty category folders and the rollback history file remain. Rollback skips files if the original path is already occupied. Use `-WhatIf` to preview the restore.

## Config

There is a config file located `config/file-categories.json` where you can change what file extension goes in which category.
