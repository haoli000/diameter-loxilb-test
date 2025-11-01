#!/bin/bash
set -e

if [ "$PEER" = "1" ]; then
  echo "Starting freeDiameterd peer1..."
  /usr/local/bin/freeDiameterd -c /conf/freeDiameter_peer1.conf -dd
elif [ "$PEER" = "2" ]; then
  echo "Starting freeDiameterd peer2..."
  /usr/local/bin/freeDiameterd -c /conf/freeDiameter_peer2.conf -dd
else
  echo "Error: PEER must be '1' or '2'"
  exit 1
fi
