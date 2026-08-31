/**
 * @file    main.c
 * @brief   蓝牙智能小车主控程序
 *
 * 功能说明�?
 *   通过 USART1 接收蓝牙模块发送的指令字�?�，解析后控制小车执�?
 *   前进、后退、左�?、右�?、停�?、左旋、右旋等运动操作�?
 *
 * �?件连接：
 *   - PA9  : USART1 TX �? 蓝牙模块 RX
 *   - PA10 : USART1 RX �? 蓝牙模块 TX
 *   - PC6  : LED 指示�?（接收数�?时闪烁）
 *   - 电机驱动引脚�? MOTOR.h / MOTOR.c
 *
 * 通信协�??�?
 *   波特�? 9600, 8 数据�?, 1 停�??�?, 无校�?, 无流�?
 *   指令字�?�：'0'=停�?? '1'=左转 '2'=右转 '3'=后退 '4'=前进 '5'=左旋 '6'=右旋
 */

#include "MOTOR.h"
#include "stm32f10x.h"
#include "stm32f10x_gpio.h"
#include "stm32f10x_rcc.h"
#include "stm32f10x_it.h"
#include <stdio.h>
#include <stdint.h>

/*===========================================================================
 * 全局变量
 *===========================================================================*/

// 使用 volatile �?饰，防�?�编译器优化 —�? 这两�?变量会在�?�?和主�?�?�?并发访问
volatile uint8_t i;   // 暂存 USART 接收到的原�?�字节数�?
volatile uint8_t flag; // 解析后的运动指令标志，供主循�?读取

/*===========================================================================
 * USART1 �?�?服务函数
 *===========================================================================*/

/**
 * @brief  USART1 接收�?�?处理
 *
 * �? USART1 接收到一�?字节时触发�?�中�?�?
 * 1. 清除接收�?�?标志�?A
 * 2. 拉低 PC6（点�? LED），表示正在接收数据
 * 3. 读取接收到的字节，通过 switch �?�?�? flag 指令�?
 *
 * 指令映射�?
 *   '0' �? flag=0  停�?? (Stop)
 *   '1' �? flag=1  左转 (Turnleft)
 *   '2' �? flag=2  右转 (Turnright)
 *   '3' �? flag=3  后退 (Turnback)
 *   '4' �? flag=4  前进 (Turnfront)
 *   '5' �? flag=5  左旋 (Leftaround)
 *   '6' �? flag=6  右旋 (Rightaround)
 *   其他 �? 不改�? flag，保持当前状�?
 */
void USART1_IRQHandler(void)
{
    // 检查是否为"接收缓冲区非�?"�?�?
    if(USART_GetITStatus(USART1, USART_IT_RXNE) == SET)
    {
        // 清除 RXNE �?�?挂起位，准�?�接收下一字节
        USART_ClearITPendingBit(USART1, USART_IT_RXNE);

        // 拉低 PC6，点�? LED 指示正在接收数据
        GPIO_ResetBits(GPIOC, GPIO_Pin_6);

        // 读取 USART1 接收数据寄存�?，获取蓝牙模块发来的字节
        i = USART_ReceiveData(USART1);

        // 根据接收字�?��?�置运动指令标志
        switch(i)
        {
            case '0': flag = 0; break; // 停�??
            case '1': flag = 1; break; // 左转
            case '2': flag = 2; break; // 右转
            case '3': flag = 3; break; // 后退
            case '4': flag = 4; break; // 前进
            case '5': flag = 5; break; // 左旋（原地左�?�?
            case '6': flag = 6; break; // 右旋（原地右�?�?
            default: break;            // 无效指令，保持当�? flag 不变
        }
    }
}

/*===========================================================================
 * printf 重定向底层函�?
 *===========================================================================*/

/**
 * @brief  _write 系统调用重写 —�? �? printf 输出重定向到 USART1
 *
 * 此函数是 GCC newlib 标准库中 printf 的底层输出接口�?
 * 重写后，调用 printf 时数�?将通过 USART1 串口发送出去，
 * �?用于蓝牙调试输出�?
 *
 * 编译时需要添加链接选项�?--specs=nosys.specs
 *
 * @param file  文件描述符（�?使用�?
 * @param ptr   待发送数�?的指�?
 * @param len   待发送数�?的字节长�?
 * @return      实际发送的字节�?
 */
