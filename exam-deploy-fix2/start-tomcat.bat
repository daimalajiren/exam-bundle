@echo off
chcp 65001 >nul
set "CATALINA_HOME=E:\tomcat9\tomcat9\apache-tomcat-9.0.122"
set "CATALINA_BASE=%CATALINA_HOME%"
set "JAVA_HOME=E:\jdk\jdk-17.0.19+10"
if not exist "%CATALINA_HOME%\bin\startup.bat" (
  echo [错误] 找不到 Tomcat: %CATALINA_HOME%
  echo 请用记事本修改本文件中的 CATALINA_HOME 路径
  pause
  exit /b 1
)
cd /d "%CATALINA_HOME%\bin"
echo 正在启动 Tomcat ...
call startup.bat
echo.
echo 请等待约 20 秒后访问: http://localhost:8080/exam/
echo 如果打不开，请查看: %CATALINA_HOME%\logs\catalina.*.log
pause
