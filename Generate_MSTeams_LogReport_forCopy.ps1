# ==============================================
# Script: Generate Log Verification Report (Extended Timestamps)
# Author: ChatGPT
# Date: 2025-10-15
# Description: Computes hashes and captures full timestamps
#              (creation, last write, last access), file size,
#              and cross-checks with Launcher log timeline.
# ==============================================

# --- CONFIG ---
#$LogFolderPath = "C:\Users\Kagiso.Zama\AppData\Local\Packages\MSTeams_8wekyb3d8bbwe\LocalCache\Microsoft\MSTeams\Logs"
$LogFolderPath = "C:\Users\Kagiso.Zama\Downloads\Logs"
$LauncherLogsPath = $LogFolderPath  # Adjust if Launcher logs are elsewhere
#$ReportOutput = "C:\Users\Kagiso.Zama\Desktop\MSTeams_Log_Verification_Report.csv"
$ReportOutput = "C:\Users\Kagiso.Zama\OneDrive - Adcorp Group\Desktop\MSTeams_Log_Verification_Report_copy_verification.csv"

# --- FUNCTION: Compute SHA256 for a file and capture timestamps ---
function Get-FileHashInfo {
    param([string]$FilePath)

    $file = Get-Item $FilePath
    $hash = Get-FileHash $FilePath -Algorithm SHA256

    return [PSCustomObject]@{
        FileName       = $FilePath
        CreationTime   = $file.CreationTime
        LastWriteTime  = $file.LastWriteTime
        LastAccessTime = $file.LastAccessTime
        ModifiedTime   = $file.LastWriteTime
        FileSizeBytes  = $file.Length
        SHA256Hash     = $hash.Hash
    }
}

# --- STEP 1: Scan log files and compute hashes ---
$LogFiles = Get-ChildItem $LogFolderPath -Recurse | Where-Object { -not $_.PSIsContainer }
$LogReport = @()

foreach ($file in $LogFiles) {
    $LogReport += Get-FileHashInfo -FilePath $file.FullName
}

# --- STEP 2: Optional cross-check with Launcher logs timeline ---
$LauncherLogs = Get-ChildItem $LauncherLogsPath -Filter "Launcher_*.00" | Sort-Object LastWriteTime
$LauncherTimeline = @()

foreach ($launcher in $LauncherLogs) {
    $firstLine = Get-Content $launcher.FullName -TotalCount 1
    if ($firstLine -match "(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d+)") {
        $LauncherTimeline += [PSCustomObject]@{
            LauncherFile   = $launcher.Name
            FirstTimestamp = $matches[1]
            CreationTime   = $launcher.CreationTime
            LastWriteTime  = $launcher.LastWriteTime
            LastAccessTime = $launcher.LastAccessTime
        }
    }
}

# --- STEP 3: Export full report ---
$LogReport | Export-Csv $ReportOutput -NoTypeInformation

Write-Host "Verification report generated successfully at: $ReportOutput"
Write-Host "Launcher timeline snapshot:"
$LauncherTimeline | Format-Table -AutoSize
