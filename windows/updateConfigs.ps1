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
    Copy-Item $destFile $backupFile
}

# Overwrite copy or create a symlink
try {
    if (Test-Path $destFile) {
        Write-Host "Removing existing file at $destFile..."
        Remove-Item $destFile -Force
    }

    # Option: Use a symlink (if supported)
    Write-Host "Creating symlink to $sourceFile at $destFile..."
    New-Item -ItemType SymbolicLink -Path $destFile -Target $sourceFile -Force
}
catch {
    Write-Host "Symlink creation failed. Falling back to copy."
    Write-Host "Copying $sourceFile to $destFile..."
    Copy-Item $sourceFile $destFile -Force
}

Write-Host "Update completed successfully!"

