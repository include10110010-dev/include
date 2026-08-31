/*==============================================================================
 * Linker script for STM32F103ZE (High Density)
 *   512K Flash @ 0x08000000
 *    64K RAM  @ 0x20000000
 *
 * Compatible with: arm-none-eabi-gcc + gcc_ride7 startup
 *============================================================================*/

ENTRY(Reset_Handler)

_estack = ORIGIN(RAM) + LENGTH(RAM);    /* Top of stack */

MEMORY
{
  FLASH (rx) : ORIGIN = 0x08000000, LENGTH = 512K
  RAM  (rwx) : ORIGIN = 0x20000000, LENGTH =  64K
}

SECTIONS
{
  /*--------------------------------------------------------------------------
   * Interrupt vector table — must be at the start of flash
   *--------------------------------------------------------------------------*/
  .isr_vector :
  {
    . = ALIGN(4);
    KEEP(*(.isr_vector))
    . = ALIGN(4);
  } >FLASH

  /*--------------------------------------------------------------------------
   * Code and read-only data
   *--------------------------------------------------------------------------*/
  .text :
  {
    . = ALIGN(4);
    *(.text)
    *(.text*)
    *(.glue_7)
    *(.glue_7t)
    *(.eh_frame)

    KEEP(*(.init))
    KEEP(*(.fini))

    . = ALIGN(4);
    _etext = .;
  } >FLASH

  /*--------------------------------------------------------------------------
   * Constant data (placed in flash)
   *--------------------------------------------------------------------------*/
  .rodata :
  {
    . = ALIGN(4);
    *(.rodata)
    *(.rodata*)
    . = ALIGN(4);
  } >FLASH

  /*--------------------------------------------------------------------------
   * ARM exception unwinding (read-only, flash)
   *--------------------------------------------------------------------------*/
  .ARM.extab :
  {
    *(.ARM.extab* .gnu.linkonce.armextab.*)
  } >FLASH

  .ARM.exidx :
  {
    __exidx_start = .;
    *(.ARM.exidx* .gnu.linkonce.armexidx.*)
    __exidx_end = .;
  } >FLASH

  /*--------------------------------------------------------------------------
   * Initialised data — stored in flash, copied to RAM at startup
   *--------------------------------------------------------------------------*/
  _sidata = LOADADDR(.data);

  .data :
  {
    . = ALIGN(4);
    _sdata = .;
    *(.data)
    *(.data*)
    . = ALIGN(4);
    _edata = .;
  } >RAM AT> FLASH

  /*--------------------------------------------------------------------------
   * Uninitialised data (BSS) — zero-filled at startup
   *--------------------------------------------------------------------------*/
  .bss :
  {
    . = ALIGN(4);
    _sbss = .;
    __bss_start__ = _sbss;
    *(.bss)
    *(.bss*)
    *(COMMON)
    . = ALIGN(4);
    _ebss = .;
    __bss_end__ = _ebss;
  } >RAM

  /*--------------------------------------------------------------------------
   * Heap — used by malloc / newlib _sbrk
   *--------------------------------------------------------------------------*/
  .heap :
  {
    . = ALIGN(4);
    __heap_start__ = .;
    PROVIDE(end = .);
    PROVIDE(_end = .);
    . += 0x200;
    __heap_end__ = .;
  } >RAM

  /*--------------------------------------------------------------------------
   * Stack — top of stack = _estack (defined above at end of RAM)
   *--------------------------------------------------------------------------*/
  .stack :
  {
    . = ALIGN(8);
    . += 0x400;
    _stack_top = .;
  } >RAM
}
