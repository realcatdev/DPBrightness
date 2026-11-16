#!/bin/bash

TARGET=$1

# clamp 0–100
if [ "$TARGET" -lt 0 ]; then TARGET=0; fi
if [ "$TARGET" -gt 100 ]; then TARGET=100; fi

# how many steps total (mac has ~16 brightness levels)
MAX_STEPS=16

# calculate target step
STEP=$(( TARGET * MAX_STEPS / 100 ))

# go all the way down first
for i in $(seq 1 $MAX_STEPS); do
  osascript -e 'tell application "System Events" to key code 145'
done

# go up to target
for i in $(seq 1 $STEP); do
  osascript -e 'tell application "System Events" to key code 144'
done
