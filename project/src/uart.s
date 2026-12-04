/**
 * FILE: uart.s
 *
 * DESCRIPTION:
 * RP2350 UART Functions. Provides UART initialization, transmit and
 * receive functions for UART0 on the RP2350.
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
 * @brief   Releases UART0 from reset and waits until it is ready.
 *
 * @details Clears the UART0 reset bit in RESETS_RESET and waits for the
 *          corresponding done bit in RESETS_RESET_DONE. This ensures the
 *          UART registers are accessible before configuring the peripheral.
 *
 * @param   None
 * @retval  None
 */
.type UART_Release_Reset, %function
.global UART_Release_Reset
UART_Release_Reset:
.UART_Release_Reset_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.UART_Release_Reset_Set_RESETS_RESET:
  ldr   r4, =RESETS_RESET                             // load RESETS_RESET address
  ldr   r5, [r4]                                      // load value inside RESETS_RESET register
  bic   r5, #(1<<26)                                  // clear the UART0 reset bit
  str   r5, [r4]                                      // store value into RESETS_RESET register
.UART_Release_Reset_Set_RESETS_RESET_DONE:
  ldr   r4, =RESETS_RESET_DONE                        // load RESETS_RESET_DONE address
.UART_Release_Reset_Wait_Done:
  ldr   r5, [r4]                                      // load value inside RESETS_RESET_DONE register
  tst   r5, #(1<<26)                                  // test the UART0 reset done bit
  beq   .UART_Release_Reset_Wait_Done                 // branch until reset is done
.UART_Release_Reset_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller

/**
 * @brief   Initializes UART0 (pins, baud divisors, line control and enable).
 *
 * @details Configures IO_BANK0 pins 0 (TX) and 1 (RX) to the UART function
 *          and programs the corresponding pad controls in PADS_BANK0. It
 *          programs the integer and fractional baud divisors (UARTIBRD and
 *          UARTFBRD), configures UARTLCR_H for 8-bit transfers with FIFOs
 *          enabled, and enables the UART (UARTCR: UARTEN + TXE + RXE). The
 *          selected divisors (IBRD=6, FBRD=33) are chosen to match the
 *          expected peripheral clock; if your UART peripheral clock
 *          differs, adjust these values accordingly.
 *
 * @param   None
 * @retval  None
 */
.type UART_Init, %function
.global UART_Init
UART_Init:
.UART_Init_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.UART_Init_Set_GPIO_Function:
  ldr   r4, =IO_BANK0_BASE                            // load IO_BANK0 base address
  mov   r5, #2                                        // load UART function select value
  str   r5, [r4, #4]                                  // store FUNCSEL into GPIO0_CTRL (TX)
  str   r5, [r4, #0x0C]                               // store FUNCSEL into GPIO1_CTRL (RX)
.UART_Init_Set_TX_Pad:
  ldr   r4, =PADS_BANK0_BASE                          // load PADS_BANK0 base address
  mov   r5, #0x04                                     // load TX pad configuration value
  str   r5, [r4, #0x04]                               // store value into GPIO0 pad register
.UART_Init_Set_RX_Pad:
  mov   r5, #0x40                                     // load RX pad configuration value
  str   r5, [r4, #0x08]                               // store value into GPIO1 pad register
.UART_Init_Disable_UART:
  ldr   r4, =UART0_BASE                               // load UART0 base address
  mov   r5, #0                                        // load UART disable value
  str   r5, [r4, #0x30]                               // store value into UARTCR register
.UART_Init_Set_Baud:
  mov   r5, #6                                        // load integer baud divisor
  str   r5, [r4, #0x24]                               // store value into UARTIBRD register
  mov   r5, #33                                       // load fractional baud divisor
  str   r5, [r4, #0x28]                               // store value into UARTFBRD register
.UART_Init_Set_Line_Control:
  mov   r5, #0x70                                     // load FIFO enable and 8-bit value
  str   r5, [r4, #0x2C]                               // store value into UARTLCR_H register
.UART_Init_Enable_UART:
  mov   r5, #3                                        // load RXE and TXE bits
  lsl   r5, r5, #8                                    // shift RXE and TXE into bits 8-9
  orr   r5, #1                                        // set the UARTEN bit
  str   r5, [r4, #0x30]                               // store value into UARTCR register
.UART_Init_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller

/**
 * @brief   UART0 transmit (blocking).
 *
 * @details The byte to transmit is passed in r0. Waits for the TX FIFO to
 *          be not full, then writes the lowest 8 bits of r0 to UART0.
 *
 * @param   r0  byte to transmit (lower 8 bits used)
 * @retval  None
 */
.type UART0_Out, %function
.global UART0_Out
UART0_Out:
.UART0_Out_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.UART0_Out_Wait_Not_Full:
  ldr   r4, =UART0_BASE                               // load UART0 base address
  ldr   r5, [r4, #0x18]                               // load value inside UARTFR register
  tst   r5, #(1<<5)                                   // test the TXFF bit
  bne   .UART0_Out_Wait_Not_Full                      // branch until TX FIFO is not full
.UART0_Out_Write_Data:
  and   r5, r0, #0xFF                                 // keep the lower 8 bits of the byte
  str   r5, [r4]                                      // store byte into UARTDR register
.UART0_Out_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller

/**
 * @brief   UART0 receive (blocking).
 *
 * @details Waits for the RX FIFO to be not empty, then reads a byte from
 *          UART0 into r0.
 *
 * @param   None
 * @retval  r0  received byte (lower 8 bits valid)
 */
.type UART0_In, %function
.global UART0_In
UART0_In:
.UART0_In_Push_Registers:
  push  {r4-r12, lr}                                  // push registers r4-r12, lr to the stack
.UART0_In_Wait_Not_Empty:
  ldr   r4, =UART0_BASE                               // load UART0 base address
  ldr   r5, [r4, #0x18]                               // load value inside UARTFR register
  tst   r5, #(1<<4)                                   // test the RXFE bit
  bne   .UART0_In_Wait_Not_Empty                      // branch until RX FIFO is not empty
.UART0_In_Read_Data:
  ldr   r5, [r4]                                      // load value inside UARTDR register
  mov   r0, r5                                        // move received byte into return register
.UART0_In_Pop_Registers:
  pop   {r4-r12, lr}                                  // pop registers r4-r12, lr from the stack
  bx    lr                                            // return to caller
