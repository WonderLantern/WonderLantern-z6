#include <stdint.h>

enum { STRIDE = 64, HEIGHT = 32, LEFT = 12, RIGHT = 56, TOP = 9, BOTTOM = 23 };
static uint8_t mask[STRIDE * HEIGHT] __attribute__((aligned(64), section(".module_data")));
static uint32_t busy __attribute__((section(".module_data")));

static const uint16_t digits[] = {
    0x7B6F, 0x2C97, 0x73E7, 0x73CF, 0x5BC9,
    0x79CF, 0x79EF, 0x7249, 0x7BEF, 0x7BCF
};

/* Image worker descriptors have signed source and destination endpoints. */
__attribute__((section(".text.entry"))) int render_battery(const uint32_t *image)
{
    const int16_t *xy = (const int16_t *)(image + 4);
    if (*(volatile uint8_t *)0xC180AD88 != 2 ||
        image[0] != 1 || image[1] != 7 || image[3] != 0 ||
        xy[0] != 0 || xy[1] != 0 || xy[2] != 60 || xy[3] != 32 ||
        xy[4] != 2 || xy[5] != 396 || xy[6] != 62 || xy[7] != 428 ||
        (image[8] != 0xFF && image[8] != 0xFFFFFFFF) ||
        image[18] != STRIDE || image[19] != HEIGHT ||
        image[2] < 0xC0000000 || image[2] > 0xCFFFF800 || (image[2] & 63))
        return 0;

    union { uint32_t words[14]; uint8_t bytes[56]; } snapshot;
    ((void (*)(void *))0x101FBD87)(&snapshot);
    const unsigned charge = snapshot.words[6];
    if (!snapshot.words[0] || snapshot.bytes[6] != 0 ||
        snapshot.bytes[7] != 0 || snapshot.bytes[8] != 0 ||
        snapshot.bytes[9] != 1 || charge > 100)
        return 0;

    if (__atomic_exchange_n(&busy, 1, __ATOMIC_ACQUIRE))
        return 0;

    const uint8_t *stock = (const uint8_t *)(uintptr_t)image[2];
    for (unsigned row = 0; row < HEIGHT; ++row)
        for (unsigned col = 0; col < STRIDE; ++col)
            mask[row * STRIDE + col] =
                row >= TOP && row < BOTTOM && col >= LEFT && col < RIGHT ?
                0 : stock[row * STRIDE + col];

    unsigned count = charge == 100 ? 3 : charge >= 10 ? 2 : 1;
    const unsigned tens = (charge * 205u) >> 11; /* exact for charges 0–100 */
    unsigned labels[3] = { charge, charge - 10 * tens, 0 };
    if (count == 3) {
        labels[0] = 1;
        labels[1] = 0;
    } else if (count == 2) {
        labels[0] = tens;
    }
    const int outline = image[8] == 0xFF;
    int x = 34 - (int)(count * 8 - 2) / 2;
    for (unsigned i = 0; i < count; ++i, x += 8) {
        unsigned bits = digits[labels[i]];
        for (unsigned row = 0; row < 5; ++row) {
            unsigned cells = (bits >> (12 - 3 * row)) & 7;
            for (unsigned col = 0; col < 3; ++col) {
                if (!(cells & (4u >> col)))
                    continue;
                for (int dy = -outline; dy < 2 + outline; ++dy)
                    for (int dx = -outline; dx < 2 + outline; ++dx)
                        mask[(11 + 2 * row + dy) * STRIDE + x + 2 * col + dx] = 255;
            }
        }
    }
    uint32_t copy[22];
    for (unsigned i = 0; i < 22; ++i)
        copy[i] = image[i];
    copy[2] = (uint32_t)(uintptr_t)mask;
    /* Use the original image primitive, color, transform and current target.
       Keep the buffer exclusive until the native graphics queue drains. */
    ((void (*)(const void *))0x10432351)(copy);
    ((void (*)(void))0x10451B2F)();
    __atomic_store_n(&busy, 0, __ATOMIC_RELEASE);
    return 1;
}
