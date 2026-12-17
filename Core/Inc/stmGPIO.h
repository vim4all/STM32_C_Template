#ifndef STMGPIO_H
#define STMGPIO_H

#include <stdint.h>
#include "main.h"

/* LED pins are named in the .ioc (LED1 = PA5, LED2 = PB0) and CubeMX
 * generates LEDx_Pin / LEDx_GPIO_Port in main.h. Change them there. */

void my_led_initialize(void);
void my_led_blink(uint16_t led_num, uint16_t amount, uint16_t delay_ms);
void my_led_set(uint16_t led_num, int level);

#endif // STMGPIO_H
