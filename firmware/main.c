#include <stdint.h>
static volatile uint32_t *const led = (volatile uint32_t *)0x10000000u;
static volatile uint32_t *const tx  = (volatile uint32_t *)0x10000004u;
static volatile uint32_t total;
int main(void) {
    for (uint32_t i = 1; i <= 5; ++i)
        total += i;
    *led = total;
    *tx = 'O'; *tx = 'K'; *tx = '\n';
    return 0;
}
