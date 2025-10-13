#!/bin/bash
set -e

echo "--- Sourcing Nix profile ---"
if [ -f "/home/runner/.nix-profile/etc/profile.d/nix.sh" ]; then
    . /home/runner/.nix-profile/etc/profile.d/nix.sh
elif [ -f "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
    . "$HOME/.nix-profile/etc/profile.d/nix.sh"
fi

echo "--- Starting Nix Build ---"
nix build --extra-experimental-features flakes --extra-experimental-features nix-command

echo "--- Nix Build Command Finished ---"

echo "--- Verifying Build Success ---"
if [ -L "./result" ]; then
    echo "SUCCESS: Build successful. './result' symlink found."
    echo "Result path: $(readlink -f ./result)"
else
    echo "FAILURE: Build failed. './result' symlink not found."
    exit 1
fi

echo "--- Running Git Commands ---"
git branch
git log --all --oneline -n 10

echo "--- Listing files ---"
ls -la