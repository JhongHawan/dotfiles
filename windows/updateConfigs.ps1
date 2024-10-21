# Make a backup just in case something goes wrong
Copy-Item -Path $HOME\.config -Destination ".\backup\.config" -Recurse -Force

# Overwrite the home config with the new changes
Copy-Item -Path ".\.config" -Destination $HOME\.config -Recurse -Force
