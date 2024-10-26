# Paths
$backupDir = "$HOME\workspace\Dotfiles\backup\windows\.config"
$sourceDir = "$HOME\workspace\Dotfiles\windows\.config"
$destDir = "$HOME\.config"

# Helper function to log messages with timestamps
function Log {
    param ([string]$message)
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    Write-Host "[$timestamp] $message"
}

# Create a directory if it doesn't exist
function Ensure-Directory {
    param ([string]$path, [string]$name)
    if (-not (Test-Path $path)) {
        Log "Creating $name directory at $path..."
        New-Item -ItemType Directory -Path $path -Force
    } else {
        Log "$name directory already exists. Skipping creation."
    }
}

# Backup a file or folder with a timestamped name
function Backup-Item {
    param ([string]$item, [string]$backupDir)
    $timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $backupName = ($item.Name -replace '\.', ".$timestamp.")
    $backupPath = Join-Path $backupDir $backupName

    if (-not (Test-Path $backupPath)) {
        Log "Backing up $($item.FullName) to $backupPath..."
        Copy-Item $item.FullName $backupPath -Recurse -Force
    } else {
        Log "Backup for $($item.Name) already exists. Skipping backup."
    }
}

# Check if a symlink exists and points to the correct source
function Is-SymlinkValid {
    param ([string]$destPath, [string]$sourcePath)
    if (Test-Path $destPath) {
        $item = Get-Item $destPath
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            $targetPath = [System.IO.Directory]::GetLinkTarget($item.FullName)
            return ($targetPath -eq $sourcePath)
        }
    }
    return $false
}

# Create a symlink or fall back to copying if symlink fails
function Create-SymlinkOrCopy {
    param ([string]$sourcePath, [string]$destPath, [bool]$isDirectory)

    if (Is-SymlinkValid $destPath $sourcePath) {
        Log "Symlink already exists and is valid: $destPath -> $sourcePath. Skipping."
        return
    }

    try {
        $itemType = if ($isDirectory) { "SymbolicLink" } else { "File" }
        Log "Creating $itemType from $sourcePath to $destPath..."
        New-Item -ItemType SymbolicLink -Path $destPath -Target $sourcePath -Force
        Log "Symlink created successfully: $destPath -> $sourcePath"
    }
    catch {
        Log "Symlink creation failed: $($_.Exception.Message). Copying instead."
        Copy-Item $sourcePath $destPath -Recurse -Force
        if (Test-Path $destPath) {
            Log "Item copied successfully: $destPath"
        } else {
            Log "Failed to copy $sourcePath to $destPath."
        }
    }
}

# Main script logic
# Log a message in green and add a new line
Write-Host "`n[INFO]`nUpdate Config is now running..." -ForegroundColor Green

Ensure-Directory $backupDir "Backup"
Ensure-Directory $destDir "Destination"

$items = Get-ChildItem -Path $sourceDir
if ($items.Count -eq 0) {
    Log "No items found in the source directory: $sourceDir"
    exit 1
} else {
    Log "Found $($items.Count) items in the source directory:"
    $items | ForEach-Object { Log " - $_.Name" }
}

foreach ($item in $items) {
    $sourcePath = $item.FullName
    $destPath = Join-Path $destDir $item.Name

    if (Test-Path $destPath) {
        Backup-Item $item $backupDir
    }

    $isDirectory = $item.PSIsContainer
    Create-SymlinkOrCopy $sourcePath $destPath $isDirectory
}

Log "Update process completed!"
