#!/bin/bash

#
# FILE: clean.sh
#
# DESCRIPTION:
# Clean script for RP2350.
#
# BRIEF:
# Removes all build artifacts including object files, ELF, binary, and UF2.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: November 27, 2025
# UPDATE DATE: December 4, 2026
#

# Change to script directory
cd "$(dirname "$0")"

# Print cleaning message
echo "Cleaning build artifacts..."

# Delete object files
if ls project/*.o >/dev/null 2>&1; then
  rm -f project/*.o
  echo "Deleted object files"
else
  echo "No object files found"
fi

# Delete ELF files
if ls project/*.elf >/dev/null 2>&1; then
  rm -f project/*.elf
  echo "Deleted ELF files"
else
  echo "No ELF files found"
fi

# Delete binary files
if ls project/*.bin >/dev/null 2>&1; then
  rm -f project/*.bin
  echo "Deleted binary files"
else
  echo "No binary files found"
fi

# Delete UF2 files
if ls project/*.uf2 >/dev/null 2>&1; then
  rm -f project/*.uf2
  echo "Deleted UF2 files"
else
  echo "No UF2 files found"
fi

# Print clean complete message
echo ""
echo "Clean complete!"
