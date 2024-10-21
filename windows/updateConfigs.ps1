# Set this if not already set.
$dotfilesRepoPath = 'C:\Users\Brian\workspace\Dotfiles\windows'

# Make a backup just in case something goes wrong
Copy-Item -Path $HOME\.config -Destination $dotfilesRepoPath\backup\.config -Recurse -Force

# Overwrite the home config with the new changes
Copy-Item -Path $dotfilesRepoPath\.config -Destination $HOME\.config -Recurse -Force
