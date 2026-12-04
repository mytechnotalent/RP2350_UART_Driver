/**
 * FILE: reset_handler.s
 *
 * DESCRIPTION:
 * RP2350 Reset Handler. Entry point after reset. Performs the
 * initialization sequence including stack setup, oscillator configuration,
 * subsystem initialization and UART setup before calling the main
 * application.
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
 * @brief   Reset handler for the RP2350.
 *
 * @details Entry point after reset. Initializes the stack, the external
 *          crystal oscillator, the peripheral clock, the subsystems, UART0
 *          and coprocessor access, then calls main.
 *
 * @param   None
 * @retval  None
 */
.type Reset_Handler, %function
.global Reset_Handler
Reset_Handler:
.Reset_Handler_Init_Stack:
  bl    Init_Stack                                    // call function
.Reset_Handler_Init_XOSC:
  bl    Init_XOSC                                     // call function
.Reset_Handler_Enable_XOSC_Peri_Clock:
  bl    Enable_XOSC_Peri_Clock                        // call function
.Reset_Handler_Init_SYS_Clock:
  bl    Init_SYS_Clock                                // call function
.Reset_Handler_Init_Subsystem:
  bl    Init_Subsystem                                // call function
.Reset_Handler_UART_Release_Reset:
  bl    UART_Release_Reset                            // call function
.Reset_Handler_UART_Init:
  bl    UART_Init                                     // call function
.Reset_Handler_Enable_Coprocessor:
  bl    Enable_Coprocessor                            // call function
.Reset_Handler_Call_Main:
  bl    main                                          // call main
