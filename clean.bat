@echo off
REM ==============================================================================
REM FILE: clean.bat
REM
REM DESCRIPTION:
REM Clean script for RP2350.
REM
REM BRIEF:
REM Removes all build artifacts including object files, ELF, binary, and UF2.
REM
REM AUTHOR: Kevin Thomas
REM CREATION DATE: November 27, 2025
REM UPDATE DATE: December 4, 2026
REM ==============================================================================

REM Print cleaning message
echo Cleaning build artifacts...

REM Delete object files
if exist project\*.o (
  del /Q project\*.o
  echo Deleted object files
) else (
  echo No object files found
)

REM Delete ELF files
if exist project\*.elf (
  del /Q project\*.elf
  echo Deleted ELF files
) else (
  echo No ELF files found
)

REM Delete binary files
if exist project\*.bin (
  del /Q project\*.bin
  echo Deleted binary files
) else (
  echo No binary files found
)

REM Delete UF2 files
if exist project\*.uf2 (
  del /Q project\*.uf2
  echo Deleted UF2 files
) else (
  echo No UF2 files found
)

REM Print clean complete message
echo.
echo Clean complete!
