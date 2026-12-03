/*
   RadioMaster TX16S firmware layout for the STM32F429 PA12 erratum.
*/

INCLUDE definitions.ld

/* Define output sections */
SECTIONS
{
  .bootloader :
  {
    FILL(0xFFFF)
    KEEP(*(.bootloader))
    . = BOOTLOADER_SIZE;
  } > REGION_BOOTLOADER

  /* Used only with H7 */
  .firmware_header (READONLY) :
  {
    KEEP(*(.fwdescription))
  } > REGION_TEXT_STORAGE

  /* ISR vector to be loaded */
  .isr_vector :
  {
    . = ALIGN(4);
    _sisr_vector = .;
    KEEP(*(.isr_vector))

    . = ALIGN(4);
    _eisr_vector = .;
  } > REGION_ISR_VECT AT> REGION_TEXT_STORAGE

  _isr_load = LOADADDR(.isr_vector);

  /* SD bootloaders look for the firmware tag near the application start.
     Keep it ahead of the flash images for relocated RAM sections. */
  .firmware_version (READONLY) :
  {
    KEEP(*(.fwversiondata))
  } > REGION_TEXT_STORAGE

  /* Hot interrupt-path code (USB device stack, MSC storage glue, SDIO
     diskio) executed from RAM: on some TX16S units, instruction
     fetches from the upper flash bank get corrupted under heavy
     IRQ/DMA load (USB crash, EdgeTX#5899); claimed before .text so
     these input sections land here. Requires non-LTO objects. */
  .fastcode :
  {
    . = ALIGN(4);
    _sfastcode = .;
    *ll_usb*(.text .text.*)
    *hal_pcd*(.text .text.*)
    *usb_driver*(.text .text.*)
    *usbd_conf*(.text .text.*)
    *usbd_core*(.text .text.*)
    *usbd_ioreq*(.text .text.*)
    *usbd_ctlreq*(.text .text.*)
    *usbd_msc*(.text .text.*)
    *usbd_storage_msd*(.text .text.*)
    *diskio_sdio*(.text .text.*)
    . = ALIGN(4);
    _efastcode = .;
  } > REGION_BSS AT> REGION_TEXT_STORAGE

  _fastcode_load = LOADADDR(.fastcode);

  /* Shared C++ templates must be claimed before the UI object files.
     On this target the code executes directly from flash bank 1. */
  .text.shared (READONLY) :
  {
    . = ALIGN(4);
    *(.text._ZSt* .text._ZNSt* .text._ZNKSt* .text._ZN9__gnu_cxx*)
    *(.text._Znwj .text._Znwm .text._Znaj .text._Znam)
    *(.text._ZdlPv* .text._ZdaPv*)
    *(.rodata._ZSt* .rodata._ZNSt* .rodata._ZNKSt*)
    *(.rodata._ZTVSt* .rodata._ZTVNSt*)
    . = ALIGN(4);
  } > REGION_TEXT

  INCLUDE pre_text_sections.ld

  /* Main code section */
  .text (READONLY) :
  {
    FILL(0xFFFF)
    CREATE_OBJECT_SYMBOLS

    _stext = .;

    INCLUDE common_text.ld

    . = ALIGN(4);
    _etext = .;
  } > REGION_TEXT AT> REGION_TEXT_STORAGE

  _text_load = LOADADDR(.text);

  INCLUDE common_sections.ld

  /* Assets in FLASH only (REGION_ASSETS: same as REGION_TEXT_STORAGE
     on most targets, flash bank 2 on TX16S/F429) */
  .flash (READONLY) :
  {
    . = ALIGN(4);
    _sflash = .;
    *(.flash)

    . = ALIGN(4);
    _eflash = .;
  } > REGION_ASSETS

  .text_end_section : {} > REGION_TEXT AT > REGION_TEXT_STORAGE
  /* .flash is the highest LMA of the image on every target */
  _firmware_length = (LOADADDR(.flash) + SIZEOF(.flash)) - LOADADDR(.firmware_header);
  _firmware_version = LOADADDR(.firmware_version);
}
