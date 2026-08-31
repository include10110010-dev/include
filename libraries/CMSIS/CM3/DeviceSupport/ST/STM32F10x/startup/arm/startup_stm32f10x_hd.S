/**
  ******************************************************************************
  * @file    startup_stm32f10x_hd.S
  * @author  GNU GCC version
  * @brief   STM32F103 High density startup file for arm-none-eabi-gcc
  ******************************************************************************
*/
    .syntax unified
    .arch armv7-m
    .thumb

/* Stack configuration */
    .equ Stack_Size, 0x00000400
    .section .stack, "w", %nobits
    .align 3
_stack_start:
    .space Stack_Size
_stack_end:

/* Heap configuration */
    .equ Heap_Size, 0x00000200
    .section .heap, "w", %nobits
    .align 3
_heap_start:
    .space Heap_Size
_heap_end:

    .section .text.Reset_Handler
    .weak Reset_Handler
    .type Reset_Handler, %function
Reset_Handler:
    ldr r0, =_stack_end
    mov sp, r0
    bl SystemInit
    bl main
    b .

    .weak NMI_Handler
    .type NMI_Handler, %function
NMI_Handler:
    b .

    .weak HardFault_Handler
    .type HardFault_Handler, %function
HardFault_Handler:
    b .

    .weak MemManage_Handler
    .type MemManage_Handler, %function
MemManage_Handler:
    b .

    .weak BusFault_Handler
    .type BusFault_Handler, %function
BusFault_Handler:
    b .

    .weak UsageFault_Handler
    .type UsageFault_Handler, %function
UsageFault_Handler:
    b .

    .weak SVC_Handler
    .type SVC_Handler, %function
SVC_Handler:
    b .

    .weak DebugMon_Handler
    .type DebugMon_Handler, %function
DebugMon_Handler:
    b .

    .weak PendSV_Handler
    .type PendSV_Handler, %function
PendSV_Handler:
    b .

    .weak SysTick_Handler
    .type SysTick_Handler, %function
SysTick_Handler:
    b .

/* Default IRQ Handler Macro */
.macro IRQ_HANDLER handler_name
    .weak \handler_name
    .type \handler_name, %function
\handler_name:
    b .
.endm

IRQ_HANDLER WWDG_IRQHandler
IRQ_HANDLER PVD_IRQHandler
IRQ_HANDLER TAMPER_IRQHandler
IRQ_HANDLER RTC_IRQHandler
IRQ_HANDLER FLASH_IRQHandler
IRQ_HANDLER RCC_IRQHandler
IRQ_HANDLER EXTI0_IRQHandler
IRQ_HANDLER EXTI1_IRQHandler
IRQ_HANDLER EXTI2_IRQHandler
IRQ_HANDLER EXTI3_IRQHandler
IRQ_HANDLER EXTI4_IRQHandler
IRQ_HANDLER DMA1_Channel1_IRQHandler
IRQ_HANDLER DMA1_Channel2_IRQHandler
IRQ_HANDLER DMA1_Channel3_IRQHandler
IRQ_HANDLER DMA1_Channel4_IRQHandler
IRQ_HANDLER DMA1_Channel5_IRQHandler
IRQ_HANDLER DMA1_Channel6_IRQHandler
IRQ_HANDLER DMA1_Channel7_IRQHandler
IRQ_HANDLER ADC1_2_IRQHandler
IRQ_HANDLER USB_HP_CAN1_TX_IRQHandler
IRQ_HANDLER USB_LP_CAN1_RX0_IRQHandler
IRQ_HANDLER CAN1_RX1_IRQHandler
IRQ_HANDLER CAN1_SCE_IRQHandler
IRQ_HANDLER EXTI9_5_IRQHandler
IRQ_HANDLER TIM1_BRK_IRQHandler
IRQ_HANDLER TIM1_UP_IRQHandler
IRQ_HANDLER TIM1_TRG_COM_IRQHandler
IRQ_HANDLER TIM1_CC_IRQHandler
IRQ_HANDLER TIM2_IRQHandler
IRQ_HANDLER TIM3_IRQHandler
IRQ_HANDLER TIM4_IRQHandler
IRQ_HANDLER I2C1_EV_IRQHandler
IRQ_HANDLER I2C1_ER_IRQHandler
IRQ_HANDLER I2C2_EV_IRQHandler
IRQ_HANDLER I2C2_ER_IRQHandler
IRQ_HANDLER SPI1_IRQHandler
IRQ_HANDLER SPI2_IRQHandler
IRQ_HANDLER USART1_IRQHandler
IRQ_HANDLER USART2_IRQHandler
IRQ_HANDLER USART3_IRQHandler
IRQ_HANDLER EXTI15_10_IRQHandler
IRQ_HANDLER RTCAlarm_IRQHandler
IRQ_HANDLER USBWakeUp_IRQHandler
IRQ_HANDLER TIM8_BRK_IRQHandler
IRQ_HANDLER TIM8_UP_IRQHandler
IRQ_HANDLER TIM8_TRG_COM_IRQHandler
IRQ_HANDLER TIM8_CC_IRQHandler
IRQ_HANDLER ADC3_IRQHandler
IRQ_HANDLER FSMC_IRQHandler
IRQ_HANDLER SDIO_IRQHandler
IRQ_HANDLER TIM5_IRQHandler
IRQ_HANDLER SPI3_IRQHandler
IRQ_HANDLER UART4_IRQHandler
IRQ_HANDLER UART5_IRQHandler
IRQ_HANDLER TIM6_IRQHandler
IRQ_HANDLER TIM7_IRQHandler
IRQ_HANDLER DMA2_Channel1_IRQHandler
IRQ_HANDLER DMA2_Channel2_IRQHandler
IRQ_HANDLER DMA2_Channel3_IRQHandler
IRQ_HANDLER DMA2_Channel4_5_IRQHandler

