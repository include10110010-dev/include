#===============================================================================
# Makefile for Bluetooth Intelligent Car (STM32F103ZE)
# Toolchain: ARM GNU GCC (arm-none-eabi-gcc)
#===============================================================================

# Toolchain prefix
PREFIX = arm-none-eabi-

CC      = $(PREFIX)gcc
CXX     = $(PREFIX)g++
AS      = $(PREFIX)gcc -x assembler-with-cpp
OBJCOPY = $(PREFIX)objcopy
OBJDUMP = $(PREFIX)objdump
SIZE    = $(PREFIX)size
GDB     = $(PREFIX)gdb

# Project directories
ROOT    = ..
BUILD   = build
TARGET  = demoPro

#-------------------------------------------------------------------------------
# MCU / Architecture flags
# STM32F103ZE: Cortex-M3, 512K Flash, 64K RAM
#-------------------------------------------------------------------------------
CPU     = -mcpu=cortex-m3
FPU     =
FLOAT-ABI =
MCU     = $(CPU) -mthumb $(FPU) $(FLOAT-ABI)

#-------------------------------------------------------------------------------
# Preprocessor defines
#-------------------------------------------------------------------------------
DEFS    = -DSTM32F10X_HD
DEFS   += -DUSE_STDPERIPH_DRIVER

#-------------------------------------------------------------------------------
# Include paths
#-------------------------------------------------------------------------------
INC     = -I$(ROOT)/apps
INC    += -I$(ROOT)/drivers/inc
INC    += -I$(ROOT)/libraries/CMSIS/CM3/CoreSupport
INC    += -I$(ROOT)/libraries/CMSIS/CM3/DeviceSupport/ST/STM32F10x
INC    += -I$(ROOT)/libraries/STM32F10x_StdPeriph_Driver/inc

#-------------------------------------------------------------------------------
# C compiler flags
#-------------------------------------------------------------------------------
CFLAGS  = $(MCU) $(DEFS) $(INC)
CFLAGS += -Wall -Wextra -Wshadow
CFLAGS += -Os
CFLAGS += -ffunction-sections -fdata-sections
CFLAGS += -std=c99
CFLAGS += -fno-common
CFLAGS += -g3 -gdwarf-2

#-------------------------------------------------------------------------------
# Linker flags
#-------------------------------------------------------------------------------
LDSCRIPT = stm32f103xe.ld

LDFLAGS  = $(MCU) -T$(LDSCRIPT)
LDFLAGS += -Wl,-Map=$(BUILD)/$(TARGET).map,--cref
LDFLAGS += -Wl,--gc-sections
LDFLAGS += --specs=nosys.specs
LDFLAGS += -lm

#-------------------------------------------------------------------------------
# Source files
#-------------------------------------------------------------------------------

# User application sources
C_SOURCES  = $(wildcard $(ROOT)/apps/*.c)
C_SOURCES += $(wildcard $(ROOT)/drivers/src/*.c)

# CMSIS system init
C_SOURCES += $(ROOT)/libraries/CMSIS/CM3/DeviceSupport/ST/STM32F10x/system_stm32f10x.c

# STM32F10x Standard Peripheral Library (all source files in the directory)
C_SOURCES += $(wildcard $(ROOT)/libraries/STM32F10x_StdPeriph_Driver/src/*.c)

# GCC startup file (RIDE7 / GCC format)
ASM_SOURCE  = $(ROOT)/libraries/CMSIS/CM3/DeviceSupport/ST/STM32F10x/startup/gcc_ride7/startup_stm32f10x_hd.s

#-------------------------------------------------------------------------------
# Object files (all placed in build/)
#-------------------------------------------------------------------------------
C_OBJECTS  = $(addprefix $(BUILD)/, $(notdir $(C_SOURCES:.c=.o)))
ASM_OBJECT = $(BUILD)/startup_stm32f10x_hd.o
OBJECTS    = $(C_OBJECTS) $(ASM_OBJECT)

#-------------------------------------------------------------------------------
# VPATH: search source files in these directories
#-------------------------------------------------------------------------------
VPATH  = $(ROOT)/apps
VPATH += $(ROOT)/drivers/src
VPATH += $(ROOT)/libraries/CMSIS/CM3/DeviceSupport/ST/STM32F10x
VPATH += $(ROOT)/libraries/STM32F10x_StdPeriph_Driver/src

#===============================================================================
# Build targets
#===============================================================================

.PHONY: all clean flash debug

all: $(BUILD)/$(TARGET).elf $(BUILD)/$(TARGET).hex $(BUILD)/$(TARGET).bin

#------- C source files (generic pattern rule) -------
$(BUILD)/%.o: %.c | $(BUILD)
	@echo "  CC    $<"
	@$(CC) $(CFLAGS) -c $< -o $@

#------- Startup assembly file -------
$(BUILD)/startup_stm32f10x_hd.o: $(ASM_SOURCE) | $(BUILD)
	@echo "  AS    $<"
	@$(AS) $(MCU) $(DEFS) $(INC) -c $< -o $@

#------- Link -------
$(BUILD)/$(TARGET).elf: $(OBJECTS)
	@echo "  LD    $@"
	@$(CC) $(LDFLAGS) $(OBJECTS) -o $@
	@$(SIZE) $@

#------- Binary / Hex -------
$(BUILD)/%.hex: $(BUILD)/%.elf
	@echo "  HEX   $@"
	@$(OBJCOPY) -O ihex $< $@

$(BUILD)/%.bin: $(BUILD)/%.elf
	@echo "  BIN   $@"
	@$(OBJCOPY) -O binary $< $@

#------- Build directory -------
$(BUILD):
	@mkdir $@

#------- Clean -------
clean:
	@echo "  CLEAN $(BUILD)/"
	@rm -rf $(BUILD)

#------- Flash using OpenOCD + ST-Link -------
flash: $(BUILD)/$(TARGET).bin
	openocd -f interface/stlink.cfg -f target/stm32f1x.cfg \
	        -c "program $(BUILD)/$(TARGET).bin 0x08000000 verify reset exit"

#------- Debug with GDB -------
debug: $(BUILD)/$(TARGET).elf
	openocd -f interface/stlink.cfg -f target/stm32f1x.cfg & \
	sleep 1; \
	$(GDB) -ex "target remote localhost:3333" \
	       -ex "monitor reset halt" \
	       -ex "load" \
	       -ex "monitor reset init" \
	       $(BUILD)/$(TARGET).elf
