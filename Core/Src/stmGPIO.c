#include "stmGPIO.h"
#include <stdio.h>

/* Pin mode and clocks are set by MX_GPIO_Init() (generated from the .ioc). */
void my_led_initialize(void)
{
    HAL_GPIO_WritePin(LED1_GPIO_Port, LED1_Pin, GPIO_PIN_RESET);
    HAL_GPIO_WritePin(LED2_GPIO_Port, LED2_Pin, GPIO_PIN_RESET);
    printf("[stmGPIO] LEDs initialised on PA5 and PB0\r\n");
}

void my_led_set(uint16_t led_num, int level)
{
    GPIO_PinState s = level ? GPIO_PIN_SET : GPIO_PIN_RESET;
    if (led_num == 1)      HAL_GPIO_WritePin(LED1_GPIO_Port, LED1_Pin, s);
    else if (led_num == 2) HAL_GPIO_WritePin(LED2_GPIO_Port, LED2_Pin, s);
}

void my_led_blink(uint16_t led_num, uint16_t amount, uint16_t delay_ms)
{
    if (led_num != 1 && led_num != 2) return;
    for (uint16_t i = 0; i < amount; i++) {
        my_led_set(led_num, 1);
        HAL_Delay(delay_ms);
        my_led_set(led_num, 0);
        HAL_Delay(delay_ms);
    }
}