/* Vector Table */
    .section .isr_vector, "a"
    .align 2
    .globl __isr_vector
__isr_vector:
    .long _stack_end                  /* Top of Stack */
    .long Reset_Handler
    .long NMI_Handler
    .long HardFault_Handler
    .long MemManage_Handler
    .long BusFault_Handler
    .long UsageFault_Handler
    .long 0
    .long 0
    .long 0
    .long 0
    .long SVC_Handler
    .long DebugMon_Handler
    .long 0
    .long PendSV_Handler
    .long SysTick_Handler

    .long WWDG_IRQHandler
    .long PVD_IRQHandler
    .long TAMPER_IRQHandler
    .long RTC_IRQHandler
    .long FLASH_IRQHandler
    .long RCC_IRQHandler
    .long EXTI0_IRQHandler
    .long EXTI1_IRQHandler
    .long EXTI2_IRQHandler
    .long EXTI3_IRQHandler
    .long EXTI4_IRQHandler
    .long DMA1_Channel1_IRQHandler
    .long DMA1_Channel2_IRQHandler
    .long DMA1_Channel3_IRQHandler
    .long DMA1_Channel4_IRQHandler
    .long DMA1_Channel5_IRQHandler
    .long DMA1_Channel6_IRQHandler
    .long DMA1_Channel7_IRQHandler
    .long ADC1_2_IRQHandler
    .long USB_HP_CAN1_TX_IRQHandler
    .long USB_LP_CAN1_RX0_IRQHandler
    .long CAN1_RX1_IRQHandler
    .long CAN1_SCE_IRQHandler
    .long EXTI9_5_IRQHandler
    .long TIM1_BRK_IRQHandler
    .long TIM1_UP_IRQHandler
    .long TIM1_TRG_COM_IRQHandler
    .long TIM1_CC_IRQHandler
    .long TIM2_IRQHandler
    .long TIM3_IRQHandler
    .long TIM4_IRQHandler
    .long I2C1_EV_IRQHandler
    .long I2C1_ER_IRQHandler
    .long I2C2_EV_IRQHandler
    .long I2C2_ER_IRQHandler
    .long SPI1_IRQHandler
    .long SPI2_IRQHandler
    .long USART1_IRQHandler
    .long USART2_IRQHandler
    .long USART3_IRQHandler
    .long EXTI15_10_IRQHandler
    .long RTCAlarm_IRQHandler
    .long USBWakeUp_IRQHandler
    .long TIM8_BRK_IRQHandler
    .long TIM8_UP_IRQHandler
    .long TIM8_TRG_COM_IRQHandler
    .long TIM8_CC_IRQHandler
    .long ADC3_IRQHandler
    .long FSMC_IRQHandler
    .long SDIO_IRQHandler
    .long TIM5_IRQHandler
    .long SPI3_IRQHandler
    .long UART4_IRQHandler
    .long UART5_IRQHandler
    .long TIM6_IRQHandler
    .long TIM7_IRQHandler
    .long DMA2_Channel1_IRQHandler
    .long DMA2_Channel2_IRQHandler
    .long DMA2_Channel3_IRQHandler
    .long DMA2_Channel4_5_IRQHandler
    .size __isr_vector, . - __isr_vector