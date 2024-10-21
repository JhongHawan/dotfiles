# Copy the config to home directory
Copy-Item -Path ".\powershell" -Destination $HOME\.config -Recurse

# Setup Profile 
$env:USERPROFILE\.config\powershell\user_profile.ps1

# Copy the config to home directory
Copy-Item -Path ".\powershell" -Destination $HOME\.config -Recurse

# Install Dependencies 
# --------------------

## Install Neovim
winget install Neovim.Neovim --silent --accept-source-agreements --accept-package-agreements

## Install Oh-My-Posh
Install-Module posh-git -Scope CurrentUser -Force -AllowClobber

## Install Terminal Icons
Install-Module -Name Terminal-Icons -Repository PSGallery -Force -AllowClobber
# Import-Module Terminal-Icons

## Install z - Directory Jumper
Install-Module -Name z -Force -AllowClobber

## Install PSReadLine - Autocompletion
Install-Module -Name PSReadLine -AllowPrerelease -Scope CurrentUser -Force -SkipPublisherCheck -AllowClobber
# Set-PSReadLineOption -PredictionSource History

## Install Fuzzy Finder
winget install fzf --silent --accept-source-agreements --accept-package-agreements

Install-Module -Name PSFzf -Scope CurrentUser -Force -AllowClobber

# Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+f' -PSReadlineChordReverseHistory 'Ctrl+r'
