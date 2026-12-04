/**
 * FILE: main.s
 *
 * DESCRIPTION:
 * RP2350 Bare-Metal UART Main Application. Main application entry point
 * for the RP2350 UART driver. Contains the main loop that echoes UART
 * input to output.
 *
 * AUTHOR: Kevin Thomas
 * CREATION DATE: November 2, 2025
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
 * @brief  Entry point for initialization and setup of specific functions.
 *
 *         This function is the entry point for initializing and setting up
 *         specific functions. It enters a loop that echoes UART input to
 *         output for further execution.
 *
 * @param  None
 * @retval None
 */
.type main, %function
.global main
main:
  mov   r12, #0                                       // clear CR flag (r12 is preserved across UART0_In/UART0_Out calls)
.Loop:
  bl    Loop                                          // call function

/**
 * @brief   Infinite loop function.
 *
 * @details This function implements an infinite loop that reads a byte from
 *          UART0 and writes it back to UART0, echoing UART input to output.
 *          Backspace (0x08) and DEL (0x7F) are not echoed directly; instead
 *          the erase sequence BS, space, BS is sent so the terminal removes
 *          the last character from the display. CR (0x0D) and LF (0x0A) are
 *          echoed as CRLF so the terminal moves to a new line; an LF that
 *          immediately follows a CR is swallowed so a CRLF pair produces a
 *          single line break. The previous-byte-was-CR state is kept in r12.
 *
 * @param   None
 * @retval  None
 */
.type Loop, %function
.global Loop
Loop:
  bl    UART0_In                                      // call function
  and   r0, r0, #0xFF                                 // keep received byte only (drop UART error flags)
.Loop_Check_CR_Pair:
  cmp   r12, #0                                       // test CR flag (previous byte was CR)
  beq   .Loop_Check_Backspace                         // branch if no pending CR
  cmp   r0, #0x0A                                     // compare with line feed (LF)
  bne   .Loop_Clear_CR_Flag                           // branch if not the LF half of a CRLF pair
  mov   r12, #0                                       // clear CR flag
  b     Loop                                          // swallow LF, CRLF already sent for the CR
.Loop_Clear_CR_Flag:
  mov   r12, #0                                       // clear CR flag
.Loop_Check_Backspace:
  cmp   r0, #0x08                                     // compare with backspace (BS)
  beq   .Loop_Erase_Char                              // branch if BS
  cmp   r0, #0x7F                                     // compare with delete (DEL, sent by most terminals for Backspace)
  beq   .Loop_Erase_Char                              // branch if DEL
  cmp   r0, #0x0D                                     // compare with carriage return (CR, sent by terminals for Enter)
  beq   .Loop_Output_CR                               // branch if CR
  cmp   r0, #0x0A                                     // compare with line feed (LF)
  beq   .Loop_Output_LF                               // branch if LF on its own
  bl    UART0_Out                                     // call function
  b     Loop                                          // branch to echo again forever
.Loop_Output_CR:
  mov   r12, #1                                       // set CR flag so a following LF is swallowed
  b     .Loop_Send_CRLF                               // branch to send CRLF
.Loop_Output_LF:
  mov   r12, #0                                       // clear CR flag
.Loop_Send_CRLF:
  mov   r0, #0x0D                                     // load CR
  bl    UART0_Out                                     // call function
  mov   r0, #0x0A                                     // load LF
  bl    UART0_Out                                     // call function
  b     Loop                                          // branch to echo again forever
.Loop_Erase_Char:
  mov   r0, #0x08                                     // load BS
  bl    UART0_Out                                     // call function
  mov   r0, #0x20                                     // load space
  bl    UART0_Out                                     // call function
  mov   r0, #0x08                                     // load BS
  bl    UART0_Out                                     // call function
  b     Loop                                          // branch to echo again forever

/**
 * Test data and constants.
 * The .rodata section is used for constants and static data.
 */
.section .rodata                                      // read-only data section

/**
 * Initialized global data.
 * The .data section is used for initialized global or static variables.
 */
.section .data                                        // data section

/**
 * Uninitialized global data.
 * The .bss section is used for uninitialized global or static variables.
 */
.section .bss                                         // BSS section
