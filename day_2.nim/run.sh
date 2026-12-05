#!/bin/sh

# Build the nim bin
nim c main.nim

# Execute with our args
./main "$@"
