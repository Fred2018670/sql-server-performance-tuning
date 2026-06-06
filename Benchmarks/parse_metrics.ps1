# ========================================================================
# Project: StackOverflow-QueryTuner
# Path: benchmarks/parse_metrics.ps1
# Purpose: Automatically extract SQL Server STATISTICS IO & TIME from text
# ========================================================================

param (
    [string]$InputText = (Get-Clipboard) # Defaults to parsing whatever text you have copied!
)

Write-Host "--- SQL Server Performance Metrics Parser ---" -ForegroundColor Cyan

# Regex patterns to capture key database engine metrics
$ioPattern   = "Table '(.+?)'.*?Scan count (\d+), logical reads (\d+)"
$timePattern = "SQL Server Execution Times:.*?CPU time = (\d+) ms,\s+elapsed time = (\d+) ms"

$Results = [System.Collections.Generic.List[PSCustomObject]]::new()

# Split input text into lines and parse
$Lines = $InputText -split "`n"
foreach ($Line in $Lines) {
    if ($Line -match $ioPattern) {
        $Results.Add([PSCustomObject]@{
            MetricType   = "I/O"
            TargetObject = $Matches[1]
            ScanCount    = $Matches[2]
            LogicalReads = $Matches[3]
            CPUMs        = $null
            ElapsedMs    = $null
        })
    }
    elseif ($Line -match $timePattern) {
        $Results.Add([PSCustomObject]@{
            MetricType   = "Execution Time"
            TargetObject = "CPU Engine"
            ScanCount    = $null
            LogicalReads = $null
            CPUMs        = $Matches[1]
            ElapsedMs    = $Matches[2]
        })
    }
}

# Display the parsed metrics in a clean, professional CLI table
if ($Results.Count -gt 0) {
    $Results | Format-Table -AutoSize
    Write-Host "[Success] Metrics extracted successfully. Ready to log to benchmark_results.csv." -ForegroundColor Green
} else {
    Write-Warning "No standard STATISTICS IO or TIME metrics found. Ensure you copied the raw SSMS text."
}
