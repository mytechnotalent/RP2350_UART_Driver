#!/bin/bash

#
# FILE: flash.sh
#
# DESCRIPTION:
# Flash script for RP2350 UART Driver.
#
# BRIEF:
# Rescue-resets the chip to the bootrom, then programs uart.elf via OpenOCD.
# The rescue step makes flashing work regardless of which architecture's
# firmware is currently running (ARM or RISC-V): after the rescue reset
# the cores stop in the bootrom, the ARM targets examine successfully,
# and flash programming proceeds. From the ARM bootrom state the rescue
# step is harmless.
#

# Exit on any error
set -e

# Change to script directory
cd "$(dirname "$0")"

# Flash firmware via OpenOCD
OUTPUT=$(openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c "adapter speed 5000" -c "init" -c "poll off" -c "rp2350.dap apreg 0x80000 0 0x80000000" -c "rp2350.dap apreg 0x80000 0 0" -c "dap init" -c "poll on" -c "init" -c "program project/uart.elf verify reset exit" 2>&1) || STATUS=$?
# Hide known-benign noise: first-init ARM examination failures while the
# chip is running RISC-V firmware, and the core1 DP error after reset
# boots a RISC-V image. Success below is still gated on "Verified OK".
echo "$OUTPUT" | grep -v -e "Failed to read memory at 0xe000ed00" -e "Examination failed" -e "examination failed" -e "DP initialisation failed" -e "in procedure 'program'" || true
if echo "$OUTPUT" | grep -q "Verified OK"; then
  echo "Flash verified OK. (A core1 DP error during reset is expected noise if a RISC-V image was booted.)"
  exit 0
fi
exit "${STATUS:-1}"
