function Update-ConfigSymlink {
    param (
        [string]$branchName
    )

    $configPath = ".\.config"

    # Define the path for the symlink
    $linkPath = "$HOME\.config"

    # Remove existing symlink or directory
    Remove-Item -Path $linkPath -Recurse -Force -ErrorAction SilentlyContinue

    # Create new symlink to the config directory
    New-Item -ItemType SymbolicLink -Path $linkPath -Target $configPath
}
