@echo off
REM Runs the Java logic tests (no server needed)
cd /d "%~dp0backend\src"
if not exist ..\bin mkdir ..\bin
javac -d ..\bin *.java && java -cp ..\bin TestCases
pause
