@echo off
setlocal
set FORGE_VERSION=47.4.29

set BAHIA_RESTART=false
:: To use a specific Java runtime, set an environment variable named BAHIA_JAVA to the full path of java.exe.
:: To disable automatic restarts, set an environment variable named BAHIA_RESTART to false.
:: To install the pack without starting the server, set an environment variable named BAHIA_INSTALL_ONLY to true.

set INSTALLER="%~dp0forge-1.20.1-%FORGE_VERSION%-installer.jar"
set FORGE_URL="https://maven.minecraftforge.net/net/minecraftforge/forge/1.20.1-%FORGE_VERSION%/forge-1.20.1-%FORGE_VERSION%-installer.jar"

:JAVA
if not defined BAHIA_JAVA (
    set BAHIA_JAVA=java
    set BAHIA_CHECK_VERSION=true
)

"%BAHIA_JAVA%" -version 1>nul 2>nul || (
   echo This pack targets Java 17. Java not found - install Java 17 and retry. Set BAHIA_JAVA to use a different version.
   pause
   exit /b 1
)

:FORGE
setlocal
cd /D "%~dp0"
if not exist "libraries" (
    echo Forge not installed, installing now.
    if not exist %INSTALLER% (
        echo No Forge installer found, downloading from %FORGE_URL%
        bitsadmin.exe /rawreturn /nowrap /transfer forgeinstaller /download /priority FOREGROUND %FORGE_URL% %INSTALLER%
    )

    echo Running Forge installer.
    "%BAHIA_JAVA%" -jar %INSTALLER% -installServer
)

if not exist "eula.txt" (
    (
        echo eula=true
    )> "eula.txt"
)

if not exist "server.properties" (
    (
        echo allow-flight=true
        echo difficulty=hard
        echo enable-command-block=true
        echo max-tick-time=600000
        echo motd=§f﴾ Bahía SMP
        echo online-mode=false
        echo rcon.password=minecraft123
        echo server-ip=0.0.0.0
	echo simulation-distance=8
        echo spawn-protection=0
	echo view-distance=10
    )> "server.properties"
)

if "%BAHIA_INSTALL_ONLY%" == "true" (
    echo INSTALL_ONLY: complete
    goto:EOF
)

for /f tokens^=2-5^ delims^=.-_^" %%j in ('"%BAHIA_JAVA%" -fullversion 2^>^&1') do set "jver=%%j"
if "%BAHIA_CHECK_VERSION%" == "true" if not %jver% geq 17 (
    echo This server is set up for Java 17 - found Java %jver%.
    pause
    exit /b 1
)

:START
"%BAHIA_JAVA%" @user_jvm_args.txt @libraries/net/minecraftforge/forge/1.20.1-%FORGE_VERSION%/win_args.txt nogui

if "%BAHIA_RESTART%" == "false" (
    goto:EOF
)

echo Restarting automatically in 10 seconds (press Ctrl + C to cancel)
timeout /t 10 /nobreak > NUL
goto:START
