#!/bin/sh
cd "$(dirname "$0")/backend/src" || exit 1
mkdir -p ../bin
javac -d ../bin *.java && java -cp ../bin TestCases
