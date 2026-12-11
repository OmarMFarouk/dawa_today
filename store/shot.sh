#!/bin/bash
# usage: shot.sh name
adb exec-out screencap -p > "shots/$1.png"
