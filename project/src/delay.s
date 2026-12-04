/**
 * FILE: delay.s
 *
 * DESCRIPTION:
 * RP2350 Delay Functions. Provides a millisecond delay function based
 * on the 48 MHz system clock (clk_sys).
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
 * @brief   Millisecond delay.
 *
 * @details The number of milliseconds is passed in r0. The loop count is
 *          milliseconds * 4000 based on the 12 MHz system clock (clk_sys:
 *          XOSC via Init_SYS_Clock) at 3 cycles per
 *          loop iteration (subs + bne).
 *
 * @param   r0  number of milliseconds to wait
 * @retval  None
 */
.type Delay_MS, %function
.global Delay_MS
Delay_MS:
.Delay_MS_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.Delay_MS_Check:
  cmp   r0, #0                                        // compare milliseconds with 0
  ble   .Delay_MS_Pop_Registers                       // branch if less or equal to 0
.Delay_MS_Setup:
  ldr   r4, =4000                                     // load loops per millisecond
  mul   r5, r0, r4                                    // loop count = milliseconds * 4000
.Delay_MS_Loop:
  subs  r5, r5, #1                                    // decrement counter
  bne   .Delay_MS_Loop                                // branch until zero
.Delay_MS_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller
