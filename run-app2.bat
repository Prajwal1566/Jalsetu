@echo off
setlocal
REM ===== App 2: server on port 8081, database "jalsetu2" =====
REM Set the Tomcat path here and the database password in run-app2.local.bat.
set CATALINA_HOME=C:\Users\Prajwal\Downloads\apache-tomcat-10.1.62\apache-tomcat-10.1.62-server2
if exist "%~dp0run-app2.local.bat" call "%~dp0run-app2.local.bat"
set "JALSETU_GOOGLE_CLIENT_ID=1074110024848-gv6oo3q99g5n93san3q60nj2b5af0amo.apps.googleusercontent.com"
curl.exe --noproxy "*" --silent --fail --output NUL --max-time 3 http://localhost:8081/jalsetu2/login.jsp
if not errorlevel 1 (
    echo JalSetu2 is already running at http://localhost:8081/jalsetu2/
    exit /b 0
)
call "%CATALINA_HOME%\bin\startup.bat"
if errorlevel 1 exit /b 1
echo Open http://localhost:8081/jalsetu2/
