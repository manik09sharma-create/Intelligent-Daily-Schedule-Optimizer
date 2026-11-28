@echo off
REM Compile and start the server.  Usage: run.bat        (empty)   or   run.bat demo   (sample tasks)
cd /d "%~dp0backend\src"
if not exist ..\bin mkdir ..\bin
javac -d ..\bin *.java
if errorlevel 1 (
  echo Compilation failed. Is the JDK installed?  Check: javac -version
  pause
  exit /b 1
)
java -cp ..\bin Main %1
pause
