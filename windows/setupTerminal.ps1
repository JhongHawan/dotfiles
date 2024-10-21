# Copy the config to home directory
Copy-Item -Path ".\powershell" -Destination $HOME\.config -Recurse

# Setup Profile 
$userProfileLine = 'Import-Module "$env:USERPROFILE\.config\powershell\user_profile.ps1"'
Add-Content -Path $PROFILE.CurrentUserAllHosts -Value $userProfileLine -ErrorAction SilentlyContinue

# Install Dependencies 
# --------------------

## Install Neovim
winget install Neovim.Neovim --silent --accept-source-agreements --accept-package-agreements

## Install Oh-My-Posh
Install-Module posh-git -Scope CurrentUser -Force -AllowClobber

## Install Terminal Icons
Install-Module -Name Terminal-Icons -Repository PSGallery -Force -AllowClobber

## Install z - Directory Jumper
Install-Module -Name z -Force -AllowClobber

## Install PSReadLine - Autocompletion
Install-Module -Name PSReadLine -AllowPrerelease -Scope CurrentUser -Force -SkipPublisherCheck -AllowClobber

## Install Fuzzy Finder
winget install fzf --silent --accept-source-agreements --accept-package-agreements
Install-Module -Name PSFzf -Scope CurrentUser -Force -AllowClobber