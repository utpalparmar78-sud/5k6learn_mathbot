@echo off
cd /d "%~dp0"
echo.
echo   Restore the Cloudflare Worker site (full frontend + assets)
echo.
echo   Step 1: log in to Cloudflare (opens your browser once)
call npx --yes wrangler login
if errorlevel 1 goto :fail
echo.
echo   Step 2: deploy frontend/ to the existing worker
call npx --yes wrangler deploy
if errorlevel 1 goto :fail
echo.
echo   Done. Open https://5k6learn-mathbot.utpalparmar78.workers.dev/
echo   and hard-refresh with Ctrl+F5.
pause
goto :eof
:fail
echo.
echo   Deployment failed. See the messages above.
pause
