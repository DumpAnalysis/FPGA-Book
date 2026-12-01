@echo off
setlocal
cd /d "%~dp0.."
if not defined OSS_CAD_ROOT set "OSS_CAD_ROOT=C:\eda\oss-cad-suite"
if not exist "%OSS_CAD_ROOT%\environment.bat" (
    echo Set OSS_CAD_ROOT to the extracted Windows suite.
    exit /b 2
)
call "%OSS_CAD_ROOT%\environment.bat"
py -3 lab.py %*
exit /b %errorlevel%
