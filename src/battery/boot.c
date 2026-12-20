#include <stddef.h>
#include <stdint.h>

#define SECTION(name) __attribute__((noinline, section(name)))
#define ROM(address, type) ((type)(uintptr_t)(address))

enum { BODY_SIZE = 0x4000, ENTRY_OFFSET = 0x40, MOUNT_SIZE = 72 };

typedef struct {
    uint32_t stock[6];
    volatile uint32_t generation;
    uint32_t stock_and_cardio[9];
    volatile uintptr_t callback;
    uint32_t attempted;
} Mount;

typedef struct {
    uint32_t magic, abi, firmware, entry, length, crc, reserved[2];
} Header;

_Static_assert(sizeof(Header) == 32, "card packet header");
_Static_assert(offsetof(Mount, callback) == 64, "existing mount ABI");
_Static_assert(sizeof(Mount) == MOUNT_SIZE, "common allocation size");

#define STOCK_BOOT ROM(0x10d31f79, unsigned (*)(void *))
#define LIVE_MOUNT ROM(0x10d32025, Mount *(*)(void))
#define OPEN ROM(0x1027db33, int (*)(const char *, unsigned, unsigned))
#define CLOSE ROM(0x1027db5d, int (*)(int))
#define SEEK ROM(0x1027dc07, int (*)(int, unsigned, unsigned, unsigned *))
#define READ_EXACT ROM(0x10d32135, int (*)(int, void *, unsigned))
#define ALLOC ROM(0x10164a45, void *(*)(unsigned, unsigned))
#define FREE ROM(0x10164a57, void (*)(void *))
#define CRC ROM(0x10d32401, unsigned (*)(const void *, unsigned, unsigned))
#define CLEAN ROM(0x100398b0, void (*)(const void *, unsigned))
#define INVALIDATE ROM(0x10039890, void (*)(const void *, unsigned))
#define STOCK_DRAW ROM(0x10432351, void (*)(const uint32_t *))

const char battery_path[] __attribute__((section(".battery_path"))) = "A:\\BATDISP.BIN";

static uint32_t *body_of(void *allocation)
{
    return (uint32_t *)(((uintptr_t)allocation + 63) & ~(uintptr_t)63);
}

SECTION(".battery_format") static int valid_header(const Header *header)
{
    return header->magic == 0x4352365a && header->abi == 2 &&
           header->firmware == 0x03800600 && header->entry == ENTRY_OFFSET &&
           header->length == BODY_SIZE && header->crc <= 0xffff &&
           !header->reserved[0] && !header->reserved[1];
}

SECTION(".battery_size") static int expected_size(int file)
{
    unsigned offset = 0;
    return SEEK(file, 0, 2, &offset) == 1 && offset == sizeof(Header) + BODY_SIZE;
}

SECTION(".battery_header") static int read_header(int file, Header *header)
{
    if (!expected_size(file))
        return 0;
    unsigned offset = ~0u;
    return SEEK(file, 0, 0, &offset) == 1 && !offset &&
           READ_EXACT(file, header, sizeof(*header)) && valid_header(header);
}

SECTION(".battery_body") static int valid_body(Header *header, const uint32_t *body)
{
    unsigned expected_crc = header->crc;
    header->crc = 0;
    return body[0] == 0x33445242 &&
           CRC(body, BODY_SIZE, CRC(header, sizeof(*header), 0)) == expected_crc;
}

SECTION(".battery_load") static void *read_module(void)
{
    int file = OPEN(battery_path, 0, 32);
    if (file < 0)
        return 0;

    Header header;
    void *allocation = read_header(file, &header) ? ALLOC(BODY_SIZE + 63, 0) : 0;
    if (!allocation) {
        CLOSE(file);
        return 0;
    }

    uint32_t *body = body_of(allocation);
    int complete = READ_EXACT(file, body, BODY_SIZE);
    if (CLOSE(file) != 0 || !complete || !valid_body(&header, body)) {
        FREE(allocation);
        return 0;
    }
    return allocation;
}

SECTION(".battery_activate") static uintptr_t start_module(void *allocation)
{
    uint32_t *body = body_of(allocation);
    CLEAN(body, BODY_SIZE);
    __asm__ volatile("dsb sy" ::: "memory");
    INVALIDATE(body, BODY_SIZE);
    __asm__ volatile("dsb sy\n isb" ::: "memory");

    uintptr_t callback = ((uintptr_t (*)(void))((uintptr_t)body + ENTRY_OFFSET + 1))();
    if ((callback & 1) == 0 || callback < (uintptr_t)body + ENTRY_OFFSET ||
        callback >= (uintptr_t)body + BODY_SIZE)
        return 0;
    return callback;
}

SECTION(".battery_current") static int current(Mount *owner, unsigned generation)
{
    return LIVE_MOUNT() == owner && owner->generation == generation;
}

/* Re-check the generation after both removable media I/O and module startup. */
SECTION(".battery_publish") static void publish(Mount *owner, unsigned generation, void *allocation)
{
    if (current(owner, generation)) {
        uintptr_t callback = start_module(allocation);
        if (callback && current(owner, generation)) {
            __atomic_store_n(&owner->callback, callback, __ATOMIC_RELEASE);
            return;
        }
    }
    FREE(allocation);
}

SECTION(".battery_boot") unsigned battery_boot(void *context)
{
    unsigned result = STOCK_BOOT(context);
    Mount *owner = LIVE_MOUNT();
    if (!owner || owner->callback)
        return result;

    unsigned generation = owner->generation;
    unsigned stamp = generation | 0x80000000u;
    if (owner->attempted == stamp)
        return result;
    /* Only the existing card-ready task initiates a load. */
    owner->attempted = stamp;

    void *allocation = read_module();
    if (allocation)
        publish(owner, generation, allocation);
    return result;
}

SECTION(".battery_dispatch") void battery_dispatch(const uint32_t *image)
{
    Mount *owner = LIVE_MOUNT();
    uintptr_t callback = owner ? __atomic_load_n(&owner->callback, __ATOMIC_ACQUIRE) : 0;
    if (callback)
        ((void (*)(const uint32_t *))callback)(image);
    else
        STOCK_DRAW(image);
}
