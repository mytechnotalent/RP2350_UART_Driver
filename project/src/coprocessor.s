/**
 * FILE: coprocessor.s
 *
 * DESCRIPTION:
 * RP2350 Coprocessor Access Functions. Provides functions to enable
 * coprocessor access control.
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
 * @brief   Enables coprocessor access.
 *
 * @details Grants privileged access to coprocessor 0 by setting the CP0
 *          field in CPACR, followed by data and instruction synchronization
 *          barriers.
 *
 * @param   None
 * @retval  None
 */
.type Enable_Coprocessor, %function
.global Enable_Coprocessor
Enable_Coprocessor:
.Enable_Coprocessor_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.Enable_Coprocessor_Set_CPACR:
  ldr   r4, =CPACR                                    // load CPACR address
  ldr   r5, [r4]                                      // load value inside CPACR register
  orr   r5, #(1<<1)                                   // set the CP0 access bit 1
  orr   r5, #(1<<0)                                   // set the CP0 access bit 0
  str   r5, [r4]                                      // store value into CPACR register
.Enable_Coprocessor_Barriers:
  dsb                                                 // data synchronization barrier
  isb                                                 // instruction synchronization barrier
.Enable_Coprocessor_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller
