@echo off
setlocal EnableExtensions
cd /d "%~dp0"

echo ======================================================
echo       JARVIS - ADVANCED INTEGRATED UPDATE
echo ======================================================
echo.

set "TARGET=%USERPROFILE%\Downloads\JARVIS_1_0_Windows_Starter\jarvis_1_0"
if not exist "%TARGET%\main.py" (
    echo Could not find the usual JARVIS project folder:
    echo %TARGET%
    echo.
    set /p TARGET=Paste the full path to the folder containing main.py: 
)

if not exist "%TARGET%\main.py" (
    echo.
    echo ERROR: main.py was not found in the selected folder.
    pause
    exit /b 1
)

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%i"
set "BACKUP=%TARGET%\backup_before_advanced_%STAMP%"
mkdir "%BACKUP%" 2>nul

if exist "%TARGET%\jarvis" xcopy "%TARGET%\jarvis" "%BACKUP%\jarvis\" /E /I /Y >nul
for %%F in (main.py requirements.txt test_api.py test_wake_word.py test_advanced.py test_android.py test_android_commands.py README.md .env.example) do (
    if exist "%TARGET%\%%F" copy /Y "%TARGET%\%%F" "%BACKUP%\%%F" >nul
)

echo Backed up source files to:
echo %BACKUP%
echo.

if not exist "%TARGET%\jarvis" mkdir "%TARGET%\jarvis"
xcopy "%~dp0project\jarvis\*" "%TARGET%\jarvis\" /E /I /Y >nul
if errorlevel 1 goto :copy_failed

for %%F in (main.py requirements.txt test_api.py test_wake_word.py test_advanced.py test_android.py test_android_commands.py README.md .env.example run_jarvis.bat) do (
    if exist "%~dp0project\%%F" copy /Y "%~dp0project\%%F" "%TARGET%\%%F" >nul
)

if not exist "%TARGET%\.env" (
    copy /Y "%TARGET%\.env.example" "%TARGET%\.env" >nul
    echo Created .env from .env.example. Add your FreeLLMAPI Unified API key before launching.
) else (
    echo Existing .env preserved. API key and voice preferences were not overwritten.
)

echo.
if not exist "%TARGET%\.venv\Scripts\python.exe" (
    echo ERROR: Existing .venv was not found. Run install.bat to create it first.
    goto :fail
)

echo Updating Python dependencies, including psutil for PC diagnostics...
"%TARGET%\.venv\Scripts\python.exe" -m pip install -r "%TARGET%\requirements.txt"
if errorlevel 1 goto :pip_failed

echo.
echo Checking Python syntax...
"%TARGET%\.venv\Scripts\python.exe" -m compileall -q "%TARGET%\jarvis"
if errorlevel 1 goto :syntax_failed

echo.
echo ======================================================
echo ADVANCED UPDATE COMPLETE
echo ======================================================
echo Project: %TARGET%
echo Backup:  %BACKUP%
echo.
echo Preserved: .env, .venv, and data folder / SQLite memory.
echo Start JARVIS with run_jarvis.bat.
echo Android controls additionally require Android SDK Platform-Tools and phone authorization.
pause
exit /b 0

:copy_failed
echo ERROR: Copying integrated source files failed.
goto :fail
:pip_failed
echo ERROR: Dependency installation failed. Review the pip output above.
goto :fail
:syntax_failed
echo ERROR: Python syntax check failed. Original source files are backed up at:
echo %BACKUP%
goto :fail
:fail
pause
exit /b 1
