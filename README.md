# Tutorial: Building a Robust Nix Build Environment on Windows with WSL

This tutorial documents the process of creating a reliable and well-logged build environment for Nix projects when working on a Windows machine with the Windows Subsystem for Linux (WSL). We started with a simple text file of commands and progressively built a robust `run.cmd` script that handles execution, logging, and error reporting.

## The Starting Point: A List of Commands

Initially, we had a file named `command nix.txt` which contained a raw, unorganized list of shell commands that needed to be executed within a Nix environment.

```
. /home/deadsg/.nix-profile/etc/profile.d/nix.fish
nix build --extra-experimental-features flakes --extra-experimental-features nix-command
...
git checkout feature/aimyc-002-sample-extraction
...
```

The goal was to create a repeatable and automated way to execute these commands.

## Step 1: Creating an Executable Shell Script

To bring order to the chaos, the first step was to consolidate the necessary commands into a single, executable shell script. This script is intended to be run inside WSL.

We created `run_commands.sh`:

```bash
#!/bin/bash
set -e

echo "--- Sourcing Nix profile ---"
if [ -f "/home/runner/.nix-profile/etc/profile.d/nix.sh" ]; then
    . /home/runner/.nix-profile/etc/profile.d/nix.sh
elif [ -f "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
    . "$HOME/.nix-profile/etc/profile.d/nix.sh"
fi


echo "--- Running Nix Build ---"
nix build --extra-experimental-features flakes --extra-experimental-features nix-command

echo "--- Running Git Commands ---"
git branch
git log --all --oneline -n 10

echo "--- Listing files ---"
ls -la
```

This script sources the Nix environment, runs the build command, and then executes some `git` commands for context.

## Step 2: From Makefile to a Native Windows Solution

Our first attempt to automate the execution from the Windows side was to use a `Makefile`.

```makefile
.PHONY: run

run:
	wsl bash run_commands.sh
```

However, this approach had two issues:
1.  `make` is not typically installed on Windows by default.
2.  It introduces unnecessary complexity.

A more direct and Windows-native approach is to use a Command Prompt batch script (`.cmd`). We created `run.cmd` to directly invoke our shell script within WSL.

```cmd
@echo off
wsl bash run_commands.sh
```

This is a much cleaner solution for Windows users.

## Step 3: Refactoring for Robustness - Logging and Verification

The script worked, but it lacked crucial features for a reliable build process: logging and verification.

### A. Adding Timestamped Logs

To keep a history of each build and to debug failures, we enhanced `run.cmd` to redirect all output (both `stdout` and `stderr`) into a timestamped log file. This prevents logs from being overwritten on each run.

We also added a `logs` directory to keep the project root clean.

```cmd
@echo off
setlocal

:: 1. Create a 'logs' directory if it doesn't exist
if not exist "logs" mkdir "logs"

:: 2. Generate a timestamp for the log file
set "timestamp=%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%"
set "logfile=logs\log_%timestamp%.txt"

echo Running script and logging to %logfile%...

:: 3. Execute the script and redirect output
wsl bash run_commands.sh > "%logfile%" 2>&1

:: ... (Error handling added in next step)

endlocal
```

### B. Verifying the Nix Build

Just running the build command isn't enough; we need to know if it *succeeded*. A successful `nix build` command creates a `./result` symlink in the project directory, pointing to the build output in the Nix store.

We updated `run_commands.sh` to check for the existence of this symlink and to exit with an error code if it's not found.

```bash
#!/bin/bash
set -e

# ... (sourcing nix profile) ...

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

# ... (git and ls commands) ...
```

### C. Adding Error Handling to the CMD Script

Finally, we connected the success or failure of the WSL script back to our Windows `run.cmd` script. The `if errorlevel 1` command checks the exit code of the last command (`wsl`). If `run_commands.sh` exits with `1` (our failure condition), the CMD script will report the failure.

## Step 4: Generalizing the Nix Flake

During this process, we also refactored the `flake.nix` file to be more portable across different computer architectures and operating systems. This was achieved by using `flake-utils`, a common tool in the Nix ecosystem.

The key change was moving from a hardcoded `system` variable:
```nix
outputs = { self, nixpkgs, ... }:
  let
    system = "aarch64-linux";
    pkgs = import nixpkgs { inherit system; };
  in
  {
    packages.${system} = { ... };
  };
```

To using `flake-utils.lib.eachDefaultSystem`, which applies the flake's outputs to all standard systems (e.g., `x86_64-linux`, `aarch64-darwin`, etc.):
```nix
outputs = { self, nixpkgs, ... }@inputs:
  (inputs.nixIntrospector.lib.eachDefaultSystem (system:
    let
      pkgs = import nixpkgs { inherit system; };
    in
    {
      packages = { ... };
      devShells = { ... };
    }
  ));
```

## The Final, Robust Scripts

Here are the final versions of our scripts, providing a complete and reliable build system.

### `run.cmd` (For Windows)

```cmd
@echo off
setlocal

:: 1. Create a 'logs' directory if it doesn't exist
if not exist "logs" mkdir "logs"

:: 2. Generate a timestamp for the log file
set "timestamp=%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%"
set "logfile=logs\log_%timestamp%.txt"

echo Running script and logging to %logfile%...

:: 3. Execute the script and redirect output to the timestamped log file
wsl bash run_commands.sh > "%logfile%" 2>&1

:: 4. Check the exit code and report status
if errorlevel 1 (
    echo.
    echo SCRIPT FAILED.
    echo Check %logfile% for details.
) else (
    echo.
    echo SCRIPT COMPLETED SUCCESSFULLY.
    echo Log file is at %logfile%.
)

endlocal
```

### `run_commands.sh` (For WSL)

```bash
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
```

## How to Use

Simply execute the `run.cmd` script from your Windows Command Prompt or PowerShell.

```
.\run.cmd
```

The script will handle the rest, and you will get a clear success or failure message, with a detailed log stored in the `logs` directory.