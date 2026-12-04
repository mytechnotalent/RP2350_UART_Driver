/**
 * FILE: reset.s
 *
 * DESCRIPTION:
 * RP2350 Reset Controller Functions. Provides functions to initialize
 * subsystems by clearing their reset bits in the reset controller.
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
 * @brief   Initializes the IO_BANK0 subsystem.
 *
 * @details Clears the IO_BANK0 and PADS_BANK0 reset bits in RESETS_RESET
 *          and waits for the corresponding done bits in RESETS_RESET_DONE.
 *
 * @param   None
 * @retval  None
 */
.type Init_Subsystem, %function
.global Init_Subsystem
Init_Subsystem:
.Init_Subsystem_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.Init_Subsystem_Set_RESETS_RESET:
  ldr   r4, =RESETS_RESET                             // load RESETS_RESET address
  ldr   r5, [r4]                                      // load value inside RESETS_RESET register
  bic   r5, #(1<<6)                                   // clear the IO_BANK0 reset bit
  bic   r5, #(1<<9)                                   // clear the PADS_BANK0 reset bit
  str   r5, [r4]                                      // store value into RESETS_RESET register
.Init_Subsystem_Set_RESETS_RESET_DONE:
  ldr   r4, =RESETS_RESET_DONE                        // load RESETS_RESET_DONE address
.Init_Subsystem_Wait_Done:
  ldr   r5, [r4]                                      // load value inside RESETS_RESET_DONE register
  tst   r5, #(1<<6)                                   // test the IO_BANK0 reset done bit
  beq   .Init_Subsystem_Wait_Done                     // branch until reset is done
  tst   r5, #(1<<9)                                   // test the PADS_BANK0 reset done bit
  beq   .Init_Subsystem_Wait_Done                     // branch until reset is done
.Init_Subsystem_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller
