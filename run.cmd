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