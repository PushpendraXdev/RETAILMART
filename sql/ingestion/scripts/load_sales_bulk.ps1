param(
    [Parameter(Mandatory = $true)]
    [string]$SalesFolder,

    [Parameter(Mandatory = $true)]
    [string]$ControlFile,

    [Parameter(Mandatory = $true)]
    [string]$LogFolder
)

$ErrorActionPreference = "Stop"

if (-not $env:RETAILMART_CONNECT) {
    throw "Set `$env:RETAILMART_CONNECT in this PowerShell session before running SQL*Loader."
}

if (-not (Get-Command sqlldr -ErrorAction SilentlyContinue)) {
    throw "sqlldr was not found on PATH. Install/configure Oracle SQL*Loader first."
}

if (-not (Test-Path -LiteralPath $SalesFolder -PathType Container)) {
    throw "Sales folder does not exist: $SalesFolder"
}

if (-not (Test-Path -LiteralPath $ControlFile -PathType Leaf)) {
    throw "Control file does not exist: $ControlFile"
}

New-Item -ItemType Directory -Force -Path $LogFolder | Out-Null

$files = Get-ChildItem -LiteralPath $SalesFolder -Filter "sales_*.csv" -File |
         Sort-Object Name

if ($files.Count -eq 0) {
    throw "No sales_*.csv files found in $SalesFolder"
}

$failed = @()

foreach ($csv in $files) {
    $safeName = [System.IO.Path]::GetFileNameWithoutExtension($csv.Name)
    $logPath = Join-Path $LogFolder ($safeName + ".log")
    $badPath = Join-Path $LogFolder ($safeName + ".bad")

    # Create a temporary control file with this file's path and source filename.
    $ctlText = Get-Content -LiteralPath $ControlFile -Raw
    $ctlText = $ctlText.Replace('__DATA_FILE__', $csv.FullName.Replace('\', '\\'))
    $ctlText = $ctlText.Replace('__SOURCE_FILE__', $csv.Name)

    $tempCtl = Join-Path $env:TEMP ($safeName + "_retailmart.ctl")
    Set-Content -LiteralPath $tempCtl -Value $ctlText -Encoding ASCII

    Write-Host "Loading $($csv.Name) ..."

    try {
        & sqlldr $env:RETAILMART_CONNECT "control=$tempCtl" "log=$logPath" "bad=$badPath"
        $exitCode = $LASTEXITCODE

        if ($exitCode -ne 0) {
            $failed += $csv.Name
            Write-Warning "SQL*Loader returned exit code $exitCode for $($csv.Name). Check $logPath"
        }
    }
    finally {
        Remove-Item -LiteralPath $tempCtl -Force -ErrorAction SilentlyContinue
    }
}

Write-Host ""
Write-Host "Files processed: $($files.Count)"
Write-Host "Files needing review: $($failed.Count)"

if ($failed.Count -gt 0) {
    $failed | ForEach-Object { Write-Host " - $_" }
    throw "One or more files need review. Inspect the per-file SQL*Loader logs and bad files."
}

Write-Host "SQL*Loader completed without a non-zero exit code. Verify loaded row counts in Oracle."
