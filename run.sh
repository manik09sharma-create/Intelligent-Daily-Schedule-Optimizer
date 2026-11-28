#!/bin/sh
# Compile and start the server.  Usage: ./run.sh   or   ./run.sh demo
cd "$(dirname "$0")/backend/src" || exit 1
mkdir -p ../bin
javac -d ../bin *.java || { echo "Compilation failed. Is the JDK installed? (javac -version)"; exit 1; }
java -cp ../bin Main "$@"
