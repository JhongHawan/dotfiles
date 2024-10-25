# Paths
$sourceFile = "$HOME\workspace\Dotfiles\windows\brian.omp.json"
$destFile = "$HOME\.config\powershell\brian.omp.json"
$backupDir = "$HOME\workspace\Dotfiles\backup\windows"

# Ensure the backup directory exists
if (-not (Test-Path $backupDir)) {
    Write-Host "Creating backup directory at $backupDir..."
    New-Item -ItemType Directory -Path $backupDir -Force
}

# Backup the current destination file, if it exists
if (Test-Path $destFile) {
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $backupFile = Join-Path $backupDir "brian.omp.$timestamp.json"
    Write-Host "Backing up current file to $backupFile..."
    Copy-Item $destFile $backupFile -Force
}

# Try to create a symlink, fallback to copy if symlink fails
try {
    if (Test-Path $destFile) {
        Write-Host "Removing existing file at $destFile..."
        Remove-Item $destFile -Force
    }

    Write-Host "Creating a hard symlink (or junction) to $sourceFile..."
    New-Item -ItemType HardLink -Path $destFile -Target $sourceFile
}
catch {
    Write-Warning "Symlink creation failed. Falling back to copying the file."
    Copy-Item $sourceFile $destFile -Force
}

Write-Host "Update completed successfully!"

