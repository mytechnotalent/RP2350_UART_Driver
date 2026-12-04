/**
 * FILE: stack.s
 *
 * DESCRIPTION:
 * RP2350 Stack Initialization. Provides stack pointer initialization for
 * the Main and Process Stack Pointers (MSP/PSP) and their limits.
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
 * @brief   Initializes the stack pointers.
 *
 * @details Sets the Process Stack Pointer (PSP) to the stack top, sets the
 *          Main and Process Stack Pointer limits (MSPLIM/PSPLIM) to the
 *          stack limit and sets the Main Stack Pointer (MSP) to the stack
 *          top.
 *
 * @param   None
 * @retval  None
 */
.type Init_Stack, %function
.global Init_Stack
Init_Stack:
.Init_Stack_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.Init_Stack_Set_PSP:
  ldr   r4, =STACK_TOP                                // load stack top
  msr   PSP, r4                                       // store stack top into PSP
.Init_Stack_Set_Limits:
  ldr   r4, =STACK_LIMIT                              // load stack limit
  msr   MSPLIM, r4                                    // store stack limit into MSPLIM
  msr   PSPLIM, r4                                    // store stack limit into PSPLIM
.Init_Stack_Set_MSP:
  ldr   r4, =STACK_TOP                                // load stack top
  msr   MSP, r4                                       // store stack top into MSP
.Init_Stack_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller
