/**
 * FILE: gpio.s
 *
 * DESCRIPTION:
 * RP2350 GPIO Functions. Provides GPIO configuration, set and clear
 * functions using coprocessor instructions.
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
 * @brief   Configures a GPIO pin as a general purpose output.
 *
 * @details The pad register offset is passed in r0, the control register
 *          offset in r1 and the GPIO number in r2. The pad is configured
 *          with OD clear, IE set and ISO clear, FUNCSEL is set to 0x05
 *          (SIO) and output enable is driven through coprocessor 0.
 *
 * @param   r0  pad register offset
 * @param   r1  control register offset
 * @param   r2  GPIO number
 * @retval  None
 */
.type GPIO_Config, %function
.global GPIO_Config
GPIO_Config:
.GPIO_Config_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.GPIO_Config_Set_Pad:
  ldr   r4, =PADS_BANK0_BASE                          // load PADS_BANK0 base address
  add   r4, r4, r0                                    // add the pad register offset
  ldr   r5, [r4]                                      // load value inside pad register
  bic   r5, #(1<<7)                                   // clear the OD bit
  orr   r5, #(1<<6)                                   // set the IE bit
  bic   r5, #(1<<8)                                   // clear the ISO bit
  str   r5, [r4]                                      // store value into pad register
.GPIO_Config_Set_CTRL:
  ldr   r4, =IO_BANK0_BASE                            // load IO_BANK0 base address
  add   r4, r4, r1                                    // add the control register offset
  ldr   r5, [r4]                                      // load value inside control register
  bic   r5, #0x1F                                     // clear the FUNCSEL field
  orr   r5, #0x05                                     // set FUNCSEL to SIO
  str   r5, [r4]                                      // store value into control register
.GPIO_Config_Enable_OE:
  mov   r4, #1                                        // load output enable value
  mcrr  p0, #4, r2, r4, c4                            // gpioc_bit_oe_put(GPIO, 1)
.GPIO_Config_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller

/**
 * @brief   Sets a GPIO output pin high.
 *
 * @details The GPIO number is passed in r0. The corresponding output bit
 *          is driven high through coprocessor 0.
 *
 * @param   r0  GPIO number
 * @retval  None
 */
.type GPIO_Set, %function
.global GPIO_Set
GPIO_Set:
.GPIO_Set_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.GPIO_Set_High:
  mov   r4, #1                                        // load output high value
  mcrr  p0, #4, r0, r4, c0                            // gpioc_bit_out_put(GPIO, 1)
.GPIO_Set_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller

/**
 * @brief   Clears a GPIO output pin low.
 *
 * @details The GPIO number is passed in r0. The corresponding output bit
 *          is driven low through coprocessor 0.
 *
 * @param   r0  GPIO number
 * @retval  None
 */
.type GPIO_Clear, %function
.global GPIO_Clear
GPIO_Clear:
.GPIO_Clear_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.GPIO_Clear_Low:
  mov   r4, #0                                        // load output low value
  mcrr  p0, #4, r0, r4, c0                            // gpioc_bit_out_put(GPIO, 0)
.GPIO_Clear_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller
