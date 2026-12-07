#!/bin/sh

echo "==== building image ===="
# ponyc -o ./bin >/dev/null 2>&1

if ponyc -o ./build >./build/log 2>&1; then
  echo "build succeeded"
else
  status=$?
  echo "build fail (status $status)"
  cat ./build/log
  exit "$status"
fi

echo "==== running ===="
./build/day_4.pony "$@"
