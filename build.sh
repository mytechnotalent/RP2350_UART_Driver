#!/bin/bash

#
# FILE: build.sh
#
# DESCRIPTION:
# Build script for RP2350.
#
# BRIEF:
# Automates the process of assembling, linking, and generating UF2 firmware.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 4, 2026
# UPDATE DATE: December 4, 2026
#

# Exit on any error
set -e

# Change to project directory
cd "$(dirname "$0")/project"

echo "Building..."

# Assemble source files
arm-none-eabi-as -g -mcpu=cortex-m33 -mthumb -I src src/vector_table.s -o vector_table.o
arm-none-eabi-as -g -mcpu=cortex-m33 -mthumb -I src src/reset_handler.s -o reset_handler.o
arm-none-eabi-as -g -mcpu=cortex-m33 -mthumb -I src src/stack.s -o stack.o
arm-none-eabi-as -g -mcpu=cortex-m33 -mthumb -I src src/xosc.s -o xosc.o
arm-none-eabi-as -g -mcpu=cortex-m33 -mthumb -I src src/reset.s -o reset.o
arm-none-eabi-as -g -mcpu=cortex-m33 -mthumb -I src src/coprocessor.s -o coprocessor.o
arm-none-eabi-as -g -mcpu=cortex-m33 -mthumb -I src src/uart.s -o uart.o
arm-none-eabi-as -g -mcpu=cortex-m33 -mthumb -I src src/gpio.s -o gpio.o
arm-none-eabi-as -g -mcpu=cortex-m33 -mthumb -I src src/delay.s -o delay.o
arm-none-eabi-as -g -mcpu=cortex-m33 -mthumb -I src src/main.s -o main.o
arm-none-eabi-as -g -mcpu=cortex-m33 -mthumb -I src src/image_def.s -o image_def.o

# Link object files
arm-none-eabi-ld -g -T src/linker.ld vector_table.o reset_handler.o stack.o xosc.o reset.o coprocessor.o uart.o gpio.o delay.o main.o image_def.o -o uart.elf

# Create raw binary from ELF
arm-none-eabi-objcopy -O binary uart.elf uart.bin

# Create UF2 image for RP2350
# -b 0x10000000 : base address
# -f 0xe48bff59 : RP2350 family ID
python3 ../uf2conv.py -b 0x10000000 -f 0xe48bff59 -o uart.uf2 uart.bin

echo ""
echo "================================="
echo "SUCCESS! Created uart.uf2"
echo "================================="
echo ""
echo "To flash via UF2:"
echo "  1. Hold BOOTSEL button"
echo "  2. Plug in USB"
echo "  3. Copy uart.uf2 to RP2350 drive"
echo ""
echo "To flash via OpenOCD (debug probe):"
echo "  openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c \"adapter speed 5000\" -c \"program uart.elf verify reset exit\""
echo ""
