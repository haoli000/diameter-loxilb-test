#!/bin/bash

# Wait for loxilb to be ready
sleep 10

# Create SCTP load balancer rule
loxicmd create lb 10.10.0.1 --sctp=3868:3868 \
  --endpoints=10.10.1.1:1,10.10.1.2:1 --mode=onearm

# Keep container running
tail -f /dev/null