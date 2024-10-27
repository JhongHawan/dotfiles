# Helper function for logging
function Log {
    param ([string]$message)
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    Write-Host "[$timestamp] $message"
}

# Call the update config script
try {
    Log "Calling the update config script..."
    & "$HOME\workspace\Dotfiles\windows\updateConfigs.ps1"
    Log "Config script executed successfully."
}
catch {
    Log "Failed to execute the config script: $($_.Exception.Message)"
}

# Setup Profile
try {
    # Log a message in green and add a new line
    Write-Host "`n[INFO]`nSetup Profile is now running..." -ForegroundColor Green

    $userProfileLine = '. $env:USERPROFILE\.config\powershell\user_profile.ps1'
    
    Log "Checking if user profile line exists in the current host profile..."
    
    # Read the current host profile content
    $currentHostProfile = Get-Content -Path $PROFILE.CurrentUserCurrentHost -ErrorAction SilentlyContinue
    
    # Check if the line already exists
    if (-not ($currentHostProfile -contains $userProfileLine)) {
        Log "Adding user profile import to the current host profile..."
        Add-Content -Path $PROFILE.CurrentUserCurrentHost -Value $userProfileLine -ErrorAction SilentlyContinue
        Log "Added to CurrentUserCurrentHost profile."
    } else {
        Log "User profile line already exists in the current host profile. No changes made."
    }
}
catch {
    Log "Error setting up the PowerShell profiles: $($_.Exception.Message)"
}

# Install Dependencies

function Install-WingetPackage {
    param ([string]$packageName, [string]$id)
    Log "Preparing to install $packageName via winget..."
    try {
        winget install -e --id $id
        Log "$packageName installed successfully."
    }
    catch {
        Log "Failed to install ${packageName}: $($_.Exception.Message)"
    }
}

function Install-PSModule {
    param ([string]$moduleName)
    Log "Preparing to install PowerShell module: $moduleName..."
    try {
        Install-Module -Name $moduleName -Repository PSGallery -Force -AllowClobber
        Log "$moduleName installed successfully."
    }
    catch {
        Log "Failed to install ${moduleName}: $($_.Exception.Message)"
    }
}

# Install Git
Install-WingetPackage "Git" "Git.Git"
git config --global core.sshCommand "C:/Windows/System32/OpenSSH/ssh.exe"
git config --global push.autoSetupRemote true

# Install Neovim
Install-WingetPackage "Neovim" "Neovim.Neovim"

# Install Oh-My-Posh
Install-WingetPackage "Oh-My-Posh" "JanDeDobbeleer.OhMyPosh"

# Install Terminal Icons
Install-PSModule "Terminal-Icons"

# Install z - Directory Jumper
Install-PSModule "z"

# Install PSReadLine - Autocompletion
Log "Preparing to install PSReadLine module with prerelease support..."
try {
    Install-Module -Name PSReadLine -AllowPrerelease -Scope CurrentUser -Force -SkipPublisherCheck -AllowClobber
    Log "PSReadLine installed successfully."
}
catch {
    Log "Failed to install PSReadLine: $($_.Exception.Message)"
}

# Install Fuzzy Finder (fzf)
Install-WingetPackage "Fuzzy Finder" "fzf"

# Install PSFzf module for Fuzzy Finder integration
Install-PSModule "PSFzf"

Log "Setup and installation process completed!"
