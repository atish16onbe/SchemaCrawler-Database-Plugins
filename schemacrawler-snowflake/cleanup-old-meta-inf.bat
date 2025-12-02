@echo off
echo Cleaning up incorrect META-INF.services directory...
echo.

cd /d "%~dp0"

set "OLD_DIR=src\main\resources\META-INF.services"

if exist "%OLD_DIR%" (
    echo Deleting: %OLD_DIR%
    rmdir /S /Q "%OLD_DIR%"
    echo   OK - Deleted
    echo.
    echo The correct directory is now: src\main\resources\META-INF\services\
) else (
    echo Directory already removed: %OLD_DIR%
)

echo.
echo Directory structure fixed!
echo.
echo Now run: mvn clean test
echo.
pause

