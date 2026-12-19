@echo off
title Resume Screening Desk
cd /d "%~dp0backend"

set "PY="
where py >nul 2>nul && set "PY=py -3"
if not defined PY (
  where python >nul 2>nul && set "PY=python"
)
if not defined PY (
  echo.
  echo  Python is not installed.
  echo  Install Python 3.9 or newer from https://www.python.org/downloads/
  echo  and tick "Add Python to PATH" during install. Then run this file again.
  echo.
  pause
  exit /b 1
)

if not exist "venv\Scripts\activate.bat" (
  echo Creating virtual environment...
  %PY% -m venv venv
  if errorlevel 1 ( echo Could not create venv. & pause & exit /b 1 )
)
call venv\Scripts\activate.bat

if not exist "venv\.installed" (
  echo Installing libraries. This takes 1-3 minutes the first time...
  python -m pip install --upgrade pip >nul 2>nul
  python -m pip install -r requirements.txt
  if errorlevel 1 ( echo Install failed. Check your internet connection. & pause & exit /b 1 )
  echo ok> venv\.installed
)

echo.
echo Starting server... the browser will open automatically.
echo Keep this window open. Close it (or press Ctrl+C) to stop the project.
echo.

set "URL=http://127.0.0.1:8000"
set "EDGE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
set "CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if exist "%EDGE%" (
  start "" cmd /c "timeout /t 5 >nul & start "" "%EDGE%" --start-maximized %URL%"
) else if exist "%CHROME%" (
  start "" cmd /c "timeout /t 5 >nul & start "" "%CHROME%" --start-maximized %URL%"
) else (
  start "" cmd /c "timeout /t 5 >nul & start "" %URL%"
)

python -m uvicorn app.main:app --port 8000
pause