int _write(int file, char *ptr, int len)
{
    // 逐字节发送，每�?�发送后等待发送完�?
    for(int idx = 0; idx < len; idx++)
    {
        // 发送一�?字节�? USART1 数据寄存�?
        USART_SendData(USART1, (uint8_t)ptr[idx]);

        // 等待发送完成标志位（TC = Transmission Complete�?
        // 必须等待，否则连�?发送会覆盖数据寄存器�?�致丢字�?
        while(USART_GetFlagStatus(USART1, USART_FLAG_TC) == RESET);
    }
    return len;
}

/*===========================================================================
 * 主函�?
 *===========================================================================*/

/**
 * @brief  程序入口 —�? 初�?�化外�?�后进入主循�?，根�?蓝牙指令控制小车运动
 *
 * 初�?�化流程�?
 *   1. 使能 GPIOA、GPIOC、USART1 外�?�时�?
 *   2. 配置 PA9 为�?�用推挽输出（USART1 TX�?
 *   3. 配置 PA10 为浮空输入（USART1 RX�?
 *   4. 配置 PC6 为推挽输出（LED 指示�?�?
 *   5. 配置 USART1�?9600/8N1，使能收发和接收�?�?
 *   6. 配置 NVIC �?�?优先级分组和 USART1 �?�?通道
 *   7. 使能 USART1，初始化电机模块
 *
 * 主循�?�?
 *   不断�?�? flag 变量，当�?�?�?接收到新指令�? flag 改变�?
 *   主循�?立即调用对应的电机控制函数执行运动�?
 */
int main(void)
{
    // 外�?�初始化结构�?
    GPIO_InitTypeDef GPIO_InitStructure;   // GPIO �?口初始化结构�?
    USART_InitTypeDef USART_InitStructure; // USART 串口初�?�化结构�?
    NVIC_InitTypeDef NVIC_InitStructure;   // NVIC �?�?控制器初始化结构�?

    /*-----------------------------------------------------------------
     * 步�??1：使能�?��?�时�?
     * USART1 挂在 APB2 总线上，GPIOA/GPIOC 也挂�? APB2 �?
     *-----------------------------------------------------------------*/
    RCC_APB2PeriphClockCmd(RCC_APB2Periph_USART1 | RCC_APB2Periph_GPIOA | RCC_APB2Periph_GPIOC, ENABLE);

    /*-----------------------------------------------------------------
     * 步�??2：配�? GPIO
     *-----------------------------------------------------------------*/

    // PA9 —�? USART1 TX（�?�用推挽输出�?
    // 串口发送引脚需要配�?为�?�用功能推挽输出模式
    GPIO_InitStructure.GPIO_Pin = GPIO_Pin_9;              // 选择引脚 PA9
    GPIO_InitStructure.GPIO_Speed = GPIO_Speed_50MHz;      // 输出频率 50MHz
    GPIO_InitStructure.GPIO_Mode = GPIO_Mode_AF_PP;        // 复用推挽输出模式
    GPIO_Init(GPIOA, &GPIO_InitStructure);                 // 写入 GPIOA �?口配�?

    // PA10 —�? USART1 RX（浮空输入）
    // 串口接收引脚配置为浮空输入模�?
    GPIO_InitStructure.GPIO_Pin = GPIO_Pin_10;             // 选择引脚 PA10
    GPIO_InitStructure.GPIO_Mode = GPIO_Mode_IN_FLOATING;  // �?空输入模式（无内部上下拉�?
    GPIO_Init(GPIOA, &GPIO_InitStructure);                 // 写入 GPIOA �?口配�?

    // PC6 —�? LED 指示�?（推挽输出）
    // 接收数据时点�?，方便调试�?�察蓝牙通信状�?
    GPIO_InitStructure.GPIO_Pin = GPIO_Pin_6;              // 选择引脚 PC6
    GPIO_InitStructure.GPIO_Mode = GPIO_Mode_Out_PP;       // 推挽输出模式
    GPIO_InitStructure.GPIO_Speed = GPIO_Speed_50MHz;      // 输出频率 50MHz
    GPIO_Init(GPIOC, &GPIO_InitStructure);                 // 写入 GPIOC �?口配�?
    GPIO_SetBits(GPIOC, GPIO_Pin_6);                       // 默�?�输出高电平，LED 熄灭

    /*-----------------------------------------------------------------
     * 步�??3：配�? USART1 串口
     *-----------------------------------------------------------------*/
    // 参数：波特率 9600�?8 位数�?�?1 位停�?位，无校验，无硬件流�?
    USART_InitStructure.USART_BaudRate = 9600;                           // 波特�? 9600 bps
    USART_InitStructure.USART_WordLength = USART_WordLength_8b;          // 数据位：8 �?
    USART_InitStructure.USART_StopBits = USART_StopBits_1;               // 停�??位：1 �?
    USART_InitStructure.USART_Parity = USART_Parity_No;                  // 校验位：�?
    USART_InitStructure.USART_HardwareFlowControl = USART_HardwareFlowControl_None; // �?件流控：�?
    USART_InitStructure.USART_Mode = USART_Mode_Rx | USART_Mode_Tx;      // 使能收发双模�?
    USART_Init(USART1, &USART_InitStructure);                            // 写入 USART1 配置

    // 使能 USART1 接收�?�?（RXNE = RX Not Empty，接收到数据时触发中�?�?
    USART_ITConfig(USART1, USART_IT_RXNE, ENABLE);

    /*-----------------------------------------------------------------
     * 步�??4：配�? NVIC �?�?控制�?
     *-----------------------------------------------------------------*/
    // 设置�?�?优先级分组为�?2组（2位抢占优先级 / 2位响应优先级�?
    NVIC_PriorityGroupConfig(NVIC_PriorityGroup_2);

    NVIC_InitStructure.NVIC_IRQChannel = USART1_IRQn;              // �?�?通道：USART1 全局�?�?
    NVIC_InitStructure.NVIC_IRQChannelPreemptionPriority = 3;      // 抢占优先级：3�?0最高，数值越大优先级越低�?
    NVIC_InitStructure.NVIC_IRQChannelSubPriority = 3;             // 响应优先级：3
    NVIC_InitStructure.NVIC_IRQChannelCmd = ENABLE;                // 使能此中�?通道
    NVIC_Init(&NVIC_InitStructure);                                // 写入 NVIC 配置

    /*-----------------------------------------------------------------
     * 步�??5：使能�?��?�，初�?�化电机
     *-----------------------------------------------------------------*/
    USART_Cmd(USART1, ENABLE);  // �?�? USART1，开始工�?
    MotorInit();                // 初�?�化电机驱动 GPIO 和定时器 PWM

    /*-----------------------------------------------------------------
     * 步�??6：主�?�? —�? 根据 flag 执�?��?�应运动控制
     *
     * flag 值由 USART1 �?�?服务函数更新（由蓝牙指令设置），
     * 主循�?持续�?�? flag，一旦变化立即切换运动状态�?
     * 这�??"�?�?接收 + 主循�?�?�?"的�?��?�简单可靠，
     * 适合对实时性�?�求不高的蓝牙遥控场�?�?
     *-----------------------------------------------------------------*/
    while(1)
    {
        switch(flag)
        {
            case 0: Stop();        break; // 停�??：所有电机停�?
            case 1: Turnleft();    break; // 左转：右侧电机�?�转，左侧停�?/反转
            case 2: Turnright();   break; // 右转：左侧电机�?�转，右侧停�?/反转
            case 3: Turnback();    break; // 后退：两侧电机同时反�?
            case 4: Turnfront();   break; // 前进：两侧电机同时�?�转
            case 5: Leftaround();  break; // 左旋：原地逆时针旋�?（差速转向）
            case 6: Rightaround(); break; // 右旋：原地顺时针旋转（差速转向）
            default: Stop();       break; // �?知指令，默�?�停�?（安全兜底）
        }
    }
}
