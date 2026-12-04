/**
 * FILE: constants.s
 *
 * DESCRIPTION:
 * RP2350 Memory Addresses and Constants. Defines all memory-mapped
 * register addresses and constants used throughout the RP2350 driver.
 *
 * AUTHOR: Kevin Thomas
 * CREATION DATE: November 27, 2025
 * UPDATE DATE: December 4, 2026
 */

.syntax unified                                       // use unified assembly syntax
.cpu cortex-m33                                       // target Cortex-M33 core
.thumb                                                // use Thumb instruction set

/**
 * Memory addresses and constants.
 */
.equ STACK_TOP,                   0x20082000          // top of the stack
.equ STACK_LIMIT,                 0x2007A000          // stack limit
.equ XOSC_BASE,                   0x40048000          // XOSC base address
.equ XOSC_CTRL,                   XOSC_BASE + 0x00    // XOSC control register
.equ XOSC_STATUS,                 XOSC_BASE + 0x04    // XOSC status register
.equ XOSC_STARTUP,                XOSC_BASE + 0x0C    // XOSC startup register
.equ PPB_BASE,                    0xE0000000          // PPB base address
.equ CPACR,                       PPB_BASE + 0xED88   // coprocessor access control
.equ CLOCKS_BASE,                 0x40010000          // CLOCKS base address
.equ CLK_PERI_CTRL,               CLOCKS_BASE + 0x48  // CLK_PERI control register
.equ RESETS_BASE,                 0x40020000          // RESETS base address
.equ RESETS_RESET,                RESETS_BASE + 0x00  // reset register
.equ RESETS_RESET_CLEAR,          0x40023000          // reset clear register
.equ RESETS_RESET_DONE,           RESETS_BASE + 0x08  // reset done register
.equ IO_BANK0_BASE,               0x40028000          // IO_BANK0 base address
.equ IO_BANK0_GPIO16_CTRL_OFFSET, 0x84                // GPIO16 control offset
.equ PADS_BANK0_BASE,             0x40038000          // PADS_BANK0 base address
.equ PADS_BANK0_GPIO16_OFFSET,    0x44                // GPIO16 pad offset
.equ UART0_BASE,                  0x40070000          // UART0 base address
.equ CLK_REF_CTRL,                 CLOCKS_BASE + 0x30 // CLK_REF control register
.equ CLK_REF_SELECTED,             CLOCKS_BASE + 0x38 // CLK_REF selected register
.equ CLK_SYS_CTRL,                 CLOCKS_BASE + 0x3C // CLK_SYS control register
.equ CLK_SYS_DIV,                  CLOCKS_BASE + 0x40 // CLK_SYS divisor register
.equ CLK_SYS_SELECTED,             CLOCKS_BASE + 0x44 // CLK_SYS selected register
