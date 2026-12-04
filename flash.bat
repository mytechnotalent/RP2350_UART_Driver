@echo off
REM ==============================================================================
REM FILE: flash.bat
REM
REM DESCRIPTION:
REM Flash script for RP2350 UART Driver.
REM
REM BRIEF:
REM Rescue-resets the chip to the bootrom, then programs uart.elf via OpenOCD.
REM The rescue step makes flashing work regardless of which architecture's
REM firmware is currently running (ARM or RISC-V): after the rescue reset
REM the cores stop in the bootrom, the ARM targets examine successfully,
REM and flash programming proceeds. From the ARM bootrom state the rescue
REM step is harmless.
REM ==============================================================================

REM Flash firmware via OpenOCD
openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c "adapter speed 5000" -c "init" -c "poll off" -c "rp2350.dap apreg 0x80000 0 0x80000000" -c "rp2350.dap apreg 0x80000 0 0" -c "dap init" -c "poll on" -c "init" -c "program project/uart.elf verify reset exit"
echo Flash done - look for Verified OK above. A core1 DP error during reset is expected noise if a RISC-V image was booted.
