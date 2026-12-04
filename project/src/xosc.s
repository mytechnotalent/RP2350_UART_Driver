/**
 * FILE: xosc.s
 *
 * DESCRIPTION:
 * RP2350 External Crystal Oscillator (XOSC) Functions. Provides functions
 * to initialize the external crystal oscillator and enable the XOSC
 * peripheral clock.
 *
 * AUTHOR: Kevin Thomas
 * CREATION DATE: November 27, 2025
 * UPDATE DATE: December 4, 2026
 */

.syntax unified                                       // use unified assembly syntax
.cpu cortex-m33                                       // target Cortex-M33 core
.thumb                                                // use Thumb instruction set

.include "constants.s"

/**
 * Initialize the .text section.
 * The .text section contains executable code.
 */
.section .text                                        // code section
.align 2                                              // align to 4-byte boundary

/**
 * @brief   Initializes the XOSC and waits until it is stable.
 *
 * @details Configures the startup delay and the 1-15 MHz frequency range
 *          of the external crystal oscillator (the board crystal is
 *          12 MHz), then waits for the STABLE bit in XOSC_STATUS.
 *
 * @param   None
 * @retval  None
 */
.type Init_XOSC, %function
.global Init_XOSC
Init_XOSC:
.Init_XOSC_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.Init_XOSC_Set_XOSC_STARTUP:
  ldr   r4, =XOSC_STARTUP                             // load XOSC_STARTUP address
  ldr   r5, =0x00C4                                   // load 50000 cycle startup delay
  str   r5, [r4]                                      // store value into XOSC_STARTUP register
.Init_XOSC_Set_XOSC_CTRL:
  ldr   r4, =XOSC_CTRL                                // load XOSC_CTRL address
  ldr   r5, =0x00FABAA0                               // load 1-15 MHz frequency range value
  str   r5, [r4]                                      // store value into XOSC_CTRL register
.Init_XOSC_Set_XOSC_STATUS:
  ldr   r4, =XOSC_STATUS                              // load XOSC_STATUS address
.Init_XOSC_Wait_Stable:
  ldr   r5, [r4]                                      // load value inside XOSC_STATUS register
  tst   r5, #(1<<31)                                  // test the STABLE bit
  beq   .Init_XOSC_Wait_Stable                        // branch until stable
.Init_XOSC_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller

/**
 * @brief   Enables the XOSC peripheral clock.
 *
 * @details Sets the peripheral clock AUXSRC to XOSC_CLKSRC and sets the
 *          ENABLE bit in CLK_PERI_CTRL.
 *
 * @param   None
 * @retval  None
 */
.type Enable_XOSC_Peri_Clock, %function
.global Enable_XOSC_Peri_Clock
Enable_XOSC_Peri_Clock:
.Enable_XOSC_Peri_Clock_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.Enable_XOSC_Peri_Clock_Set_CLK_PERI_CTRL:
  ldr   r4, =CLK_PERI_CTRL                            // load CLK_PERI_CTRL address
  ldr   r5, [r4]                                      // load value inside CLK_PERI_CTRL register
  orr   r5, #(1<<11)                                  // set the ENABLE bit
  orr   r5, #(4<<5)                                   // set the AUXSRC field to XOSC_CLKSRC
  str   r5, [r4]                                      // store value into CLK_PERI_CTRL register
.Enable_XOSC_Peri_Clock_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller

/**
 * @brief   Sets clk_sys to the 12 MHz XOSC clock (clk_ref).
 *
 * @details Switches clk_sys to clk_ref (glitchless), switches
 *          clk_ref to XOSC directly (SRC=2, glitchless), and sets
 *          the clk_sys divisor to 1. The CPU therefore always
 *          runs at 12 MHz regardless of boot path (normal boot
 *          leaves clk_sys on PLL_USB at 48 MHz on ARM; rescue
 *          boot leaves it on the reference clock).
 *
 * @param   None
 * @retval  None
 */
.type Init_SYS_Clock, %function
.global Init_SYS_Clock
Init_SYS_Clock:
.Init_SYS_Clock_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.Init_SYS_Clock_Switch_Sys_To_Ref:
  ldr   r4, =CLK_SYS_CTRL                             // load CLK_SYS_CTRL address
  ldr   r5, [r4]                                      // load value inside CLK_SYS_CTRL register
  bic   r5, r5, #1                                    // clear SRC (select clk_ref)
  str   r5, [r4]                                      // store value into CLK_SYS_CTRL register
  ldr   r4, =CLK_SYS_SELECTED                         // load CLK_SYS_SELECTED address
.Init_SYS_Clock_Wait_Sys_Ref:
  ldr   r5, [r4]                                      // load value inside CLK_SYS_SELECTED register
  tst   r5, #1                                        // test the clk_ref selected bit
  beq   .Init_SYS_Clock_Wait_Sys_Ref                  // branch until clk_ref is selected
.Init_SYS_Clock_Switch_Ref_To_XOSC:
  ldr   r4, =CLK_REF_CTRL                             // load CLK_REF_CTRL address
  ldr   r5, [r4]                                      // load value inside CLK_REF_CTRL register
  bic   r5, r5, #3                                    // clear SRC field
  orr   r5, r5, #2                                    // select XOSC_CLKSRC directly as clk_ref
  str   r5, [r4]                                      // store value into CLK_REF_CTRL register
  ldr   r4, =CLK_REF_SELECTED                         // load CLK_REF_SELECTED address
.Init_SYS_Clock_Wait_Ref_XOSC:
  ldr   r5, [r4]                                      // load value inside CLK_REF_SELECTED register
  tst   r5, #4                                        // test the XOSC selected bit
  beq   .Init_SYS_Clock_Wait_Ref_XOSC                 // branch until XOSC is selected
.Init_SYS_Clock_Set_Div:
  ldr   r4, =CLK_SYS_DIV                              // load CLK_SYS_DIV address
  mov   r5, #0x00010000                               // divisor integer part 1, fraction 0
  str   r5, [r4]                                      // store value into CLK_SYS_DIV register
.Init_SYS_Clock_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller
