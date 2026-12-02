function Export-FileReport {
    <#
    .SYNOPSIS
    Exports a file-processing report to JSON, CSV, or HTML.

    .DESCRIPTION
    Writes the report data to the requested output path. Use -WhatIf to preview
    the export without creating or replacing the output file.

    .PARAMETER Report
    Report object returned by Get-FileReport.

    .PARAMETER Format
    Output format: JSON, CSV, or HTML. Defaults to JSON.

    .PARAMETER FileOutput
    Path of the report file to create or replace.

    .OUTPUTS
    None.

    .EXAMPLE
    Export-FileReport -Report $Report -Format JSON -FileOutput .\report.json

    .EXAMPLE
    Export-FileReport -Report $Report -Format HTML -FileOutput .\report.html -WhatIf
    #>
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
    param (
        [Parameter(Mandatory=$true)][PSCustomObject]$Report,
        [Parameter()]
        [ValidateSet('JSON','CSV','HTML')]
        [string]$Format = "JSON",
        [Parameter(Mandatory=$true)][string]$FileOutput
    )
    switch($Format){
        'JSON'{
            $Converted = $Report | ConvertTo-Json -Depth 5
            if ($PSCmdlet.ShouldProcess($FileOutput, "Write JSON report")) {
                Set-Content -LiteralPath $FileOutput -Value $Converted -ErrorAction Stop
            }
        }
        'CSV'{
            if ($PSCmdlet.ShouldProcess($FileOutput, "Write CSV report")) {
                $Report.Categories | Export-Csv -LiteralPath $FileOutput -NoTypeInformation -Delimiter ';' -ErrorAction Stop
            }
        }
        'HTML'{
            $Header =
            @"
            <h1>File Processing Report</h1>
            <h2>General Statistics</h2>
            <ul>
            <li><strong>Total Files:</strong> $($Report.TotalFiles)</li>
            <li><strong>Total Size:</strong> $($Report.TotalSize) bytes</li>
            <li><strong>Generated At:</strong> $($Report.GeneratedAt)</li>
            </ul>
            <h2>Category Statistics</h2>
"@
            $HTMLReport = $Report.Categories | ConvertTo-Html ` -Title "File Processing Report" ` -PreContent $Header
            if ($PSCmdlet.ShouldProcess($FileOutput, "Write HTML report")) {
                Set-Content -LiteralPath $FileOutput -Value $HTMLReport -ErrorAction Stop
            }
        }
    }
}
