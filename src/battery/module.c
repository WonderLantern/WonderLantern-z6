#include <stdint.h>

int render_battery(const uint32_t *image);

static void draw(const uint32_t *image)
{
    if (!render_battery(image))
        ((void (*)(const uint32_t *))0x10432351)(image);
}

__attribute__((section(".text.start"))) uintptr_t battery_start(void)
{
    return (uintptr_t)draw;
}
