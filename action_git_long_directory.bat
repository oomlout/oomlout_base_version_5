@echo off
setlocal

set "github_desktop_dir=%LOCALAPPDATA%\GitHubDesktop"
set "github_desktop_app_dir="

rem Compare version components as numbers, so app-3.10.0 is newer than app-3.9.0.
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "$base = Join-Path $env:LOCALAPPDATA 'GitHubDesktop'; Get-ChildItem -LiteralPath $base -Directory -Filter 'app-*' -ErrorAction SilentlyContinue | Where-Object { $v = $null; [version]::TryParse($_.Name.Substring(4), [ref]$v) } | Sort-Object { [version]$_.Name.Substring(4) } -Descending | Select-Object -First 1 -ExpandProperty FullName"`) do set "github_desktop_app_dir=%%I"

if not defined github_desktop_app_dir (
	echo Could not find a GitHub Desktop app-* directory in "%github_desktop_dir%".
	exit /b 1
)

set "git_exe=%github_desktop_app_dir%\resources\app\git\cmd\git.exe"
if not exist "%git_exe%" (
	echo Could not find Git in "%github_desktop_app_dir%".
	exit /b 1
)

"%git_exe%" config --system core.longpaths true
if errorlevel 1 (
	echo Failed to set core.longpaths in "%github_desktop_app_dir%".
	exit /b 1
)

echo Successfully set core.longpaths to true. on %date% at %time% in %github_desktop_app_dir%
