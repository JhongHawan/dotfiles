# Paths
$sourceDir = "$HOME\workspace\Dotfiles\windows\.config"
$destDir = "$HOME\.config"
$backupDir = "$HOME\workspace\Dotfiles\backup\windows"

# Log function to format output with timestamps
function Log {
    param ([string]$message)
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    Write-Host "[$timestamp] $message"
}

# Ensure the backup directory exists
if (-not (Test-Path $backupDir)) {
    Log "Creating backup directory at $backupDir..."
    New-Item -ItemType Directory -Path $backupDir -Force
} else {
    Log "Backup directory already exists. Skipping creation."
}

# Ensure the destination directory exists
if (-not (Test-Path $destDir)) {
    Log "Creating destination directory at $destDir..."
    New-Item -ItemType Directory -Path $destDir -Force
} else {
    Log "Destination directory already exists. Skipping creation."
}

# Get all items (files and folders) in the source directory
$items = Get-ChildItem -Path $sourceDir
if ($items.Count -eq 0) {
    Log "No items found in the source directory: $sourceDir"
    exit 1
} else {
    Log "Found $($items.Count) items in the source directory:"
    $items | ForEach-Object { Log " - $_.Name" }
}

# Process each item (file or folder) in the source directory
$items | ForEach-Object {
    $sourceItem = $_.FullName
    $destItem = Join-Path $destDir $_.Name

    # Backup the destination item if it exists
    if (Test-Path $destItem) {
        $timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
        $backupItem = Join-Path $backupDir ($_.Name -replace '\.', ".$timestamp.")

        if (-not (Test-Path $backupItem)) {
            Log "Backing up $destItem to $backupItem..."
            Copy-Item $destItem $backupItem -Recurse -Force
        } else {
            Log "Backup already exists for $destItem. Skipping backup."
        }
    }

    # Check if the destination is a symlink
    $isSymlink = $false
    if (Test-Path $destItem) {
        $item = Get-Item $destItem
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            $isSymlink = $true
        }
    }

    # Handle symlink creation or fallback to copying
    if (-not (Test-Path $destItem) -or (-not $isSymlink)) {
        Log "Creating symlink from $sourceItem to $destItem..."
        try {
            if ($_.PSIsContainer) {
                # Create a symlink for a directory
                New-Item -ItemType SymbolicLink -Path $destItem -Target $sourceItem -Force
            } else {
                # Create a symlink for a file
                New-Item -ItemType SymbolicLink -Path $destItem -Target $sourceItem -Force
            }
            Log "Symlink created successfully: $destItem -> $sourceItem"
        }
        catch {
            Log "Symlink creation failed. Copying $sourceItem to $destItem instead."
            Copy-Item $sourceItem $destItem -Recurse -Force
            if (Test-Path $destItem) {
                Log "Item copied successfully: $destItem"
            } else {
                Log "Failed to copy $sourceItem to $destItem."
            }
        }
    } else {
        Log "Symlink already exists for $destItem. No changes made."
    }
}

Log "Update process completed!"
