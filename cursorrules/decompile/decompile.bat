@echo off
setlocal EnableDelayedExpansion

echo Checking if ilspycmd is installed...
where ilspycmd >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ilspycmd not found. Installing...
    dotnet tool install --global ilspycmd
    if %ERRORLEVEL% NEQ 0 (
        echo Failed to install ilspycmd. Please install it manually with: dotnet tool install --global ilspycmd
        exit /b 1
    )
    echo ilspycmd installed successfully.
) else (
    echo ilspycmd is already installed.
)
echo.

:: Check if a specific DLL was provided as an argument
set "DLL_PATH="
if not "%~1"=="" (
    echo Using provided DLL path: %~1
    set "DLL_PATH=%~1"
) else (
    echo No DLL specified. Please provide a DLL path as the first parameter.
    echo Usage: custom_decompile.bat DllPath [SearchTerm]
    exit /b 1
)

:: Check if the DLL exists
if not exist "%DLL_PATH%" (
    echo ERROR: DLL not found: %DLL_PATH%
    echo Please make sure the DLL exists and the path is correct.
    exit /b 1
)

:: Check if a search term was provided as a second argument
set "SEARCH_TERM="
if not "%~2"=="" (
    echo Using search term: %~2
    set "SEARCH_TERM=%~2"
)

set "OUTPUT_DIR=DecompiledOutput"

echo Creating output directory...
if exist "%OUTPUT_DIR%" (
    echo Clearing existing output directory...
    rd /s /q "%OUTPUT_DIR%"
)
mkdir "%OUTPUT_DIR%" 2>nul

echo Decompiling %DLL_PATH%...
ilspycmd "%DLL_PATH%" -p -o "%OUTPUT_DIR%\%~n1"
if %ERRORLEVEL% NEQ 0 (
    echo Failed to decompile %DLL_PATH%.
    exit /b 1
)
echo DLL decompiled successfully.
echo.

echo Decompilation process completed.
echo Results are in the %OUTPUT_DIR% directory.
echo.

:: Only search if a search term was provided
if defined SEARCH_TERM (
    echo Searching for %SEARCH_TERM% in decompiled files...
    findstr /s /i "%SEARCH_TERM%" "%OUTPUT_DIR%\*.*"
    echo.
)

echo Script completed. Check the output above to see the decompiled files.

echo.
echo Usage:
echo   custom_decompile.bat DllPath             - Decompile the specified DLL
echo   custom_decompile.bat DllPath SearchTerm  - Decompile the specified DLL and search for the specified term

endlocal 