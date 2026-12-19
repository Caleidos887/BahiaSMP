#!/bin/sh
set -eu
FORGE_VERSION=47.4.29
# To use a specific Java runtime, set an environment variable named BAHIA_JAVA to the full path of java.exe.
# To disable automatic restarts, set an environment variable named BAHIA_RESTART to false.
# To install the pack without starting the server, set an environment variable named BAHIA_INSTALL_ONLY to true.
BAHIA_RESTART=false

INSTALLER="forge-1.20.1-$FORGE_VERSION-installer.jar"
FORGE_URL="https://maven.minecraftforge.net/net/minecraftforge/forge/1.20.1-$FORGE_VERSION/forge-1.20.1-$FORGE_VERSION-installer.jar"

pause() {
    printf "%s\n" "Press enter to continue..."
    read ans
}

if ! command -v "${BAHIA_JAVA:-java}" >/dev/null 2>&1; then
    echo "This pack targets Java 17. Java not found - install Java 17 and retry."
    pause
    exit 1
fi

cd "$(dirname "$0")"
if [ ! -d libraries ]; then
    echo "Forge not installed, installing now."
    if [ ! -f "$INSTALLER" ]; then
        echo "No Forge installer found, downloading now."
        if command -v wget >/dev/null 2>&1; then
            echo "DEBUG: (wget) Downloading $FORGE_URL"
            wget -O "$INSTALLER" "$FORGE_URL"
        else
            if command -v curl >/dev/null 2>&1; then
                echo "DEBUG: (curl) Downloading $FORGE_URL"
                curl -o "$INSTALLER" -L "$FORGE_URL"
            else
                echo "Neither wget or curl were found on your system. Please install one and try again"
                pause
                exit 1
            fi
        fi
    fi

    echo "Running Forge installer."
    "${BAHIA_JAVA:-java}" -jar "$INSTALLER" -installServer
fi

if [ ! -e eula.txt ]; then
    printf "eula=true" > eula.txt
fi

if [ ! -e server.properties ]; then
    printf "allow-flight=true\ndifficulty=hard\nenable-command-block=true\nmax-tick-time=600000\nmotd=§f﴾ Bahía SMP\nonline-mode=false\nserver-ip=0.0.0.0\nsimulation-distance=8\nspawn-protection=0\nview-distance=10" > server.properties
fi

if [ "${BAHIA_INSTALL_ONLY:-false}" = "true" ]; then
    echo "INSTALL_ONLY: complete"
    exit 0
fi

JAVA_VERSION=$("${BAHIA_JAVA:-java}" -fullversion 2>&1 | awk -F '"' '/version/ {print $2}' | cut -d'.' -f1)
if [ ! "$JAVA_VERSION" -ge 25 ]; then
    echo "This pack targets Java 25 - found Java $JAVA_VERSION. Java 17 is also compatible (set BAHIA_JAVA or edit this script to use it), but 25 is recommended."
    pause
    exit 1
fi

while true
do
    "${BAHIA_JAVA:-java}" @user_jvm_args.txt @libraries/net/minecraftforge/forge/1.20.1-$FORGE_VERSION/unix_args.txt nogui

    if [ "${BAHIA_RESTART:-true}" = "false" ]; then
        exit 0
    fi

    echo "Restarting automatically in 10 seconds (press Ctrl + C to cancel)"
    sleep 10
done
