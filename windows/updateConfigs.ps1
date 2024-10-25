# Paths
$sourceFile = "$HOME\workspace\Dotfiles\windows\.config\powershell\brian.omp.json"
$destFile = "$HOME\.config\powershell\brian.omp.json"
$backupDir = "$HOME\workspace\Dotfiles\backup\windows"

# Ensure the backup directory exists
if (-not (Test-Path $backupDir)) {
    Write-Host "Creating backup directory at $backupDir..."
    New-Item -ItemType Directory -Path $backupDir -Force
}

# Backup the current destination file if it exists
if (Test-Path $destFile) {
    $timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $backupFile = Join-Path $backupDir "brian.omp.$timestamp.json"

    if (-not (Test-Path $backupFile)) {
        Write-Host "Backing up current file to $backupFile..."
        Copy-Item $destFile $backupFile -Force
    }
}

# Check if the destination is a symlink
$destExists = Test-Path $destFile
$isSymlink = $destExists -and ((Get-Item $destFile).Attributes -band [System.IO.FileAttributes]::ReparsePoint)

if (-not $isSymlink) {
    Write-Host "Creating symlink from $sourceFile to $destFile..."
    try {
        New-Item -ItemType SymbolicLink -Path $destFile -Target $sourceFile -Force
        Write-Host "Symlink created successfully!"
    }
    catch {
        Write-Warning "Symlink creation failed. Falling back to copying the file."
        Copy-Item $sourceFile $destFile -Force
    }
} 
else {
    Write-Host "Symlink or valid file already exists at $destFile. No changes made."
}

Write-Host "Update process completed!"

