@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "PATH=%LOCALAPPDATA%\Programs\MiKTeX\miktex\bin\x64;%PATH%"
where pdflatex.exe >nul 2>&1 || (
    echo Could not find pdfLaTeX. Check the MiKTeX installation.
    exit /b 1
)

if not exist build\ mkdir build || exit /b 1
set /a pass=0
:build
set /a pass+=1
echo Compiling main.tex, pass %pass%...
pdflatex.exe --enable-installer --disable-write18 -interaction=nonstopmode -halt-on-error -file-line-error -output-directory=build main.tex
if not "%errorlevel%"=="0" goto failed
if not exist build\main.pdf goto failed
if %pass% LSS 2 goto build
findstr /i /c:"Rerun to " /c:"undefined references" /c:"undefined citations" /c:"Reserved number width" build\main.log >nul
if errorlevel 1 goto done
if %pass% LSS 4 goto build
echo Check build\main.log for remaining reference warnings.
:done
echo Built "%CD%\build\main.pdf"
exit /b 0
:failed
echo Compilation failed. Check the output above and build\main.log for details.
exit /b 1
