function Export-FileReport {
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
            Set-Content -Path $FileOutput -Value $Converted
        }
        'CSV'{
            $Report.Categories | Export-Csv -Path $FileOutput -NoTypeInformation -Delimiter ';'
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
            Set-Content -Path $FileOutput -Value $HTMLReport
        }
    }
}