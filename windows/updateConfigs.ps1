<<<<<<< HEAD
# Set this if not already set.
$dotfilesRepoPath = 'C:\Users\Brian\workspace\Dotfiles\windows'

# Make a backup just in case something goes wrong
Copy-Item -Path $HOME\.config -Destination $dotfilesRepoPath\backup\.config -Recurse -Force

# Overwrite the home config with the new changes
Copy-Item -Path $dotfilesRepoPath\.config -Destination $HOME\.config -Recurse -Force
=======
# Paths
$sourceFile = "$HOME\workspace\Dotfiles\windows\brian.omp.json"
$destFile = "$HOME\.config\powershell\brian.omp.json"
$backupDir = "$HOME\workspace\Dotfiles\backup\windows"

# Ensure the backup directory exists
if (-not (Test-Path $backupDir)) {
    Write-Host "Creating backup directory at $backupDir..."
    New-Item -ItemType Directory -Path $backupDir -Force
}

# Backup the destination file if it exists
if (Test-Path $destFile) {
    $timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $backupFile = Join-Path $backupDir "brian.omp.$timestamp.json"

    if (-not (Test-Path $backupFile)) {
        Write-Host "Backing up current file to $backupFile..."
        Copy-Item $destFile $backupFile -Force
    }
}

# Check if the destination exists
$destExists = Test-Path $destFile
$isSymlink = $false

# If the destination exists, check if it's a symlink
if ($destExists) {
    $item = Get-Item $destFile
    if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
        $isSymlink = $true
    }
}

# Handle the different scenarios
if (-not $destExists) {
    Write-Host "Destination file not found. Creating symlink from $sourceFile to $destFile..."
    try {
        New-Item -ItemType SymbolicLink -Path $destFile -Target $sourceFile -Force
        Write-Host "Symlink created successfully!"
    }
    catch {
        Write-Warning "Symlink creation failed. Falling back to copying the file."
        Copy-Item $sourceFile $destFile -Force
    }
}
elseif (-not $isSymlink) {
    Write-Host "Destination exists but is not a symlink. No changes made."
} 
else {
    Write-Host "Symlink already exists. No changes made."
}

Write-Host "Update process completed!"

>>>>>>> 1_shell_theme
