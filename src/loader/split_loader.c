/* The card-ready boot task owns all writes. PTP can only acquire a ready mount. */
#include <stddef.h>
#include <stdint.h>

#ifndef CARDIO_SLOT
#error CARDIO_SLOT is required
#endif

#define ROM(address, type) ((type)(uintptr_t)(address))
#define AT(address) ((const char *)(uintptr_t)(address))
#define SECTION(name) __attribute__((noinline, section(name)))
#define DMB() __asm__ volatile("dmb sy" ::: "memory")
#define DSB() __asm__ volatile("dsb sy" ::: "memory")
#define ISB() __asm__ volatile("isb sy" ::: "memory")

#define CONTEXT ROM(0x1002dab5, CommonContext *(*)(void))
#define SLOW_BOOT ROM(0x10d49a03, unsigned (*)(void *))
#define OPEN ROM(0x1027db33, int (*)(const char *, unsigned, unsigned))
#define CLOSE ROM(0x1027db5d, int (*)(int))
#define READ ROM(0x1027dba9, int (*)(int, void *, unsigned, unsigned *))
#define SEEK ROM(0x1027dc07, int (*)(int, unsigned, unsigned, unsigned *))
#define ALLOC ROM(0x10164a45, void *(*)(unsigned, unsigned))
#define FREE ROM(0x10164a57, void (*)(void *))
#define CRC ROM(0x10d32401, unsigned (*)(const void *, unsigned, unsigned))
#define CLEAN_CODE ROM(0x100398b0, void (*)(void *, unsigned))
#define INVALIDATE_CODE ROM(0x10039890, void (*)(void *, unsigned))

enum {
    BODY_BYTES = 0x6000,
    CARD_KIND = 0x43415244,
    SEED_KIND = 0x53454544,
    PAIR = 0x53000000 | CARDIO_SLOT,
    COOKIE = 0x33000000 | CARDIO_SLOT,
    COMMON_MAGIC = 0x52425353,
};

typedef struct {
    volatile uint32_t ready;
    unsigned attempted_generation;
    uint32_t *body;
    void *allocation;
} CardioMount;

typedef struct CommonContext CommonContext;
typedef struct {
    uint8_t original[24];
    volatile uint32_t generation;
    uint32_t sound_error;
    CommonContext *context;
    uint32_t magic;
    uint32_t worker[2];
    CardioMount cardio;
} CommonMount;

struct CommonContext {
    uint8_t original[244];
    CommonMount *volatile mount;
    uint32_t magic;
};

typedef struct {
    uint32_t magic, abi, firmware, entry, length, crc, reserved[2];
} PacketHeader;

_Static_assert(sizeof(PacketHeader) == 32, "packet header");
_Static_assert(offsetof(CommonContext, mount) == 244, "common context ABI");
_Static_assert(offsetof(CommonMount, cardio) == 48, "common mount ABI");
_Static_assert(sizeof(CommonMount) == 64, "common mount allocation size");
_Static_assert(offsetof(CardioMount, body) == 8, "CardIO dispatch ABI");

SECTION(".split_common") static CommonMount *live_common(void)
{
    CommonContext *context = CONTEXT();
    if (!context)
        return 0;
    CommonMount *owner = context->mount;
    if (!owner || ((uintptr_t)owner & 3))
        return 0;
    DMB();
    if (context->magic != COMMON_MAGIC || owner->magic != COMMON_MAGIC ||
        owner->context != context)
        return 0;
    return owner;
}

SECTION(".split_owner") CardioMount *cardio_owner(void)
{
    CommonMount *owner = live_common();
    if (!owner || owner->cardio.ready != 1)
        return 0;
    DMB();
    return &owner->cardio;
}

SECTION(".split_header") static int valid_header(const PacketHeader *header)
{
    return header->magic == 0x4352365a && header->abi == 2 &&
           header->firmware == 0x03800600 && !header->entry &&
           header->length == BODY_BYTES && header->crc <= 0xffff &&
           !header->reserved[0] && !header->reserved[1];
}

SECTION(".split_validate") static int valid_body(PacketHeader *header, const uint32_t *body, unsigned kind)
{
    if (body[0] || body[1] != 0x53435353 || body[2] != 81 || body[3] != PAIR ||
        body[0x5ff0 / 4] != kind || !body[0x5ff4 / 4] ||
        body[0x5ff8 / 4] != COOKIE || body[0x5ffc / 4])
        return 0;
    unsigned expected_crc = header->crc;
    header->crc = 0;
    return CRC(body, BODY_BYTES, CRC(header, sizeof(*header), 0)) == expected_crc;
}

SECTION(".split_read_exact") static int read_exact(int file, void *buffer, unsigned bytes)
{
    unsigned read = (unsigned)-1;
    return READ(file, buffer, bytes, &read) == 0 && read == bytes;
}

SECTION(".split_read_mount") static void *read_mount(const char *path, unsigned kind)
{
    int file = OPEN(path, 0, 32);
    if (file < 0)
        return 0;

    PacketHeader header;
    unsigned offset = (unsigned)-1;
    const unsigned packet_bytes = BODY_BYTES + sizeof(header);
    if (SEEK(file, 0, 2, &offset) != 1 || offset != packet_bytes) {
        CLOSE(file);
        return 0;
    }
    offset = (unsigned)-1;
    if (SEEK(file, 0, 0, &offset) != 1 || offset != 0 ||
        !read_exact(file, &header, sizeof(header)) || !valid_header(&header)) {
        CLOSE(file);
        return 0;
    }

    void *raw = ALLOC(BODY_BYTES + 127, 0);
    if (!raw) {
        CLOSE(file);
        return 0;
    }
    uint32_t *body = (void *)(((uintptr_t)raw + 63) & ~(uintptr_t)63);
    int complete = read_exact(file, body, BODY_BYTES);
    if (CLOSE(file) != 0 || !complete || !valid_body(&header, body, kind)) {
        FREE(raw);
        return 0;
    }
    return raw;
}

SECTION(".split_sync") static void *load_cardio(void)
{
    void *allocation = read_mount(AT(0x1002e9c4), CARD_KIND);
    if (!allocation)
        allocation = read_mount(AT(0x1002e9d4), CARD_KIND);
    if (!allocation)
        allocation = read_mount(AT(0x1002e99c), SEED_KIND);
    if (allocation) {
        void *body = (void *)(((uintptr_t)allocation + 63) & ~(uintptr_t)63);
        CLEAN_CODE(body, BODY_BYTES);
        DSB();
        INVALIDATE_CODE(body, BODY_BYTES);
        DSB();
        ISB();
    }
    return allocation;
}

SECTION(".split_boot") unsigned cardio_boot(void *context)
{
    unsigned slow_status = SLOW_BOOT(context);
    CommonMount *owner = live_common();
    if (!owner || owner->cardio.ready)
        return slow_status;

    unsigned generation = owner->generation;
    unsigned stamp = generation | 0x80000000u;
    unsigned attempted = owner->cardio.attempted_generation;
    if (attempted == stamp || !__atomic_compare_exchange_n(&owner->cardio.attempted_generation,
            &attempted, stamp, 0, __ATOMIC_ACQ_REL, __ATOMIC_RELAXED))
        return slow_status;
    void *allocation = load_cardio();
    if (live_common() != owner || owner->generation != generation) {
        if (allocation)
            FREE(allocation);
        return slow_status;
    }
    if (allocation) {
        owner->cardio.allocation = allocation;
        owner->cardio.body = (void *)(((uintptr_t)allocation + 63) & ~(uintptr_t)63);
        DMB();
        owner->cardio.ready = 1;
    }
    return slow_status;
}
