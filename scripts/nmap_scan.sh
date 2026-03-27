#!/bin/bash
# Usage: TARGET=1.2.3.4 ./nmap_scan.sh
: ${TARGET:?"TARGET variable not set"}
nmap -sS -p 1-10000 -T4 -Pn "$TARGET"
