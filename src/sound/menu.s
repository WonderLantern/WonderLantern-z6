CORE_START:
movs r0,#1
bx lr
.word 0x53435353
.word 81
.word 3976812746
.word PATH_PROVIDER-CORE_START
.word CAN_SELECT-CORE_START
.word CHOOSE-CORE_START
.word PREVIEW-CORE_START
.word SOUND_SELECT-CORE_START
.word LOAD_COMMIT-CORE_START
.word PREVIEW_DONE-CORE_START
.word PREVIEW_CLEANUP-CORE_START
.word NODE_HELPER-CORE_START
.word LZ-CORE_START
.word UNPACK-CORE_START
.word SUCCESS_CLEAR-CORE_START
.word UI_INIT-CORE_START
.word OWNER-CORE_START
.word TEXT-CORE_START
.word GETNODE-CORE_START
.word NAV-CORE_START
.word ENABLED-CORE_START
.word READY-CORE_START
.word DISPATCH-CORE_START
.word BUSY-CORE_START
.word WORKER_CONTROL-CORE_START
.word BUSINESS-CORE_START
.word CLEANUP_KICK-CORE_START
.word LOADER_CALLBACK-CORE_START
.word CFG_CLEAN-CORE_START
.word CFG_AUTO_LOAD-CORE_START
.word CFG_CRC-CORE_START
.word CFG_LOAD-CORE_START
.word CFG_VALID-CORE_START
.word CFG_SEEK-CORE_START
.word CFG_SEEK_FINISH-CORE_START
.word CFG_PACK-CORE_START
.word CFG_PATH-CORE_START
.word CFG_SAVE-CORE_START
.word CFG_SAVE_OPEN-CORE_START
.word CFG_SAVE_WRITE-CORE_START
.word CFG_SAVE_VERIFY-CORE_START
.word CFG_SAVE_CLOSE-CORE_START
.word CFG_SAVE_DONE-CORE_START
.word CFG_AUTO_REQUEST-CORE_START
.word CFG_AUTO_FINISH-CORE_START
.word CFG_BOOT_DONE-CORE_START
.word CFG_WRITE_TRACE-CORE_START
.word CFG_SEEK_TRACE-CORE_START
.word CFG_OPEN_TRACE-CORE_START
.word UI_REQUEST-CORE_START
.word BOOTSTRAP-CORE_START
.word AUTO_CALLBACK-CORE_START
.word INIT-CORE_START
.word PRODUCER-CORE_START
.word TASK_INIT-CORE_START
.word RELOAD_REQUEST-CORE_START
.word CARD_LOADER-CORE_START
.word CONTEXT-CORE_START
.word DECODER-CORE_START
.word EXPAND-CORE_START
.word RESOLVER-CORE_START
.word START-CORE_START
.word FINISH-CORE_START
.word SHUTTER-CORE_START
.word COMPLETION-CORE_START
.word PREEMPT-CORE_START
.word SELECT-CORE_START
.word ACTION-CORE_START
.word ON-CORE_START
.word OFF-CORE_START
.word CLEANUP-CORE_START
.word PLAY_ALLOWED-CORE_START
.word MENU_WRAPPER-CORE_START
.word MENU_HELPER-CORE_START
.word CONTROL_PRODUCER-CORE_START
.word LOAD_KICK-CORE_START
.word DISPATCH_GATE-CORE_START
.word BUSY_GATE-CORE_START
.word AUDIO_RETURN-CORE_START
.word AUTO_ARM-CORE_START
.word AUTO_CREATE-CORE_START
.word AUTO_CHECK-CORE_START
.word STORAGE_RETURN-CORE_START
.word RELOAD_ACTION-CORE_START

PATH_PROVIDER:

ldr r0,[r0,#192]
cmp r0,#15
bhi.w PATH_PROVIDER_root
cbnz r0,PATH_PROVIDER_CB_2
b.w PATH_PROVIDER_root
PATH_PROVIDER_CB_2:
subs r0,#1
.balign 4
ldr.w r1,REL_PATH_PROVIDER_0
PC_PATH_PROVIDER_0:
add r1,pc
b.w END_PATH_PROVIDER_0
.balign 4
REL_PATH_PROVIDER_0:
.word PATH_TABLE-(PC_PATH_PROVIDER_0+4)
END_PATH_PROVIDER_0:
ldr r0,[r1,r0,lsl #2]
add r0,r1
bx lr
PATH_PROVIDER_root:
.balign 4
ldr.w r0,REL_PATH_PROVIDER_1
PC_PATH_PROVIDER_1:
add r0,pc
b.w END_PATH_PROVIDER_1
.balign 4
REL_PATH_PROVIDER_1:
.word WAV_1-(PC_PATH_PROVIDER_1+4)
END_PATH_PROVIDER_1:
bx lr
.balign 4

CAN_SELECT:
push {r4,lr}
bl CONTEXT
cbnz r0,CAN_SELECT_CB_0
b.w CAN_SELECT_done
CAN_SELECT_CB_0:
ldr r1,[r0,#220]
cmp r1,#1
bne.w CAN_SELECT_unavailable
ldr r1,[r0,#180]
ldr r2,[r0,#168]
orrs r1,r2
beq.w CAN_SELECT_done
CAN_SELECT_unavailable:
movs r0,#0
CAN_SELECT_done:
pop {r4,pc}
.balign 4

CHOOSE:
    push {r4-r6,lr}
    movw r12,#0x8e7d
    movt r12,#0x1040
    blx r12
    movs r5,r0
    beq CHOOSE_done
    ldrh r1,[r5,#2]
    movw r2,#0x3b1
    cmp r1,r2
    beq CHOOSE_open
    adds r2,#1
    cmp r1,r2
    bne CHOOSE_done
    bl CAN_SELECT
    movs r4,r0
    beq CHOOSE_done
    bl OWNER
    cbz r0,CHOOSE_done
    ldrh r6,[r5,#22]
    ldrh r1,[r5,#24]
    add r6,r1
    addw r1,r0,#0xa00
    cmp r5,r1
    bne CHOOSE_volume
    cmp r6,#15
    bhs CHOOSE_done
    adds r6,#1
    strb r6,[r4,#219]
    dmb sy
    bl UI_REQUEST
    cmp r0,#1
    beq CHOOSE_done
    movs r0,#0
    strb r0,[r4,#219]
    b CHOOSE_done

CHOOSE_volume:
    addw r1,r1,#0x900
    cmp r5,r1
    bne CHOOSE_done
    cmp r6,#7
    bhs CHOOSE_done
    adr.w r0,GAIN_BY_ROW
    ldrb r0,[r0,r6]
    bl RELOAD_GAIN_REQUEST
    b CHOOSE_done

CHOOSE_open:
    bl OWNER
    cbz r0,CHOOSE_done
    addw r1,r0,#0x560
    cmp r5,r1
    bne CHOOSE_done
    ldrh r1,[r5,#22]
    ldrh r2,[r5,#24]
    add r1,r2
    subs r1,#2
    cmp r1,#1
    bhi CHOOSE_done
    addw r0,r0,#0xf00
    str r1,[r0,#0x4e0]
CHOOSE_done:
    movs r0,#0
    pop {r4-r6,pc}
.balign 4

// The registered initial-selection callback shares the stock radio-row logic.
VOLUME_SELECT:
    ldr r0,[r4,#36]
    cmp r0,#0
    beq.w SOUND_SELECT_done
    ldrb r0,[r6,#217]
    cmp r0,#7
    it hi
    movhi r0,#0
    adr.w r1,ROW_BY_GAIN
    ldrb r0,[r1,r0]
    movw r6,#0xf118
    add r5,r6,r0
VOLUME_SELECT_clear:
    mov r0,r4
    mov r1,r6
    movs r2,#0
    movw r12,#31077
    movt r12,#4160
    blx r12
    adds r6,#1
    movw r0,#0xf11f
    cmp r6,r0
    bne VOLUME_SELECT_clear
    b.w SELECT_TAIL
.balign 4
GAIN_BY_ROW:
    .byte 5,6,0,1,2,3,7
ROW_BY_GAIN:
    .byte 2,3,4,5,0,0,1,6
.balign 4

PREVIEW:
movs r0,#0
bx lr
.balign 4

AUDITION:

push {r4-r6,lr}
bl CAN_SELECT
mov r4,r0
cbnz r4,AUDITION_CB_0
b.w AUDITION_done
AUDITION_CB_0:
ldr r5,[r4,#200]
movs r0,#1
str r0,[r4,#200]
dmb sy
bl PRODUCER
cmp r0,#1
beq.w AUDITION_done
str r5,[r4,#200]
AUDITION_done:
movs r0,#0
pop {r4-r6,pc}
.balign 4

SOUND_SELECT:

push {r4-r6,lr}
mov r4,r0
bl CONTEXT
cbnz r0,SOUND_SELECT_CB_0
b.w SOUND_SELECT_done
SOUND_SELECT_CB_0:
mov r6,r0
bl OWNER
cmp r0,#0
beq.w SOUND_SELECT_done
add.w r0,r0,#0x1000
addw r0,r0,#0x300
cmp r0,r4
beq.w VOLUME_SELECT
ldr r0,[r6,#196]
cmp r0,#15
bhi.w SOUND_SELECT_done
cmp r0,#0
it eq
moveq r0,#1
subs r0,#1
movw r5,#0xf109
add r5,r0
ldr r0,[r4,#36]
cbnz r0,SOUND_SELECT_CB_1
b.w SOUND_SELECT_done
SOUND_SELECT_CB_1:
movw r6,#0xf109
SOUND_SELECT_clear:
mov r0,r4
mov r1,r6
movs r2,#0
movw r12,#31077
movt r12,#4160
blx r12
adds r6,#1
movw r0,#0xf118
cmp r6,r0
bne.w SOUND_SELECT_clear
b.w SELECT_TAIL
SOUND_SELECT_done:
movs r0,#0
pop {r4-r6,pc}
.balign 4

LOAD_COMMIT:

cmp r1,#1
bne.w LOAD_COMMIT_failed
ldr r1,[r0,#192]
str r1,[r0,#196]
b.w CFG_SAVE
LOAD_COMMIT_failed:
ldr r1,[r0,#196]
str r1,[r0,#192]
ldr r1,[r0,#204]
cmp r1,#1
beq.w LOAD_COMMIT_save_flag
bx lr
LOAD_COMMIT_save_flag:
b.w CFG_SAVE
.balign 4

PREVIEW_DONE:

ldr r1,[r6,#152]
cmp r1,#1
beq.w PREVIEW_DONE_done
movs r1,#0
str r1,[r6,#200]
PREVIEW_DONE_done:
bx lr
.balign 4

PREVIEW_CLEANUP:

ldr r1,[r0,#144]
cmp r1,#2
beq.w PREVIEW_CLEANUP_done
movs r1,#0
str r1,[r0,#200]
PREVIEW_CLEANUP_done:
bx lr
.balign 4

NODE_HELPER:

push {r4,lr}
bl OWNER
cbnz r0,NODE_HELPER_CB_0
b.w NODE_HELPER_done
NODE_HELPER_CB_0:
cmp r5,#0
bne NODE_HELPER_choice
addw r0,r0,#0x560
b NODE_HELPER_done
NODE_HELPER_choice:
addw r0,r0,#0xf00
ldr r1,[r0,#0x4e0]
cmp r1,#1
ite eq
addeq.w r0,r0,#0x400
subne.w r0,r0,#0x500
NODE_HELPER_done:
pop {r4,pc}
.balign 4

LZ:

push {r4-r8,lr}
mov r4,r0
mov r5,r1
add r6,r0,r2
LZ_loop:
cmp r4,r6
bhs.w LZ_done
ldrb r0,[r5],#1
cbnz r0,LZ_CB_0
b.w LZ_long_match
LZ_CB_0:
cmp r0,#128
bhs.w LZ_match
LZ_literal:
ldrb r1,[r5],#1
strb r1,[r4],#1
subs r0,#1
bne.w LZ_literal
b LZ_loop
LZ_long_match:
ldrh r0,[r5],#2
ldrh r1,[r5],#2
b LZ_copy
LZ_match:
cmp r0,#192
bhs.w LZ_wide
and r0,r0,#63
adds r0,#3
ldrb r1,[r5],#1
adds r1,#1
b LZ_copy
LZ_wide:
and r0,r0,#63
adds r0,#3
ldrh r1,[r5],#2
LZ_copy:
sub r7,r4,r1
LZ_copy_loop:
ldrb r1,[r7],#1
strb r1,[r4],#1
subs r0,#1
bne.w LZ_copy_loop
b LZ_loop
LZ_done:
mov r0,r5
pop {r4-r8,pc}
.balign 4

UNPACK:
push {r4-r8,lr}
mov r4,r0
mov r6,r1
ldr r0,[r6]
movw r1,#0x554d
movt r1,#0x534c
cmp r0,r1
bne.w UNPACK_refused
ldr r2,[r6,#4]
cmp r2,#6528
bne.w UNPACK_refused
ldrh r8,[r6,#10]
add r1,r6,#16
mov r0,r4
bl LZ
mov r6,r0
add r0,r4,#0x20
movw r1,#0x620c
movt r1,#0x113a
movw r2,#1008
movw r3,#0x0f80
movt r3,#0x1017
blx r3
add r0,r4,#0x430
movw r1,#0x24dc
movt r1,#0x113e
movs r2,#144
movw r3,#0x0f80
movt r3,#0x1017
blx r3
movs r7,#0
UNPACK_reloc:
cmp r8,#0
beq.w UNPACK_ready
ldrb r1,[r6],#1
cmp r1,#255
bne.w UNPACK_small
ldrh r1,[r6],#2
UNPACK_small:
add r7,r7,r1,lsl #2
ldr r0,[r4,r7]
add r0,r0,r4
str r0,[r4,r7]
subs r8,#1
b UNPACK_reloc
UNPACK_ready:
dmb sy
movs r0,#1
pop {r4-r8,pc}
UNPACK_refused:
movs r0,#0
pop {r4-r8,pc}
.balign 4

SUCCESS_CLEAR:

movs r0,#0
str r0,[r5,#152]
str r0,[r5,#200]
movs r0,#1
bx lr
.balign 4

UI_INIT:
push {r4-r6,lr}
bl CONTEXT
cmp r0,#0
beq.w UI_INIT_done
movw r0,#36428
movt r0,#49818
movw r12,#3569
movt r12,#4119
blx r12
cmp r0,#1
bne.w UI_INIT_done
bl OWNER
cmp r0,#0
bne.w UI_INIT_unlock
movw r12,#2113
movt r12,#4307
blx r12
cmp r0,#0
beq.w UI_INIT_unlock
movw r0,#6528
movs r1,#0
movw r12,#19013
movt r12,#4118
blx r12
mov r5,r0
cmp r5,#0
beq.w UI_INIT_unlock
.balign 4
ldr.w r1,REL_UI_INIT_0
PC_UI_INIT_0:
add r1,pc
b.w END_UI_INIT_0
.balign 4
REL_UI_INIT_0:
.word BLOB-(PC_UI_INIT_0+4)
END_UI_INIT_0:
bl UNPACK
cmp r0,#1
bne.w UI_INIT_discard
mov r0,r5
movw r12,#2177
movt r12,#4307
blx r12
cmp r0,#1
beq.w UI_INIT_unlock
UI_INIT_discard:
mov r0,r5
movw r12,#19031
movt r12,#4118
blx r12
UI_INIT_unlock:
movw r0,#36428
movt r0,#49818
movw r12,#3563
movt r12,#4119
blx r12
UI_INIT_done:
movw r0,#0x8e4c
movt r0,#0xc29a
movw r12,#3569
movt r12,#4119
blx r12
cmp r0,#1
bne.w UI_INIT_restore_no_lock
bl OWNER
mov r5,r0
cmp r5,#0
beq.w UI_INIT_restore_return
bl CONTEXT
cmp r0,#0
beq.w UI_INIT_restore_return
ldr r0,[r0,#252]
cmp r0,#1
blo.w UI_INIT_restore_return
cmp r0,#2
bhi.w UI_INIT_restore_return
rsb r0,r0,#2
str r0,[r5,#2016]
UI_INIT_restore_return:
movw r0,#0x8e4c
movt r0,#0xc29a
movw r12,#3563
movt r12,#4119
blx r12
mov r0,r5
pop {r4-r6,pc}
UI_INIT_restore_no_lock:
bl OWNER
pop {r4-r6,pc}
.balign 4

OWNER:
push {r4,lr}
movw r12,#2145
movt r12,#4307
blx r12
pop {r4,lr}
cmp r0,#0
beq.w OWNER_absent
tst r0,#3
bne.w OWNER_absent
ldr r1,[r0,#24]
movw r2,#18767
movt r2,#19797
cmp r1,r2
bne.w OWNER_absent
ldr r1,[r0,#28]
cmp r1,#6528
bne.w OWNER_absent
bx lr
OWNER_absent:
movs r0,#0
bx lr
.balign 4

TEXT:



push {r4-r8,lr}
mov r4,r0
mov r5,r1
ldr r2,[r4,#12]
cmp r2,#1
bne.w TEXT_ordinary
ldr r6,[r4,#8]
movw r2,#0xf100
subs r7,r6,r2
cmp r7,#30
bhi.w TEXT_ordinary
TEXT_private_text:
bl OWNER
cmp r0,#0
beq.w TEXT_ordinary_restore
add r8,r0,#3328
movs r2,#10
str r2,[r4,#8]
mov r0,r4
mov r1,r5
movw r12,#40791
movt r12,#4168
blx r12
str r6,[r4,#8]
add r8,r8,r7,lsl #3
ldrd r2,r3,[r8]
str r2,[r5,#32]
str r3,[r5,#36]
str r3,[r5,#40]
@TEXT_STYLE@
pop {r4-r8,pc}
TEXT_ordinary_restore:
mov r0,r4
mov r1,r5
TEXT_ordinary:
pop {r4-r8,lr}
ldr.w pc,TEXT_TAIL_0
.balign 4
TEXT_TAIL_0:
.word 273194839
.balign 4

.balign 4
GETNODE:
push {r4-r6,lr}
mov r4,r0
mov r5,r1
mrs r6,apsr
cmp r0,#2
bne.w GETNODE_original
movw r2,#0x19b
cmp r1,r2
bne.w GETNODE_private_node
bl UI_INIT
b.w GETNODE_original
GETNODE_private_node:

movw r2,#0x3b1

subs r2,r5,r2

cmp r2,#1

bhi.w GETNODE_original

mov r5,r2

bl NODE_HELPER

pop {r4-r6,pc}

GETNODE_original:
msr apsr_nzcvqg,r6
mov r0,r4
mov r1,r5
pop {r4-r6,lr}
cmp r0,#7
mov r2,r0
ldr.w pc,GETNODE_TAIL_0
.balign 4
GETNODE_TAIL_0:
.word 272628039
.balign 4

NAV:
push {r1,r2}
cmp r5,#0
beq.w NAV_original
ldrh r1,[r5]
cmp r1,#2
bne.w NAV_original
movw r2,#0x3b1
subs r2,r4,r2
cmp r2,#1
bhi.w NAV_original
pop {r1,r2}
cmp r4,r0
ldr.w pc,NAV_TAIL_0
.balign 4
NAV_TAIL_0:
.word 272651017
NAV_original:
pop {r1,r2}
cmp r4,r0
blo.w NAV_continue_original
ldr.w pc,NAV_TAIL_1
.balign 4
NAV_TAIL_1:
.word 272650951
NAV_continue_original:
ldr.w pc,NAV_TAIL_2
.balign 4
NAV_TAIL_2:
.word 272651017
.balign 4

ENABLED:
push {r4,lr}
bl CONTEXT

cbnz r0,ENABLED_CB_0
b.w ENABLED_normal
ENABLED_CB_0:

ldr r0,[r0,#200]

cmp r0,#1

beq.w ENABLED_default_on

ENABLED_normal:

bl OWNER
cmp r0,#0
beq.w ENABLED_default_on
ldr r0,[r0,#2016]
cmp r0,#1
ite eq
moveq r0,#1
movne r0,#0
pop {r4,pc}
ENABLED_default_on:
movs r0,#1
pop {r4,pc}
.balign 4

READY:
push {r4,lr}
mov r4,r0
bl OWNER
cmp r0,#0
beq.w READY_done
add r0,r0,#1376
cmp r0,r4
beq.w READY_yes
addw r0,r0,#1184
cmp r0,r4
beq READY_yes
addw r0,r0,#0x900
cmp r0,r4
READY_yes:
ite eq
moveq r0,#1
movne r0,#0
READY_done:
pop {r4,pc}
.balign 4

DISPATCH:

push {r4-r10, lr}
sub sp, #40
mov r4, r0
bl CONTEXT
mov r5, r0
cmp r5, #0
beq.w DISPATCH_original
ldr r6, [r4, #20]
ldr r7, [r6]
ldr r0, [r5, #8]
cmp r0, r6
bne.w DISPATCH_original
ldr r0, [r5, #4]
cmp r0, r7
bne.w DISPATCH_original
ldrb r0, [r7, #28]
cmp r0, #254
bne.w DISPATCH_original
mov r0,r5
bl DISPATCH_GATE
cmp r0,#1
bne.w DISPATCH_rejected
ldr r0, [r5, #144]
cmp r0, #0
bne.w DISPATCH_rejected
mov r0, sp
movw r12,#64347
movt r12,#4108
blx r12
ldrb r0, [sp]
cmp r0, #1
bne.w DISPATCH_rejected
movw r12,#64477
movt r12,#4108
blx r12
cmp r0, #0
bne.w DISPATCH_rejected
movs r8, #0
movs r9, #0
DISPATCH_validate:
ldr r0, [r7, r8]
cmp r0, #1
bhi.w DISPATCH_rejected
orr r9, r9, r0
add r1, r7, r8
ldrb r1, [r1, #4]
cmp r1, #37
bhs.w DISPATCH_rejected
adds r8, #8
cmp r8, #24
bne.w DISPATCH_validate
cmp r9, #0
beq.w DISPATCH_rejected
ldr r2, [r7, #24]
cmp r2, #0
bmi.w DISPATCH_rejected
movs r0, #18
add r1, r5, #16
add r3, sp, #4
bl RESOLVER
cmp r0, #1
bne.w DISPATCH_rejected
add r10, r5, #64
ldr r0, [sp, #4]
ldr r1, [sp, #8]
str r0, [r10]
str r1, [r10, #4]
movs r0, #0
str r0, [r10, #8]
movs r8, #0
DISPATCH_copy_descriptor:
add r0, sp, #12
ldr r1, [r0, r8]
add r0, r10, #12
str r1, [r0, r8]
adds r8, #4
cmp r8, #24
bne.w DISPATCH_copy_descriptor
movs r0, #2
str r0, [r10, #36]
movs r8, #0
DISPATCH_copy_routes:
ldr r0, [r7, r8]
add r1, r10, #40
str r0, [r1, r8]
add r0, r7, r8
ldrb r0, [r0, #4]
add r1, r10, #44
str r0, [r1, r8]
adds r8, #8
cmp r8, #24
bne.w DISPATCH_copy_routes
movs r0, #0
str r0, [r10, #64]
str r0, [r10, #76]
movw r0,#0xba89
movt r0,#0x1006
str r0,[r10,#68]
movw r0,#0xba4b
movt r0,#0x1006
str r0,[r10,#72]
movw r0, #0x5014
movt r0, #0xc21a
movs r8, #0
DISPATCH_copy_request:
ldr r1, [r7, r8]
str r1, [r0, r8]
adds r8, #4
cmp r8, #36
bne.w DISPATCH_copy_request
mov r0, r10
mov r1, r4
bl START
cmp r0, #1
beq.w DISPATCH_successful
cmp r0, #0
bne.w DISPATCH_rejected

mov r0, r4
movw r12,#48311
movt r12,#4102
blx r12
b DISPATCH_rejected
DISPATCH_successful:
bl SUCCESS_CLEAR
b DISPATCH_done
DISPATCH_rejected:
movs r0, #0
DISPATCH_done:
add sp, #40
pop {r4-r10, pc}
DISPATCH_original:
mov r0, r4
add sp, #40
pop {r4-r10, lr}
ldr.w pc,DISPATCH_TAIL_0
.balign 4
DISPATCH_TAIL_0:
.word 268876487
.balign 4

BUSY:



push {r4-r8,lr}
mov r4,r0
bl CONTEXT
mov r5,r0
cmp r5,#0
beq.w BUSY_refused
ldr r6,[r4,#20]
ldr r7,[r6]
ldr r0,[r5,#8]
cmp r0,r6
bne.w BUSY_refused
ldr r0,[r5,#4]
cmp r0,r7
bne.w BUSY_refused
ldrb r0,[r7,#28]
cmp r0,#254
bne.w BUSY_refused
bl BUSY_GATE
cmp r0,#1
bne.w BUSY_refused
ldr r0,[r5,#144]
cmp r0,#2
bne.w BUSY_refused
movw r6,#0x5030
movt r6,#0xc21a
ldrb r0,[r6]
cmp r0,#254
bne.w BUSY_refused
ldr r0,[r6,#4]
.balign 4
ldr.w r1,REL_BUSY_0
PC_BUSY_0:
add r1,pc
b.w END_BUSY_0
.balign 4
REL_BUSY_0:
.word BUSINESS + 1-(PC_BUSY_0+4)
END_BUSY_0:
cmp r0,r1
bne.w BUSY_refused
movw r6,#0xd2f4
movt r6,#0xc188
ldrb r2,[r6]
cmp r2,#2
beq.w BUSY_accepted
ldrb r0,[r6,#1]
ldrb r1,[r6,#2]
cmp r0,#2
beq.w BUSY_accepted
cmp r1,#2
beq.w BUSY_accepted

cmp r0,#1
bne.w BUSY_refused
movs r0,#1
str r0,[r5,#152]
movs r0,#2
strb r0,[r6]
mov r0,r4
movw r12,#48311
movt r12,#4102
blx r12
str r0,[r5,#160]
cmp r0,#1
beq.w BUSY_accepted

movs r0,#3
str r0,[r5,#144]
BUSY_refused:
movs r0,#0
pop {r4-r8,pc}
BUSY_accepted:
movs r0,#1
str r0,[r5,#152]
pop {r4-r8,pc}
.balign 4

WORKER_CONTROL:

push {r4-r6,lr}
mov r4,r0
mov r5,r1
movs r0,#0
str r0,[r5,#152]
ldr r0,[r5,#144]
cmp r0,#0
beq.w WORKER_CONTROL_idle
cmp r0,#2
bne.w WORKER_CONTROL_failed
movw r6,#0x5030
movt r6,#0xc21a
ldrb r0,[r6]
cmp r0,#254
bne.w WORKER_CONTROL_failed
ldr r0,[r6,#4]
.balign 4
ldr.w r1,REL_WORKER_CONTROL_0
PC_WORKER_CONTROL_0:
add r1,pc
b.w END_WORKER_CONTROL_0
.balign 4
REL_WORKER_CONTROL_0:
.word BUSINESS + 1-(PC_WORKER_CONTROL_0+4)
END_WORKER_CONTROL_0:
cmp r0,r1
bne.w WORKER_CONTROL_failed
movw r6,#0xd2f4
movt r6,#0xc188
ldrb r2,[r6]
cmp r2,#2
beq.w WORKER_CONTROL_waiting
ldrb r0,[r6,#1]
ldrb r1,[r6,#2]
cmp r0,#2
beq.w WORKER_CONTROL_waiting
cmp r1,#2
beq.w WORKER_CONTROL_waiting
cmp r0,#1
bne.w WORKER_CONTROL_failed
movs r0,#2
str r0,[r5,#180]
strb r0,[r6]
mov r0,r4
movw r12,#48311
movt r12,#4102
blx r12
str r0,[r5,#160]
cmp r0,#1
beq.w WORKER_CONTROL_done
movs r0,#3
str r0,[r5,#144]
b WORKER_CONTROL_failed
WORKER_CONTROL_waiting:
movs r0,#2
str r0,[r5,#180]
b WORKER_CONTROL_done
WORKER_CONTROL_idle:
movw r6,#0xd2f4
movt r6,#0xc188
ldrb r0,[r6]
ldrb r1,[r6,#1]
orrs r0,r1
ldrb r1,[r6,#2]
orrs r0,r1
bne.w WORKER_CONTROL_failed
movs r0,#3
str r0,[r5,#180]

b WORKER_CONTROL_done
WORKER_CONTROL_failed:
movs r0,#0
strb r0,[r5,#219]
mov.w r0,#-1
str r0,[r5,#172]
movs r0,#0
str r0,[r5,#180]
WORKER_CONTROL_done:
pop {r4-r6,pc}
.balign 4

BUSINESS:

push {r4-r6, lr}
mov r4, r0
mov r5, r1
movw r0, #0x0023
movt r0, #0x0418
cmp r4, r0
bne.w BUSINESS_ignored
ldrb r0, [r5]
cmp r0, #254
bne.w BUSINESS_ignored
bl CONTEXT
cmp r0, #0
beq.w BUSINESS_ignored
mov r6, r0
movw r1, #0x5030
movt r1, #0xc21a
ldrb r2, [r1]
cmp r2, #254
bne.w BUSINESS_ignored
ldr r1, [r1, #4]
.balign 4
ldr.w r2,REL_BUSINESS_0
PC_BUSINESS_0:
add r2,pc
b.w END_BUSINESS_0
.balign 4
REL_BUSINESS_0:
.word BUSINESS + 1-(PC_BUSINESS_0+4)
END_BUSINESS_0:
cmp r1, r2
bne.w BUSINESS_ignored
add r0, r6, #64
ldr r1, [r5, #4]
bl FINISH
bl PREVIEW_DONE
cmp r0,#1
bne.w BUSINESS_returned
ldr r1,[r6,#180]
cmp r1,#2
bne.w BUSINESS_normal_restart
movs r1,#3
str r1,[r6,#180]
bl LOAD_KICK
b BUSINESS_returned
BUSINESS_normal_restart:
ldr r1,[r6,#152]
cmp r1,#1
bne.w BUSINESS_returned
bl PRODUCER
str r0,[r6,#156]
b BUSINESS_returned
BUSINESS_ignored:
movs r0, #2
BUSINESS_returned:
pop {r4-r6, pc}
.balign 4

CLEANUP_KICK:
push {r4,lr}
movw r12,#5337
movt r12,#4124
blx r12
mov r4,r0
bl CONTEXT
cmp r0,#0
beq.w CLEANUP_KICK_maybe_original
ldrb r1,[r0,#219]
cbnz r1,CLEANUP_KICK_maybe_original
ldr r1,[r0,#204]
cmp r1,#1
bne.w CLEANUP_KICK_maybe_original
bl RELOAD_REQUEST
CLEANUP_KICK_maybe_original:
bl CONTEXT
cmp r0,#0
beq.w CLEANUP_KICK_done
bl PREVIEW_CLEANUP
ldr r0,[r0,#180]
cmp r0,#1
bne.w CLEANUP_KICK_maybe_load
bl CONTROL_PRODUCER
b CLEANUP_KICK_done
CLEANUP_KICK_maybe_load:
cmp r0,#3
bne.w CLEANUP_KICK_done
bl LOAD_KICK
CLEANUP_KICK_done:
mov r0,r4
pop {r4,pc}
.balign 4

LOADER_CALLBACK:


push {r4-r8,lr}
mov r8,r4
tst r0,#1
beq.w LOADER_CALLBACK_done
bl CONTEXT
mov r4,r0
cmp r4,#0
beq.w LOADER_CALLBACK_done
ldr r0,[r4,#164]
cmp r0,r8
bne.w LOADER_CALLBACK_done
ldr r0,[r4,#168]
cmp r0,#1
bne.w LOADER_CALLBACK_done
movs r7,#0
ldrb r0,[r4,#218]
cbz r0,LOADER_CALLBACK_normal_request
movs r5,#0
movs r0,#0
strb r0,[r4,#218]
// A volume-only operation preserves the current WAV selection and load result.
mov r0,r4
movs r1,#1
bl VOLUME_FINISH
b LOADER_CALLBACK_after_commit
LOADER_CALLBACK_normal_request:
ldrb r0,[r4,#219]
cbz r0,LOADER_CALLBACK_implicit
str r0,[r4,#192]
movs r0,#0
strb r0,[r4,#219]
movs r7,#3
b LOADER_CALLBACK_wav_load
LOADER_CALLBACK_implicit:
ldr r0,[r4,#204]
cmp r0,#1
bne.w LOADER_CALLBACK_wav_load
ldr r0,[r4,#192]
ldr r1,[r4,#196]
cmp r0,r1
bne.w LOADER_CALLBACK_wav_load
movs r5,#1
b LOADER_CALLBACK_config_complete
LOADER_CALLBACK_wav_load:
mov r0,r4
bl PATH_PROVIDER
mov r1,r0
mov r0,r4
add r2,r8,#256
bl CARD_LOADER
mov r5,r0
bl CONTEXT
mov r4,r0
cmp r4,#0
beq.w LOADER_CALLBACK_done
ldr r0,[r4,#164]
cmp r0,r8
bne.w LOADER_CALLBACK_done
LOADER_CALLBACK_config_complete:
mov r0,r4
movs r1,#0
bl VOLUME_FINISH
cmp r0,#1
bne.w LOADER_CALLBACK_done
str r5,[r4,#172]
mov r0,r4
mov r1,r5
bl LOAD_COMMIT
cmp r7,#3
bne LOADER_CALLBACK_clear
cmp r5,#1
it eq
moveq r7,#2
b LOADER_CALLBACK_clear
LOADER_CALLBACK_after_commit:
cbnz r0,LOADER_CALLBACK_volume_current
b.w LOADER_CALLBACK_done
LOADER_CALLBACK_volume_current:
mov r7,r0
LOADER_CALLBACK_clear:
movs r0,#0
dmb sy
str r0,[r4,#168]
str r0,[r4,#180]
ldr r0,[r4,#224]
cmp r0,#1
bne.w LOADER_CALLBACK_maybe_preview
ldr r0,[r4,#204]
cmp r0,#1
bne.w LOADER_CALLBACK_maybe_preview
bl RELOAD_REQUEST
LOADER_CALLBACK_maybe_preview:
dmb sy
cmp r7,#2
bne LOADER_CALLBACK_done
bl CONTEXT
cmp r0,r4
bne LOADER_CALLBACK_done
bl AUDITION
LOADER_CALLBACK_done:
pop {r4-r8,pc}
.balign 4

CFG_CLEAN:

push {r4,lr}
mov r0,r5
movs r1,#8
movw r12,#48445
movt r12,#4126
blx r12
pop {r4,pc}
.balign 4

CFG_AUTO_LOAD:
bl CFG_LOAD
push {r0,r1}
bl CONTEXT
cmp r0,r4
pop {r0,r1}
beq CFG_AUTO_LOAD_current
pop {r4,pc}
CFG_AUTO_LOAD_current:
cbnz r0,CFG_AUTO_LOAD_CB_0
movs r0,#1
str r0,[r4,#192]
str r0,[r4,#196]
b.w CFG_AUTO_LOAD_default
CFG_AUTO_LOAD_CB_0:
subs r0,#1
str r0,[r4,#192]
lsrs r2,r1,#1
cmp r2,#4
it eq
moveq r2,#5
strb r2,[r4,#216]
and r1,r1,#1
adds r1,#1
str r1,[r4,#252]
subs r1,#1
bl UI_INIT
CFG_AUTO_LOAD_default:
b.w CFG_AUTO_FINISH
.balign 4

CFG_CRC:

push {r4,lr}
movs r2,#0
movw r4,#0x1021
CFG_CRC_next_byte:
cmp r1,#0
beq.w CFG_CRC_done
ldrb r3,[r0],#1
eor r2,r2,r3,lsl #8
movs r3,#8
CFG_CRC_next_bit:
tst r2,#0x8000
lsl.w r2,r2,#1
it ne
eorne r2,r2,r4
uxth r2,r2
subs r3,#1
bne.w CFG_CRC_next_bit
subs r1,#1
b CFG_CRC_next_byte
CFG_CRC_done:
mov r0,r2
pop {r4,pc}
.balign 4

CFG_LOAD:
push {r4-r6,lr}
sub sp,#16
mov r5,sp
bl CFG_PATH
movs r1,#0
movs r2,#32
movw r12,#56115
movt r12,#4135
blx r12
movs r4,r0
bmi.w CFG_LOAD_bad
bl CFG_SEEK
cmp r0,#1
bne.w CFG_LOAD_close_bad
mov r0,r4
mov r1,r5
movs r2,#8
add r3,sp,#12
mov.w r6,#-1
str r6,[r3]
movw r12,#56233
movt r12,#4135
blx r12
cmp r0,#0
bmi.w CFG_LOAD_close_bad
ldr r6,[sp,#12]
mov r0,r4
movw r12,#56157
movt r12,#4135
blx r12
cmp r0,#0
bmi.w CFG_LOAD_bad
cmp r6,#8
bne.w CFG_LOAD_bad
mov r0,r5
bl CFG_VALID
b CFG_LOAD_done
CFG_LOAD_close_bad:
mov r0,r4
movw r12,#56157
movt r12,#4135
blx r12
CFG_LOAD_bad:
movs r0,#0
CFG_LOAD_done:
add sp,#16
pop {r4-r6,pc}
.balign 4

CFG_VALID:
push {r4,lr}
mov r4,r0
ldr r1,[r0]
movw r2,#0x5353
movt r2,#0x314d
cmp r1,r2
beq CFG_VALID_legacy
add.w r2,r2,#0x01000000
cmp r1,r2
bne.w CFG_VALID_bad
movs r3,#15
b CFG_VALID_fields
CFG_VALID_legacy:
movs r3,#1
CFG_VALID_fields:
ldrb r1,[r0,#4]
cmp r1,#15
bhi.w CFG_VALID_bad
ldrb r2,[r0,#5]
cmp r2,r3
bhi.w CFG_VALID_bad
movs r1,#8
bl CFG_CRC
cmp r0,#0
bne.w CFG_VALID_bad
ldrb r0,[r4,#4]
cmp r0,#0
it eq
moveq r0,#1
adds r0,#1
ldrb r1,[r4,#5]
pop {r4,pc}
CFG_VALID_bad:
movs r0,#0
pop {r4,pc}
.balign 4

CFG_SEEK:
push {r4,lr}
sub sp,#8
movs r1,#0
movs r2,#0
mov r3,sp
mov.w r4,#-1
str r4,[sp]
movw r12,#56327
movt r12,#4135
blx r12
b.w CFG_SEEK_FINISH
.balign 4

CFG_SEEK_FINISH:
cmp r0,#1
bne.w CFG_SEEK_FINISH_bad
ldr r0,[sp]
rsbs r0,r0,#0
adcs r0,r0
b CFG_SEEK_FINISH_done
CFG_SEEK_FINISH_bad:
movs r0,#0
CFG_SEEK_FINISH_done:
add sp,#8
pop {r4,pc}
.balign 4

CFG_PACK:
movw r0,#0x5353
movt r0,#0x314d
str r0,[r5]
ldr r0,[r4,#196]
cmp r0,#0
it eq
moveq r0,#1
str r0,[r5,#4]
bl OWNER
cmp r0,#0
beq.w CFG_PACK_pack_pending
ldr r0,[r0,#2016]
cmp r0,#1
beq.w CFG_PACK_pack_on
movs r0,#1
b CFG_PACK_pack_flag
CFG_PACK_pack_pending:
ldr r0,[r4,#252]
cmp r0,#2
beq.w CFG_PACK_pack_off
b CFG_PACK_pack_on
CFG_PACK_pack_off:
movs r0,#1
b CFG_PACK_pack_flag
CFG_PACK_pack_on:
movs r0,#0
CFG_PACK_pack_flag:
ldrb r1,[r4,#217]
cbz r1,CFG_PACK_unity
movs r2,#50
strb r2,[r5,#3]
orr.w r0,r0,r1,lsl #1
CFG_PACK_unity:
strb r0,[r5,#5]
mov r0,r5
movs r1,#6
bl CFG_CRC
rev16 r0,r0
strh r0,[r5,#6]
b.w CFG_SAVE_OPEN
.balign 4

CFG_PATH:
.balign 4
ldr.w r0,REL_CFG_PATH_0
PC_CFG_PATH_0:
add r0,pc
b.w END_CFG_PATH_0
.balign 4
REL_CFG_PATH_0:
.word CFG_FILENAME-(PC_CFG_PATH_0+4)
END_CFG_PATH_0:
bx lr
.balign 4

CFG_SAVE:
push {r4-r6,lr}
sub sp,#16
mov r4,r0
mov r5,sp
ldr r0,[r4,#208]
adds r0,#1
str r0,[r4,#208]
ldr r0,[r4,#196]
str r0,[r4,#212]
mov.w r0,#-1
str r0,[r4,#228]
str r0,[r4,#232]
ldr r0,[r4,#220]
cmp r0,#1
beq.w CFG_SAVE_ready
b.w CFG_SAVE_DONE
CFG_SAVE_ready:
b.w CFG_PACK
.balign 4

CFG_SAVE_OPEN:
movs r0,#0
str r0,[r4,#224]
bl CFG_PATH
movw r1,#0x302
movs r2,#32
bl CFG_OPEN_TRACE
movs r6,r0
bpl.w CFG_SAVE_OPEN_opened
b.w CFG_SAVE_DONE
CFG_SAVE_OPEN_opened:
bl CFG_SEEK_TRACE
cmp r0,#1
beq.w CFG_SAVE_OPEN_seeked
b.w CFG_SAVE_CLOSE
CFG_SAVE_OPEN_seeked:
b.w CFG_SAVE_WRITE
.balign 4

CFG_SAVE_WRITE:
bl CFG_CLEAN
mov r0,r6
mov r1,r5
movs r2,#8
add r3,sp,#12
mov.w r0,#-1
str r0,[r3]
mov r0,r6
bl CFG_WRITE_TRACE
cmp r0,#0
bne.w CFG_SAVE_WRITE_bad
ldr r0,[sp,#12]
cmp r0,#8
bne.w CFG_SAVE_WRITE_bad
b.w CFG_SAVE_VERIFY
CFG_SAVE_WRITE_bad:
b.w CFG_SAVE_CLOSE
.balign 4

CFG_SAVE_VERIFY:
mov r0,r6
movw r12,#56157
movt r12,#4135
blx r12
cmp r0,#0
bmi.w CFG_SAVE_VERIFY_done
bl CFG_LOAD
mov r2,r1
ldrb r1,[r5,#4]
adds r1,#1
cmp r0,r1
bne.w CFG_SAVE_VERIFY_done
ldrb r3,[r5,#5]
cmp r2,r3
bne.w CFG_SAVE_VERIFY_done
mov r2,r3
movs r0,#1
str r0,[r4,#224]
push {r2,r3}
movw r0,#0x8e4c
movt r0,#0xc29a
movw r12,#3569
movt r12,#4119
blx r12
cmp r0,#1
beq.w CFG_SAVE_VERIFY_verify_locked
pop {r2,r3}
b CFG_SAVE_VERIFY_done
CFG_SAVE_VERIFY_verify_locked:
pop {r2,r3}
push {r2,r3}
bl OWNER
pop {r2,r3}
cmp r0,#0
beq.w CFG_SAVE_VERIFY_verify_unlock
ldr r0,[r0,#2016]
and r2,r2,#1
eor r2,r2,#1
cmp r0,r2
bne.w CFG_SAVE_VERIFY_verify_unlock
movs r0,#0
str r0,[r4,#204]
CFG_SAVE_VERIFY_verify_unlock:
movw r0,#0x8e4c
movt r0,#0xc29a
movw r12,#3563
movt r12,#4119
blx r12
CFG_SAVE_VERIFY_done:
b CFG_SAVE_DONE
.balign 4

CFG_SAVE_CLOSE:
mov r0,r6
movw r12,#56157
movt r12,#4135
blx r12
b.w CFG_SAVE_DONE
.balign 4

CFG_SAVE_DONE:
add sp,#16
pop {r4-r6,pc}
.balign 4

CFG_AUTO_REQUEST:
push {r4,lr}
mov r4,r0
ldr r0,[r4,#220]
cmp r0,#1
bne.w CFG_AUTO_REQUEST_load
b.w CFG_AUTO_FINISH
CFG_AUTO_REQUEST_load:
b.w CFG_AUTO_LOAD
.balign 4

CFG_AUTO_FINISH:
movs r0,#1
dmb sy
str r0,[r4,#220]
bl UI_REQUEST
pop {r4,pc}
.balign 4

CFG_BOOT_DONE:
bl CONTEXT
cbnz r0,CFG_BOOT_DONE_CB_0
b.w CFG_BOOT_DONE_done
CFG_BOOT_DONE_CB_0:
movs r1,#1
str r1,[r0,#220]
dmb sy
CFG_BOOT_DONE_done:
pop {r4-r8,pc}
.balign 4

CFG_WRITE_TRACE:

push {r4,lr}
movw r12,#56281
movt r12,#4135
blx r12
str r0,[r4,#228]
ldr r1,[r5,#12]
str r1,[r4,#232]
pop {r4,pc}
.balign 4

CFG_SEEK_TRACE:
push {r4,lr}
bl CFG_SEEK
str r0,[r4,#240]
pop {r4,pc}
.balign 4

CFG_OPEN_TRACE:
push {r4,lr}
movw r12,#56115
movt r12,#4135
blx r12
str r0,[r4,#236]
mov.w r1,#-1
str r1,[r4,#240]
pop {r4,pc}
.balign 4

UI_REQUEST:
push {r4,lr}
bl CONTEXT
mov r4,r0
cmp r4,#0
beq.w UI_REQUEST_unavailable
ldr r0,[r4,#220]
cmp r0,#1
bne.w UI_REQUEST_unavailable
ldr r0,[r4,#32]
cmp r0,#1
bne.w UI_REQUEST_unavailable
ldr r0,[r4,#168]
cmp r0,#0
bne.w UI_REQUEST_busy
ldr r0,[r4,#144]
cmp r0,#0
beq.w UI_REQUEST_valid_phase
cmp r0,#2
bne.w UI_REQUEST_unavailable
UI_REQUEST_valid_phase:
ldr r0,[r4,#180]
cmp r0,#1
beq.w UI_REQUEST_submit
cmp r0,#0
bne.w UI_REQUEST_accepted
UI_REQUEST_set_intent:
movs r0,#1
str r0,[r4,#180]
dmb sy
UI_REQUEST_submit:
bl CONTROL_PRODUCER
UI_REQUEST_accepted:
movs r0,#1
pop {r4,pc}
UI_REQUEST_busy:
movs r0,#2
pop {r4,pc}
UI_REQUEST_unavailable:
movs r0,#0
pop {r4,pc}
.balign 4

BOOTSTRAP:



push {r4-r8,lr}
.balign 4
ldr.w r0,REL_BOOTSTRAP_0
PC_BOOTSTRAP_0:
add r0,pc
b.w END_BOOTSTRAP_0
.balign 4
REL_BOOTSTRAP_0:
.word PREFIX-(PC_BOOTSTRAP_0+4)
END_BOOTSTRAP_0:
movw r12,#26495
movt r12,#4134
blx r12
cmp r0,#1
bhi.w BOOTSTRAP_done
movw r12,#26449
movt r12,#4134
blx r12
cmp r0,#0
bne.w BOOTSTRAP_done
bl CONTEXT
mov r4,r0
cmp r4,#0
beq.w BOOTSTRAP_done
ldr r0,[r4,#220]
cmp r0,#1
bne.w BOOTSTRAP_done
ldr r0,[r4,#32]
cmp r0,#1
bne.w BOOTSTRAP_done
ldr r0,[r4,#164]
cmp r0,#0
bne.w BOOTSTRAP_done
add r0,r4,#148
movw r12,#48813
movt r12,#4126
blx r12
cmp r0,#1
bne.w BOOTSTRAP_done
ldr r0,[r4,#164]
cmp r0,#0
bne.w BOOTSTRAP_release
ldr r0,[r4,#144]
cmp r0,#0
bne.w BOOTSTRAP_release
movs r0,#1
str r0,[r4,#164]
str r0,[r4,#168]
dmb sy
add r0,r4,#148
movw r12,#48753
movt r12,#4126
blx r12
movw r0,#17536
movs r1,#0
movw r12,#19013
movt r12,#4118
blx r12
mov r5,r0
cmp r5,#0
beq.w BOOTSTRAP_allocation_failed
movw r1,#17536
movw r12,#3885
movt r12,#4119
blx r12
add r0,r5,#64
movw r1,#0xe314
movt r1,#0xc18f
movs r2,#28
movw r3,#0x0f80
movt r3,#0x1017
blx r3
add r0,r5,#80
.balign 4
ldr.w r1,REL_BOOTSTRAP_1
PC_BOOTSTRAP_1:
add r1,pc
b.w END_BOOTSTRAP_1
.balign 4
REL_BOOTSTRAP_1:
.word NAME-(PC_BOOTSTRAP_1+4)
END_BOOTSTRAP_1:
movs r2,#8
movw r3,#0x0f80
movt r3,#0x1017
blx r3
movs r0,#0
strh r0,[r5,#90]
str r5,[r4,#164]
dmb sy
mov r0,r5
add r1,r5,#64
.balign 4
ldr.w r2,REL_BOOTSTRAP_2
PC_BOOTSTRAP_2:
add r2,pc
b.w END_BOOTSTRAP_2
.balign 4
REL_BOOTSTRAP_2:
.word LOADER_CALLBACK + 1-(PC_BOOTSTRAP_2+4)
END_BOOTSTRAP_2:
movs r3,#1
bl TASK_INIT
cmp r0,#1
bne.w BOOTSTRAP_failed
mov r0,r5
movs r1,#1
movw r12,#3385
movt r12,#4119
blx r12
str r0,[r4,#176]
cmp r0,#0
beq.w BOOTSTRAP_done
BOOTSTRAP_failed:
movs r0,#0
str r0,[r4,#168]
mov.w r0,#-1
str r0,[r4,#172]
dmb sy
b.w BOOTSTRAP_done
BOOTSTRAP_allocation_failed:
movs r0,#0
str r0,[r4,#164]
b.w BOOTSTRAP_failed
BOOTSTRAP_release:
add r0,r4,#148
movw r12,#48753
movt r12,#4126
blx r12
BOOTSTRAP_done:
pop {r4-r8,pc}
.balign 4

AUTO_CALLBACK:

push {r4-r8,lr}
mov r6,r4
tst r0,#1
beq.w AUTO_CALLBACK_done
ldr r0,[r6,#56]
cbz r0,AUTO_CALLBACK_CB_0
b.w AUTO_CALLBACK_done
AUTO_CALLBACK_CB_0:
movs r0,#1
str r0,[r6,#56]
movw r0,#5000
movw r12,#3275
movt r12,#4119
blx r12
cmp r0,#0
bne.w AUTO_CALLBACK_sleep_failed
movs r5,#32
AUTO_CALLBACK_retry:
bl AUTO_CHECK
cbnz r0,AUTO_CALLBACK_CB_1
b.w AUTO_CALLBACK_wait
AUTO_CALLBACK_CB_1:
mov r7,r0
bl CFG_AUTO_REQUEST
cmp r0,#1
bne.w AUTO_CALLBACK_wait
movs r0,#2
str r0,[r7,#188]
str r0,[r6,#56]
b AUTO_CALLBACK_done
AUTO_CALLBACK_wait:
movs r0,#250
movw r12,#3275
movt r12,#4119
blx r12
cmp r0,#0
bne.w AUTO_CALLBACK_sleep_failed
subs r5,#1
bne.w AUTO_CALLBACK_retry

movs r0,#3
str r0,[r6,#56]
b AUTO_CALLBACK_done
AUTO_CALLBACK_sleep_failed:
movs r0,#4
str r0,[r6,#56]
AUTO_CALLBACK_done:
b.w CFG_BOOT_DONE
.balign 4


INIT:


push {r4-r10, lr}
mov r4, r0
movw r0, #0x8e4c
movt r0, #0xc29a
movw r12,#3569
movt r12,#4119
blx r12
movw r7, #0xd938
movt r7, #0xc18f
ldr r5, [r7]


movw r0, #0x8798
movt r0, #0xc1f8
ldr r10, [r0]
movw r0, #0
movt r0, #0xc970
cmp r10, r0
blo.w INIT_fresh
movw r0, #0x3c80
movt r0, #0xcc35
cmp r10, r0
bhi.w INIT_fresh
tst r10, #63
bne.w INIT_fresh
movw r0, #0xc380
movt r0, #10
add r0, r0, r10
cmp r0, r5
bhi.w INIT_fresh
movw r0, #0x5500
movt r0, #7
add r0, r0, r10
ldr r0, [r0]
movw r1, #0x454f
movt r1, #0x4d53
cmp r0, r1
bne.w INIT_fresh
mov r5, r10
movs r8, #0
b INIT_unlock
INIT_fresh:
adds r6, r4, #63
bic r6, r6, #63
movs r8, #0
movw r0, #0x54e0
movt r0, #7
cmp r4, r0
bne.w INIT_reserve
movw r0, #0
movt r0, #0xc970
cmp r5, r0
blo.w INIT_reserve
movw r0, #0x3c80
movt r0, #0xcc35
cmp r5, r0
bhi.w INIT_reserve
tst r5, #63
bne.w INIT_reserve
movw r6, #0xc380
movt r6, #10
movs r8, #1
INIT_reserve:
add r0, r5, r6
str r0, [r7]
INIT_unlock:
movw r0, #0x8e4c
movt r0, #0xc29a
movw r12,#3563
movt r12,#4119
blx r12
cmp r8, #0
beq.w INIT_returned
movw r9, #0x5500
movt r9, #7
add r9, r9, r5
mov r0, r9
movs r1, #0
movs r2, #64
INIT_clear:
str r1, [r0], #4
subs r2, #1
bne.w INIT_clear
movw r0, #0x454f
movt r0, #0x4d53
str r0, [r9]

add r0, r9, #148
movs r1, #0
movw r12,#48615
movt r12,#4126
blx r12
ldr r0, [r9, #148]
cmp r0, #0
ble INIT_returned
add r10, r9, #256
str r10, [r9, #16]
movw r0, #0x2a00
movt r0, #3
str r0, [r9, #20]
str r10, [r9, #24]
str r0, [r9, #28]

add r10, r10, r0
.balign 4
ldr.w r0,REL_INIT_0
PC_INIT_0:
add r0,pc
b.w END_INIT_0
.balign 4
REL_INIT_0:
.word ASSET-(PC_INIT_0+4)
END_INIT_0:
mov r1, r10
movw r2, #2800
movw r3, #17280
bl DECODER
movw r1, #5600
cmp r0, r1
bne.w INIT_returned
mov r0, r10
ldr r1, [r9, #16]
movw r2, #2800
movw r3,#0x0680
movt r3,#1
str r3,[r9,#20]
str r3,[r9,#28]
bl EXPAND
ldr r1, [r9, #20]
cmp r0, r1
bne.w INIT_returned
ldr r0, [r9, #16]
ldr r1, [r9, #20]
movw r12,#48445
movt r12,#4126
blx r12
dsb sy
movs r0, #1
dmb sy
str r0, [r9, #32]
dmb sy
INIT_returned:
mov r0, r5
pop {r4-r10, pc}
.balign 4

PRODUCER:


push {r4-r8, lr}
bl CONTEXT
mov r4, r0
cmp r4, #0
beq.w PRODUCER_refused
ldr r0, [r4, #32]
cmp r0, #1
bne.w PRODUCER_refused
mov r0,r4
bl PLAY_ALLOWED
cmp r0,#1
bne.w PRODUCER_refused
ldr r0, [r4, #144]
cmp r0, #0
beq.w PRODUCER_phase_allowed
cmp r0, #2
bne.w PRODUCER_refused
PRODUCER_phase_allowed:

add r8, r4, #148
mov r0, r8
movw r12,#48813
movt r12,#4126
blx r12
cmp r0, #1
bne.w PRODUCER_refused
mov r0,r4
bl PLAY_ALLOWED
cmp r0,#1
bne.w PRODUCER_release_claim
movs r0, #1
str r0, [r4, #40]
dmb sy
movs r0, #12
movs r1, #0
movw r12,#19013
movt r12,#4118
blx r12
mov r5, r0
cmp r5, #0
beq.w PRODUCER_release_claim
movs r0, #36
movs r1, #0
movw r12,#19013
movt r12,#4118
blx r12
mov r6, r0
cmp r6, #0
beq.w PRODUCER_free_envelope
mov r0, r6
movs r1, #0
movs r2, #9
PRODUCER_clear_request:
str r1, [r0], #4
subs r2, #1
bne.w PRODUCER_clear_request
movs r0, #1
str r0, [r6]
str r0, [r6, #24]
movs r0, #31
strb r0, [r6, #4]
movs r0, #254
strb r0, [r6, #28]
.balign 4
ldr.w r0,REL_PRODUCER_0
PC_PRODUCER_0:
add r0,pc
b.w END_PRODUCER_0
.balign 4
REL_PRODUCER_0:
.word BUSINESS + 1-(PC_PRODUCER_0+4)
END_PRODUCER_0:
str r0, [r6, #32]
str r6, [r5]
.balign 4
ldr.w r0,REL_PRODUCER_1
PC_PRODUCER_1:
add r0,pc
b.w END_PRODUCER_1
.balign 4
REL_PRODUCER_1:
.word CLEANUP + 1-(PC_PRODUCER_1+4)
END_PRODUCER_1:
str r0, [r5, #4]
movs r0, #0
str r0, [r5, #8]
str r6, [r4, #4]
str r5, [r4, #8]
dmb sy
movw r0, #0x001e
movt r0, #0x0418
mov r1, r5
movw r12,#11265
movt r12,#4106
blx r12
cmp r0, #1
beq.w PRODUCER_queued
movs r0, #0
str r0, [r4, #4]
str r0, [r4, #8]
mov r0, r6
movw r12,#19031
movt r12,#4118
blx r12
PRODUCER_free_envelope:
mov r0, r5
movw r12,#19031
movt r12,#4118
blx r12
PRODUCER_release_claim:
dmb sy
movs r0, #0
str r0, [r4, #40]
mov r0, r8
dmb sy
movw r12,#48753
movt r12,#4126
blx r12
b PRODUCER_refused
PRODUCER_queued:
movs r0, #1
b PRODUCER_done
PRODUCER_refused:
movs r0, #0
PRODUCER_done:
pop {r4-r8, pc}
.balign 4

TASK_INIT:





push {r4-r8,lr}
mov r4,r0
mov r5,r1
mov r6,r2
mov r8,r3
ldr r0,[r4,#52]
cmp r0,#2
beq.w TASK_INIT_ready
cmp r0,#0
bne.w TASK_INIT_failure_return
cmp r8,#0
beq.w TASK_INIT_mark_failed
movs r0,#1
str r0,[r4,#52]
add r0,r4,#32
add r1,r5,#16
movw r12,#4105
movt r12,#4119
blx r12
ldr r0,[r4,#32]
cmp r0,#0
ble.w TASK_INIT_mark_failed
str r6,[r4,#44]
str r8,[r4,#48]
mov r0,r4
movw r1,#0x0ced
movt r1,#0x1017
mov r2,r5
movw r12,#3063
movt r12,#4119
blx r12
mov r7,r0
ldr r0,[r4]
cmp r0,#0
ble.w TASK_INIT_delete_event
cmp r7,#0
bne.w TASK_INIT_delete_task
mov r0,r4
movw r12,#3379
movt r12,#4119
blx r12
cmp r0,#0
bne.w TASK_INIT_delete_task
dsb sy
movs r0,#2
str r0,[r4,#52]
dmb sy
TASK_INIT_ready:
movs r0,#1
pop {r4-r8,pc}
TASK_INIT_delete_task:
ldr r0,[r4]
movw r3,#0x6048
movt r3,#0x1003
blx r3
cmp r0,#0
bne.w TASK_INIT_mark_failed
movs r0,#0
str r0,[r4]
TASK_INIT_delete_event:
ldr r0,[r4,#32]
movw r3,#0x2f20
movt r3,#0x1005
blx r3
cmp r0,#0
bne.w TASK_INIT_mark_failed
movs r0,#0
str r0,[r4,#32]
TASK_INIT_mark_failed:
movs r0,#3
str r0,[r4,#52]
dmb sy
TASK_INIT_failure_return:
movs r0,#0
pop {r4-r8,pc}
.balign 4

RELOAD_REQUEST:
movs r0,#8
RELOAD_GAIN_REQUEST:
push {r4-r8,lr}
mov r7,r0
bl CONTEXT
mov r4,r0
cmp r4,#0
beq.w RELOAD_REQUEST_unavailable
ldr r5,[r4,#164]
cmp r5,#1
bls.w RELOAD_REQUEST_unavailable
tst r5,#3
bne.w RELOAD_REQUEST_unavailable
ldr r0,[r5,#52]
cmp r0,#2
bne.w RELOAD_REQUEST_unavailable

add r8,r4,#148
mov r0,r8
movw r12,#48813
movt r12,#4126
blx r12
cmp r0,#1
bne.w RELOAD_REQUEST_busy
bl CONTEXT
cmp r0,r4
bne.w RELOAD_REQUEST_release_unavailable
ldr r0,[r4,#164]
cmp r0,r5
bne.w RELOAD_REQUEST_release_unavailable
ldr r0,[r4,#32]
cmp r0,#1
bne.w RELOAD_REQUEST_release_unavailable
ldr r0,[r5,#52]
cmp r0,#2
bne.w RELOAD_REQUEST_release_unavailable
ldr r0,[r4,#168]
cmp r0,#0
bne.w RELOAD_REQUEST_release_busy
ldr r0,[r4,#144]
cmp r0,#0
bne.w RELOAD_REQUEST_release_busy
cmp r7,#7
bhi RELOAD_REQUEST_normal
strb r7,[r4,#216]
movs r0,#1
strb r0,[r4,#218]
RELOAD_REQUEST_normal:
movs r0,#1
str r0,[r4,#168]
dmb sy
mov r0,r8
movw r12,#48753
movt r12,#4126
blx r12
mov r0,r5
movs r1,#1
movw r12,#3385
movt r12,#4119
blx r12
cmp r0,#0
beq.w RELOAD_REQUEST_queued

bl CONTEXT
cmp r0,#0
beq.w RELOAD_REQUEST_unavailable
ldr r1,[r0,#164]
cmp r1,r5
bne.w RELOAD_REQUEST_unavailable
mov.w r1,#-1
str r1,[r0,#172]
cmp r7,#7
bhi RELOAD_GAIN_NOTIFY_DONE
ldrb r1,[r0,#217]
strb r1,[r0,#216]
movs r1,#0
strb r1,[r0,#218]
RELOAD_GAIN_NOTIFY_DONE:
dmb sy
movs r1,#0
strb r1,[r0,#219]
str r1,[r0,#168]
dmb sy
b RELOAD_REQUEST_unavailable
RELOAD_REQUEST_release_unavailable:
mov r0,r8
movw r12,#48753
movt r12,#4126
blx r12
b RELOAD_REQUEST_unavailable
RELOAD_REQUEST_release_busy:
mov r0,r8
movw r12,#48753
movt r12,#4126
blx r12
RELOAD_REQUEST_busy:
movs r0,#2
pop {r4-r8,pc}
RELOAD_REQUEST_queued:
movs r0,#1
pop {r4-r8,pc}
RELOAD_REQUEST_unavailable:
movs r0,#0
pop {r4-r8,pc}
.balign 4

CARD_LOADER:




push {r4-r11, lr}
sub sp, #60
mov r4, r0
mov r5, r1
mov r8,r2
cmp r8,#0
beq.w CARD_LOADER_failed
tst r8,#3
bne.w CARD_LOADER_failed
cmp r4, #0
beq.w CARD_LOADER_failed
tst r4, #3
bne.w CARD_LOADER_failed
ldr r0, [r4]
movw r1, #0x454f
movt r1, #0x4d53
cmp r0, r1
bne.w CARD_LOADER_failed
ldr r9, [r4, #16]
add r0, r4, #256
cmp r0, r9
bne.w CARD_LOADER_failed
sub r11,r2,#256
ldr r12,[r11,#108]
add r12,r12,#1
str r12,[r11,#108]
mov.w r12,#-1
str r12,[r11,#104]
mov r0, r5
movs r1, #0
movs r2, #32
mov.w r12,#1
str r12,[r11,#96]
movw r12,#56115
movt r12,#4135
blx r12
str r0,[r11,#100]
cmp r0, #0
bmi.w CARD_LOADER_failed
mov r6, r0
movs r1, #0
movs r2, #2
add r3, sp, #48
mov.w r12,#-1
str r12,[r3]
mov.w r12,#2
str r12,[r11,#96]
movw r12,#56327
movt r12,#4135
blx r12
str r0,[r11,#100]
ldr r12,[sp,#48]
str r12,[r11,#104]
cmp r0, #1
bne.w CARD_LOADER_close_failed
ldr r0, [sp, #48]
cmp r0, #46
blo.w CARD_LOADER_close_failed
movw r1, #17324
cmp r0, r1
bhi.w CARD_LOADER_close_failed
mov r0, r6
movs r1, #0
movs r2, #0
add r3, sp, #44
mov.w r12,#-1
str r12,[r3]
mov.w r12,#3
str r12,[r11,#96]
movw r12,#56327
movt r12,#4135
blx r12
str r0,[r11,#100]
ldr r12,[sp,#44]
str r12,[r11,#104]
cmp r0, #1
bne.w CARD_LOADER_close_failed
ldr r0, [sp, #44]
cmp r0, #0
bne.w CARD_LOADER_close_failed
mov r0, r6
mov r1, sp
movs r2, #44
add r3, sp, #44
mov.w r12, #-1
str r12, [r3]
mov.w r12,#4
str r12,[r11,#96]
movw r12,#56233
movt r12,#4135
blx r12
str r0,[r11,#100]
ldr r12,[sp,#44]
str r12,[r11,#104]
cmp r0, #0
bmi.w CARD_LOADER_close_failed
ldr r0, [sp, #44]
cmp r0, #44
bne.w CARD_LOADER_close_failed
ldr r0, [sp]
movw r1, #0x4952
movt r1, #0x4646
cmp r0, r1
bne.w CARD_LOADER_close_failed
ldr r0, [sp, #8]
movw r1, #0x4157
movt r1, #0x4556
cmp r0, r1
bne.w CARD_LOADER_close_failed
ldr r0, [sp, #12]
movw r1, #0x6d66
movt r1, #0x2074
cmp r0, r1
bne.w CARD_LOADER_close_failed
ldr r0, [sp, #16]
cmp r0, #16
bne.w CARD_LOADER_close_failed
ldr r0, [sp, #20]
movw r1, #1
movt r1, #1
cmp r0, r1
bne.w CARD_LOADER_close_failed
ldr r0, [sp, #24]
movw r1, #8000
cmp r0, r1
bne.w CARD_LOADER_close_failed
ldr r0, [sp, #28]
movw r1, #16000
cmp r0, r1
bne.w CARD_LOADER_close_failed
ldr r0, [sp, #32]
movw r1, #2
movt r1, #16
cmp r0, r1
bne.w CARD_LOADER_close_failed
ldr r0, [sp, #36]
movw r1, #0x6164
movt r1, #0x6174
cmp r0, r1
bne.w CARD_LOADER_close_failed
ldr r7, [sp, #40]
cmp r7, #2
blo.w CARD_LOADER_close_failed
movw r0, #17280
cmp r7, r0
bhi.w CARD_LOADER_close_failed
tst r7, #1
bne.w CARD_LOADER_close_failed
ldr r0, [sp, #48]
add r1, r7, #44
cmp r0, r1
bne.w CARD_LOADER_close_failed
ldr r1, [sp, #4]
adds r1, #8
cmp r0, r1
bne.w CARD_LOADER_close_failed
mov r0, r6
mov r1, r8
mov r2, r7
add r3, sp, #44
mov.w r12, #-1
str r12, [r3]
mov.w r12,#5
str r12,[r11,#96]
movw r12,#56233
movt r12,#4135
blx r12
str r0,[r11,#100]
ldr r12,[sp,#44]
str r12,[r11,#104]
cmp r0, #0
bmi.w CARD_LOADER_close_failed
ldr r0, [sp, #44]
cmp r0, r7
bne.w CARD_LOADER_close_failed
mov r0, r6
mov.w r12,#6
str r12,[r11,#96]
movw r12,#56157
movt r12,#4135
blx r12
str r0,[r11,#100]
cmp r0, #0
bmi.w CARD_LOADER_failed

mov.w r12,#7
str r12,[r11,#96]
bl CONTEXT
str r0,[r11,#100]
mov r4,r0
cmp r4,#0
beq.w CARD_LOADER_failed
ldr r0,[r4,#164]
add r0,r0,#256
cmp r0,r8
bne.w CARD_LOADER_failed
ldr r9,[r4,#16]
add r0,r4,#256
cmp r0,r9
bne.w CARD_LOADER_failed
add r0, r4, #148
mov.w r12,#8
str r12,[r11,#96]
movw r12,#48813
movt r12,#4126
blx r12
str r0,[r11,#100]
cmp r0, #1
bne.w CARD_LOADER_busy
ldr r0, [r4, #32]
cmp r0, #1
bne.w CARD_LOADER_release_failed
ldr r0, [r4, #144]
cmp r0, #0
bne.w CARD_LOADER_release_busy

movs r0, #12
mul r10, r7, r0
mov r0, r8
mov r1, r9
lsrs r2, r7, #1
movw r3, #0x2a00
movt r3, #3
mov.w r12,#9
str r12,[r11,#96]
ldrb r0,[r4,#216]
bl GAIN_FACTOR
mov r0,r8
bl EXPAND_GAIN
str r0,[r11,#100]
cmp r0, r10
bne.w CARD_LOADER_release_failed
movw r0,#0x2a00
movt r0,#3
add r0,r9
mov r1,r8
mov r2,r7
movw r3,#0x0f80
movt r3,#0x1017
blx r3
ldrb r0,[r4,#216]
strb r0,[r4,#217]
mov r0, r9
mov r1, r10
mov.w r12,#10
str r12,[r11,#96]
movw r12,#48445
movt r12,#4126
blx r12
str r0,[r11,#100]
dsb sy
str r10, [r4, #20]
str r10, [r4, #28]
dmb sy
movs r5, #1
b CARD_LOADER_release
CARD_LOADER_release_busy:
movs r5, #2
b CARD_LOADER_release
CARD_LOADER_release_failed:
movs r5, #0
CARD_LOADER_release:
add r0, r4, #148
movw r12,#48753
movt r12,#4126
blx r12
mov r0, r5
b CARD_LOADER_done
CARD_LOADER_close_failed:
mov r0, r6
movw r12,#56157
movt r12,#4135
blx r12
CARD_LOADER_failed:
movs r0, #0
b CARD_LOADER_done
CARD_LOADER_busy:
movs r0, #2
CARD_LOADER_done:
add sp, #60
pop {r4-r11, pc}
.balign 4

CONTEXT:


movw r0, #0x8798
movt r0, #0xc1f8
ldr r0, [r0]
movw r1, #0
movt r1, #0xc970
cmp r0, r1
blo.w CONTEXT_absent
movw r1, #0x3c80
movt r1, #0xcc35
cmp r0, r1
bhi.w CONTEXT_absent
tst r0, #63
bne.w CONTEXT_absent
movw r1, #0x5500
movt r1, #7
add r0, r0, r1
ldr r1, [r0]
movw r2, #0x454f
movt r2, #0x4d53
cmp r1, r2
it ne
movne r0, #0
bx lr
CONTEXT_absent:
movs r0, #0
bx lr
.balign 4

DECODER:






push {r4-r11, lr}
sub sp, #4
mov r4, r0
mov r5, r1
mov r6, r2
cmp r4, #0
beq.w DECODER_reject
cmp r5, #0
beq.w DECODER_reject
orr r0, r4, r5
tst r0, #1
bne.w DECODER_reject
cmp r6, #1
blo.w DECODER_reject
movw r0, #0
movt r0, #1
cmp r6, r0
bhi.w DECODER_reject
lsls r0, r6, #1
cmp r3, r0
blo.w DECODER_reject
str r0, [sp]
adds r10, r5, r0
bcs DECODER_reject
lsrs r1, r6, #1
adds r1, #4
adds r9, r4, r1
bcs DECODER_reject
cmp r5, r9
bhs.w DECODER_disjoint
cmp r4, r10
blo.w DECODER_reject
DECODER_disjoint:
ldrb r8, [r4, #2]
cmp r8, #88
bhi.w DECODER_reject
ldrb r0, [r4, #3]
cmp r0, #0
bne.w DECODER_reject
ldrsh r7, [r4]
strh r7, [r5], #2
adds r4, #4
subs r6, #1
beq.w DECODER_done
adr r9, DECODER_steps
adr r10, DECODER_indices
movs r11, #0
DECODER_decode:
ldrb r0, [r4]
cmp r11, #0
beq.w DECODER_low_nibble
lsrs r0, #4
adds r4, #1
DECODER_low_nibble:
and r0, r0, #15
eor r11, r11, #1
ldrh r1, [r9, r8, lsl #1]
lsrs r2, r1, #3
tst r0, #1
it ne
addne r2, r2, r1, lsr #2
tst r0, #2
it ne
addne r2, r2, r1, lsr #1
tst r0, #4
it ne
addne r2, r2, r1
tst r0, #8
ite eq
addeq r7, r7, r2
subne r7, r7, r2
ssat r7, #16, r7
strh r7, [r5], #2
ldrsb r1, [r10, r0]
add r8, r8, r1
cmp r8, #0
it lt
movlt r8, #0
cmp r8, #88
it gt
movgt r8, #88
subs r6, #1
bne.w DECODER_decode
DECODER_done:
ldr r0, [sp]
b DECODER_finish
DECODER_reject:
movs r0, #0
DECODER_finish:
add sp, #4
pop {r4-r11, pc}
.balign 4
DECODER_steps:
.short 7,8,9,10,11,12,13,14,16,17,19,21,23,25,28,31,34,37,41,45,50,55,60,66,73,80,88,97,107,118,130,143,157,173,190,209,230,253,279,307,337,371,408,449,494,544,598,658,724,796,876,963,1060,1166,1282,1411,1552,1707,1878,2066,2272,2499,2749,3024,3327,3660,4026,4428,4871,5358,5894,6484,7132,7845,8630,9493,10442,11487,12635,13899,15289,16818,18500,20350,22385,24623,27086,29794,32767
DECODER_indices:
.byte 255,255,255,255,2,4,6,8,255,255,255,255,2,4,6,8
.balign 4

EXPAND:






mov.w r12,#4096
EXPAND_GAIN:
push.w {r4-r11, r12, lr}
sub sp,#8
str r12,[sp]
cmp r0, #0
beq.w EXPAND_invalid
cmp r1, #0
beq.w EXPAND_invalid
orr.w r12, r0, r1
tst.w r12, #1
bne.w EXPAND_invalid
cmp r2, #0
beq.w EXPAND_invalid
mov.w r12, #65536
cmp r2, r12
bhi.w EXPAND_invalid
add.w r11, r2, r2, lsl #1
lsl.w r11, r11, #3
cmp r3, r11
blo.w EXPAND_invalid
adds.w r3, r1, r11
bcs EXPAND_invalid
adds.w r12, r0, r2, lsl #1
bcs EXPAND_invalid
cmp r0, r3
bhs.w EXPAND_valid
cmp r1, r12
blo.w EXPAND_invalid
EXPAND_valid:
mov r4, r0
mov r5, r1
mov r6, r2
movw r10, #0xaaab
movt r10, #0xaaaa
EXPAND_sample:
ldrsh.w r7, [r4]
mov r8, r7
cmp r6, #1
beq.w EXPAND_last_sample
ldrsh.w r8, [r4, #2]
EXPAND_last_sample:
sub.w r12, r8, r7
movs r9, #0
EXPAND_phase:
mul r0, r12, r9
add.w r1, r7, r7, lsl #1
add.w r0, r0, r1, lsl #1

asrs r1, r0, #31
eors r0, r1
subs r0, r0, r1
umull r2, r3, r0, r10
lsrs r0, r3, #2
ldr r3,[sp]
cmp r3,#4096
beq EXPAND_gain_done
mul r0,r3,r0
add.w r0,r0,#2048
lsrs r0,#12
cmp r3,#4096
bls EXPAND_gain_done
// Soft knee above 87.5% full scale leaves headroom on positive gain.
movw r2,#28672
cmp r0,r2
bls EXPAND_gain_done
subs r0,r0,r2
add.w r0,r2,r0,lsr #4
EXPAND_gain_done:
eors r0, r1
subs r0, r0, r1
strh r0, [r5], #2
strh r0, [r5], #2
adds r9, #1
cmp r9, #6
bne.w EXPAND_phase
adds r4, #2
subs r6, #1
bne.w EXPAND_sample
mov r0, r11
b EXPAND_return
EXPAND_invalid:
movs r0, #0
EXPAND_return:
add sp,#8
pop.w {r4-r11, r12, pc}
.balign 4

RESOLVER:









push {r4-r10, lr}
mov r4, r3
mov r7, r2
cmp r4, #0
beq.w RESOLVER_reject
tst r4, #3
bne.w RESOLVER_reject
adds r3, r4, #32
bcs RESOLVER_reject
cmp r7, #0
bmi.w RESOLVER_reject
cmp r0, #18
bhi.w RESOLVER_reject
beq.w RESOLVER_custom
movw r5, #0x9074
movt r5, #0xc188
movw r6, #0x4280
cmp r0, #4
beq.w RESOLVER_native_four
cmp r0, #5
bne.w RESOLVER_check_output
movw r5, #0x7234
movt r5, #0xc188
movw r6, #0x1e40
b RESOLVER_check_output
RESOLVER_native_four:
movw r5, #0x5414
movt r5, #0xc188
movw r6, #0x1e20
b RESOLVER_check_output
RESOLVER_custom:
cmp r1, #0
beq.w RESOLVER_reject
tst r1, #3
bne.w RESOLVER_reject
adds r2, r1, #20
bcs RESOLVER_reject
cmp r4, r2
bhs.w RESOLVER_state_disjoint
cmp r1, r3
blo.w RESOLVER_reject
RESOLVER_state_disjoint:
ldr r2, [r1, #16]
cmp r2, #1
bne.w RESOLVER_reject
ldr r5, [r1]
ldr r6, [r1, #4]
ldr r8, [r1, #8]
ldr r9, [r1, #12]
cmp r5, #0
beq.w RESOLVER_reject
tst r5, #3
bne.w RESOLVER_reject
cmp r6, #4
blo.w RESOLVER_reject
cmp r6, #0x40000
bhi.w RESOLVER_reject
tst r6, #3
bne.w RESOLVER_reject
cmp r8, #0
beq.w RESOLVER_reject
adds r9, r9, r8
bcs RESOLVER_reject
cmp r5, r8
blo.w RESOLVER_reject
adds r10, r5, r6
bcs RESOLVER_reject
cmp r10, r9
bhi.w RESOLVER_reject
RESOLVER_check_output:
adds r2, r5, r6
bcs RESOLVER_reject
cmp r4, r2
bhs.w RESOLVER_write_output
cmp r5, r3
blo.w RESOLVER_reject
RESOLVER_write_output:
movw r0, #0x0502
movt r0, #0x0101
str r0, [r4]
str r6, [r4, #4]
str r5, [r4, #8]
str r6, [r4, #12]
movs r0, #1
str r0, [r4, #16]
movs r1, #0
str r1, [r4, #20]
str r1, [r4, #28]
cmp r7, #1
it ne
movne r1, #1
str r1, [r4, #24]
pop {r4-r10, pc}
RESOLVER_reject:
movs r0, #0
pop {r4-r10, pc}
.balign 4

START:














push {r4-r8, lr}
sub sp, #16
mov r4, r0
mov r6, r1
movs r0, #0
str r0, [sp, #8]
movw r5, #0xd2f4
movt r5, #0xc188
ldrb r0, [r5]
ldrb r1, [r5, #1]
orrs r0, r1
ldrb r1, [r5, #2]
orrs r0, r1
ldr r1, [r4, #80]
orrs r0, r1
bne.w START_busy
ldr r0, [r4, #40]
ldr r1, [r4, #48]
orrs r0, r1
ldr r1, [r4, #56]
orrs r0, r1
beq.w START_empty_route
movs r0, #1
str r0, [r4, #80]
movs r0, #2
strb r0, [r5]
movs r0, #0
str r0, [r5, #4]
str r0, [r5, #8]
str r0, [r5, #12]
movs r7, #1
str r7, [r4, #76]
mov r0, r4
mov r1, r6
movw r12,#46501
movt r12,#4102
blx r12
cmp r0, #1
bne.w START_failed
movs r7, #2
str r7, [r4, #76]
add r0, r4, #36
mov r1, r6
movw r12,#46077
movt r12,#4102
blx r12
cmp r0, #1
bne.w START_failed
ldr r7, [r4, #40]
ldr r0, [r4, #48]
orrs r7, r0
ldr r8, [r4, #56]
cmp r7, #0
beq.w START_alternate_submit
movs r0, #3
str r0, [r4, #76]
add r0, r4, #12
mov r1, r6
movw r12,#47087
movt r12,#4102
blx r12
cmp r0, #1
bne.w START_failed
START_alternate_submit:
cmp r8, #0
beq.w START_normal_start
movs r0, #4
str r0, [r4, #76]
add r0, r4, #12
mov r1, r6
movw r12,#47159
movt r12,#4102
blx r12
cmp r0, #1
bne.w START_failed
START_normal_start:
cmp r7, #0
beq.w START_alternate_start
movs r0, #5
str r0, [r4, #76]
movs r0, #1
strb r0, [r5, #1]
movs r0, #2
str r0, [sp]
ldr r0, [r4, #68]
str r0, [sp, #4]
mov r0, sp
mov r1, r6
movw r12,#46573
movt r12,#4102
blx r12
cmp r0, #1
bne.w START_failed
START_alternate_start:
cmp r8, #0
beq.w START_started
movs r0, #6
str r0, [r4, #76]
movs r0, #1
strb r0, [r5, #2]
movs r0, #2
str r0, [sp]
ldr r0, [r4, #72]
str r0, [sp, #4]
mov r0, sp
mov r1, r6
movw r12,#46775
movt r12,#4102
blx r12
cmp r0, #1
bne.w START_failed
START_started:
movs r0, #1
strb r0, [r5]
movs r1, #2
str r1, [r4, #80]
b START_done
START_failed:
movs r1, #3
str r1, [r4, #80]
movs r0, #0
b START_done
START_busy:
movs r0, #2
b START_done
START_empty_route:
movs r0, #3
START_done:
add sp, #16
pop {r4-r8, pc}
.balign 4

FINISH:








push {r4, lr}
mov r4, r0
ldr r2, [r4, #80]
subs r2, r2, #2
cmp r2, #2
bhi.w FINISH_premature
movw r3, #0xd2f4
movt r3, #0xc188
ldrb r0, [r3]
ldrb r2, [r3, #1]
orrs r0, r2
ldrb r2, [r3, #2]
orrs r0, r2
bne.w FINISH_premature
ldr r0, [r3, #4]
orrs r0, r1
bne.w FINISH_failed
movs r0, #0
str r0, [r4, #80]
movs r0, #1
pop {r4, pc}
FINISH_failed:
movs r0, #2
strb r0, [r3]
movs r0, #3
str r0, [r4, #80]
movs r0, #0
pop {r4, pc}
FINISH_premature:
movs r0, #2
pop {r4, pc}
.balign 4

SHUTTER:

mov r1, sp
movw r0, #4
movt r0, #0x0419
blx r2
push {r0-r3, r12, lr}
mrs r3, apsr
push {r3, r4}
bl PRODUCER
pop {r3, r4}
msr apsr_nzcvq, r3
pop {r0-r3, r12, lr}
ldr.w pc,SHUTTER_TAIL_0
.balign 4
SHUTTER_TAIL_0:
.word 268903865
.balign 4

COMPLETION:


push {r4-r6, lr}
mov r4, r0
movw r0, #0x5030
movt r0, #0xc21a
ldrb r1, [r0]
cmp r1, #254
bne.w COMPLETION_original
ldr r1, [r0, #4]
.balign 4
ldr.w r2,REL_COMPLETION_0
PC_COMPLETION_0:
add r2,pc
b.w END_COMPLETION_0
.balign 4
REL_COMPLETION_0:
.word BUSINESS + 1-(PC_COMPLETION_0+4)
END_COMPLETION_0:
cmp r1, r2
bne.w COMPLETION_original
bl CONTEXT
cmp r0, #0
beq.w COMPLETION_refused
ldr r1, [r0, #144]
cmp r1, #2
blo.w COMPLETION_refused
cmp r1, #3
bhi.w COMPLETION_refused
ldr r0, [r4, #20]
ldr r0, [r0]
ldr r0, [r0]
movw r1, #0x0016
movt r1, #0x4314
cmp r0, r1
beq.w COMPLETION_normal
adds r1, #19
cmp r0, r1
bne.w COMPLETION_refused
movs r2, #2
b COMPLETION_flag
COMPLETION_normal:
movs r2, #1
COMPLETION_flag:
movw r0, #0xd2f4
movt r0, #0xc188
ldrb r0, [r0, r2]
cmp r0, #2
bne.w COMPLETION_refused
COMPLETION_original:
mov r0, r4
pop {r4-r6, lr}
ldr.w pc,COMPLETION_TAIL_1
.balign 4
COMPLETION_TAIL_1:
.word 268877155
COMPLETION_refused:
movs r0, #0
pop {r4-r6, pc}
.balign 4

PREEMPT:


cmp r0, #4
beq.w PREEMPT_allowed
cmp r0, #5
beq.w PREEMPT_allowed
cmp r0, #254
bne.w PREEMPT_denied
push {r0-r3, r12, lr}
bl CONTEXT
cmp r0, #0
beq.w PREEMPT_denied_saved
ldr r1, [r0, #144]
cmp r1, #2
blo.w PREEMPT_denied_saved
cmp r1, #3
bhi.w PREEMPT_denied_saved
movw r0, #0x5030
movt r0, #0xc21a
ldrb r1, [r0]
cmp r1, #254
bne.w PREEMPT_denied_saved
ldr r1, [r0, #4]
.balign 4
ldr.w r2,REL_PREEMPT_0
PC_PREEMPT_0:
add r2,pc
b.w END_PREEMPT_0
.balign 4
REL_PREEMPT_0:
.word BUSINESS + 1-(PC_PREEMPT_0+4)
END_PREEMPT_0:
cmp r1, r2
bne.w PREEMPT_denied_saved

bl CONTEXT
movs r1,#0
str r1,[r0,#152]
pop {r0-r3, r12, lr}
PREEMPT_allowed:
ldr.w pc,PREEMPT_TAIL_1
.balign 4
PREEMPT_TAIL_1:
.word 268874165
PREEMPT_denied_saved:
pop {r0-r3, r12, lr}
PREEMPT_denied:
ldr.w pc,PREEMPT_TAIL_2
.balign 4
PREEMPT_TAIL_2:
.word 268874191
.balign 4

SELECT:


push {r4-r6,lr}
mov r4,r0
bl OWNER
cmp r0,#0
beq.w SELECT_done
ldr r0,[r0,#2016]
movw r5,#0xf104
cmp r0,#1
beq.w SELECT_choose
adds r5,#1
SELECT_choose:
ldr r0,[r4,#36]
cmp r0,#0
beq.w SELECT_done

bic r6,r5,#1
mov r0,r4
mov r1,r6
movs r2,#0
movw r12,#31077
movt r12,#4160
blx r12
mov r0,r4
adds r1,r6,#1
movs r2,#0
movw r12,#31077
movt r12,#4160
blx r12
SELECT_TAIL:
mov r0,r4
mov r1,r5
movw r12,#22607
movt r12,#4160
blx r12
mov r0,r4
mov r1,r5
movs r2,#1
movw r12,#31077
movt r12,#4160
blx r12
b.w SELECT_done
SELECT_done:
movs r0,#0
pop {r4-r6,pc}
.balign 4

ACTION:
push {r4,lr}
mov r4,r0
movw r0,#0x8e4c
movt r0,#0xc29a
movw r12,#3569
movt r12,#4119
blx r12
cmp r0,#1
bne.w ACTION_action_done
bl OWNER
cmp r0,#0
beq.w ACTION_action_nochange
ldr r1,[r0,#2016]
cmp r1,r4
beq.w ACTION_action_nochange
str r4,[r0,#2016]
dmb sy
bl CONTEXT
cmp r0,#0
beq.w ACTION_action_unlock
rsb r1,r4,#2
str r1,[r0,#252]
movs r1,#1
str r1,[r0,#204]
dmb sy
b ACTION_action_unlock
ACTION_action_nochange:
movs r4,#2
ACTION_action_unlock:
movw r0,#0x8e4c
movt r0,#0xc29a
movw r12,#3563
movt r12,#4119
blx r12
cmp r4,#2
beq.w ACTION_action_done
bl RELOAD_REQUEST
ACTION_action_done:
movs r0,#0
pop {r4,pc}
.balign 4

ON:
movs r0,#1
b.w ACTION
.balign 4

OFF:
movs r0,#0
b.w ACTION
.balign 4

CLEANUP:

push {r4-r6, lr}
mov r4, r0
mov r5, r1
bl CONTEXT
cmp r0, #0
beq.w CLEANUP_original
ldr r1, [r0, #8]
cmp r1, r5
bne.w CLEANUP_original
ldr r1, [r5]
ldr r2, [r0, #4]
cmp r1, r2
bne.w CLEANUP_original
movs r1, #0
str r1, [r0, #4]
str r1, [r0, #8]
dmb sy
str r1, [r0, #40]
dmb sy
add r0, r0, #148
movw r12,#48753
movt r12,#4126
blx r12
CLEANUP_original:
mov r0, r4
mov r1, r5
pop {r4-r6, lr}
b.w CLEANUP_KICK
.balign 4

PLAY_ALLOWED:
push {r4,lr}
mov r4,r0
ldr r0,[r4,#180]
cmp r0,#0
bne.w PLAY_ALLOWED_refused
ldr r0,[r4,#168]
cmp r0,#0
bne.w PLAY_ALLOWED_refused
bl ENABLED
cmp r0,#1
bne.w PLAY_ALLOWED_refused
ldr r0,[r4,#168]
cmp r0,#0
bne.w PLAY_ALLOWED_refused
movs r0,#1
pop {r4,pc}
PLAY_ALLOWED_refused:
movs r0,#0
pop {r4,pc}
.balign 4

MENU_WRAPPER:
push {r0-r5,r12,lr}
mrs r4,apsr
bl MENU_HELPER
msr apsr_nzcvqg,r4
pop {r0-r5,r12,lr}
push {r4-r8,lr}
ldr.w pc,MENU_WRAPPER_TAIL_0
.balign 4
MENU_WRAPPER_TAIL_0:
.word 273465587
.balign 4

MENU_HELPER:
push {r4,lr}
bl UI_REQUEST
pop {r4,pc}
.balign 4

CONTROL_PRODUCER:


push {r4-r8, lr}
bl CONTEXT
mov r4, r0
cmp r4, #0
beq.w CONTROL_PRODUCER_refused
ldr r0, [r4, #32]
cmp r0, #1
bne.w CONTROL_PRODUCER_refused
ldr r0,[r4,#180]
cmp r0,#1
bne.w CONTROL_PRODUCER_refused
ldr r0, [r4, #144]
cmp r0, #0
beq.w CONTROL_PRODUCER_phase_allowed
cmp r0, #2
bne.w CONTROL_PRODUCER_refused
CONTROL_PRODUCER_phase_allowed:

add r8, r4, #148
mov r0, r8
movw r12,#48813
movt r12,#4126
blx r12
cmp r0, #1
bne.w CONTROL_PRODUCER_refused
ldr r0,[r4,#180]
cmp r0,#1
bne.w CONTROL_PRODUCER_release_claim
movs r0, #1
str r0, [r4, #40]
dmb sy
movs r0, #12
movs r1, #0
movw r12,#19013
movt r12,#4118
blx r12
mov r5, r0
cmp r5, #0
beq.w CONTROL_PRODUCER_release_claim
movs r0, #36
movs r1, #0
movw r12,#19013
movt r12,#4118
blx r12
mov r6, r0
cmp r6, #0
beq.w CONTROL_PRODUCER_free_envelope
mov r0, r6
movs r1, #0
movs r2, #9
CONTROL_PRODUCER_clear_request:
str r1, [r0], #4
subs r2, #1
bne.w CONTROL_PRODUCER_clear_request
movs r0, #1
str r0, [r6]
str r0, [r6, #24]
movs r0, #31
strb r0, [r6, #4]
movs r0, #254
strb r0, [r6, #28]
.balign 4
ldr.w r0,REL_CONTROL_PRODUCER_0
PC_CONTROL_PRODUCER_0:
add r0,pc
b.w END_CONTROL_PRODUCER_0
.balign 4
REL_CONTROL_PRODUCER_0:
.word BUSINESS + 1-(PC_CONTROL_PRODUCER_0+4)
END_CONTROL_PRODUCER_0:
str r0, [r6, #32]
str r6, [r5]
.balign 4
ldr.w r0,REL_CONTROL_PRODUCER_1
PC_CONTROL_PRODUCER_1:
add r0,pc
b.w END_CONTROL_PRODUCER_1
.balign 4
REL_CONTROL_PRODUCER_1:
.word CLEANUP + 1-(PC_CONTROL_PRODUCER_1+4)
END_CONTROL_PRODUCER_1:
str r0, [r5, #4]
movs r0, #0
str r0, [r5, #8]
str r6, [r4, #4]
str r5, [r4, #8]
dmb sy
movw r0, #0x001e
movt r0, #0x0418
mov r1, r5
movw r12,#11265
movt r12,#4106
blx r12
cmp r0, #1
beq.w CONTROL_PRODUCER_queued
movs r0, #0
str r0, [r4, #4]
str r0, [r4, #8]
mov r0, r6
movw r12,#19031
movt r12,#4118
blx r12
CONTROL_PRODUCER_free_envelope:
mov r0, r5
movw r12,#19031
movt r12,#4118
blx r12
CONTROL_PRODUCER_release_claim:
dmb sy
movs r0, #0
str r0, [r4, #40]
mov r0, r8
dmb sy
movw r12,#48753
movt r12,#4126
blx r12
b CONTROL_PRODUCER_refused
CONTROL_PRODUCER_queued:
movs r0, #1
b CONTROL_PRODUCER_done
CONTROL_PRODUCER_refused:
movs r0, #0
CONTROL_PRODUCER_done:
pop {r4-r8, pc}
.balign 4

LOAD_KICK:
push {r4,lr}
bl CONTEXT
mov r4,r0
cmp r4,#0
beq.w LOAD_KICK_done
bl BOOTSTRAP
bl RELOAD_REQUEST
ldr r1,[r4,#168]
cmp r1,#1
beq.w LOAD_KICK_done
mov.w r0,#-1
str r0,[r4,#172]
movs r0,#0
strb r0,[r4,#219]
str r0,[r4,#180]
LOAD_KICK_done:
pop {r4,pc}
.balign 4

DISPATCH_GATE:
push {lr}
sub sp,#4
ldr r0,[r5,#180]
cmp r0,#1
bne.w DISPATCH_GATE_normal
mov r0,r4
mov r1,r5
bl WORKER_CONTROL
movs r0,#0
add sp,#4
pop {pc}
DISPATCH_GATE_normal:
mov r0,r5
add sp,#4
pop {lr}
b.w PLAY_ALLOWED
.balign 4

BUSY_GATE:
push {lr}
sub sp,#4
ldr r0,[r5,#180]
cmp r0,#1
bne.w BUSY_GATE_normal
mov r0,r4
mov r1,r5
bl WORKER_CONTROL
movs r0,#0
add sp,#4
pop {pc}
BUSY_GATE_normal:
add sp,#4
pop {lr}
b.w ENABLED
.balign 4

AUDIO_RETURN:

strd r3,r2,[r1,#8]
push {r0-r3,r12,lr}
mrs r4,apsr
push {r4,r5}
bl AUTO_ARM
pop {r4,r5}
msr apsr_nzcvqg,r4
pop {r0-r3,r12,lr}
pop {r4,pc}
.balign 4

AUTO_ARM:

push {r4-r8,lr}
bl CONTEXT
mov r4,r0
cbnz r4,AUTO_ARM_CB_1
b.w AUTO_ARM_done
AUTO_ARM_CB_1:
ldr r0,[r4,#32]
cmp r0,#1
bne.w AUTO_ARM_done
ldr r0,[r4,#184]
cbz r0,AUTO_ARM_CB_2
b.w AUTO_ARM_done
AUTO_ARM_CB_2:
movs r0,#1
str r0,[r4,#184]
dmb sy
movs r0,#96
movs r1,#0
movw r12,#19013
movt r12,#4118
blx r12
mov r5,r0
cbnz r5,AUTO_ARM_CB_3
b.w AUTO_ARM_failed
AUTO_ARM_CB_3:
movs r1,#96
movw r12,#3885
movt r12,#4119
blx r12
add r0,r5,#64
movw r1,#0xe314
movt r1,#0xc18f
movs r2,#28
movw r3,#0x0f80
movt r3,#0x1017
blx r3
add r0,r5,#80
.balign 4
ldr.w r1,REL_AUTO_ARM_0
PC_AUTO_ARM_0:
add r1,pc
b.w END_AUTO_ARM_0
.balign 4
REL_AUTO_ARM_0:
.word AUTO_NAME-(PC_AUTO_ARM_0+4)
END_AUTO_ARM_0:
movs r2,#8
movw r3,#0x0f80
movt r3,#0x1017
blx r3
str r5,[r4,#184]
dmb sy
bl AUTO_CREATE
b AUTO_ARM_done
AUTO_ARM_failed:
movs r0,#3
str r0,[r4,#188]
AUTO_ARM_done:
pop {r4-r8,pc}
.balign 4

AUTO_CREATE:

push {r6,lr}
mov r0,r5
add r1,r5,#64
.balign 4
ldr.w r2,REL_AUTO_CREATE_0
PC_AUTO_CREATE_0:
add r2,pc
b.w END_AUTO_CREATE_0
.balign 4
REL_AUTO_CREATE_0:
.word AUTO_CALLBACK + 1-(PC_AUTO_CREATE_0+4)
END_AUTO_CREATE_0:
movs r3,#1
bl TASK_INIT
cmp r0,#1
bne.w AUTO_CREATE_failed
movs r0,#1
str r0,[r4,#188]
dmb sy
mov r0,r5
movs r1,#1
movw r12,#3385
movt r12,#4119
blx r12
cmp r0,#0
beq.w AUTO_CREATE_done
AUTO_CREATE_failed:
movs r0,#3
str r0,[r4,#188]
AUTO_CREATE_done:
pop {r6,pc}
.balign 4

AUTO_CHECK:

push {r4,lr}
bl CONTEXT
mov r4,r0
cbnz r4,AUTO_CHECK_CB_1
b.w AUTO_CHECK_no
AUTO_CHECK_CB_1:
ldr r0,[r4,#32]
cmp r0,#1
bne.w AUTO_CHECK_no
ldr r0,[r4,#184]
cmp r0,r6
bne.w AUTO_CHECK_no
ldr r0,[r4,#188]
cmp r0,#1
bne.w AUTO_CHECK_no
.balign 4
ldr.w r0,REL_AUTO_CHECK_0
PC_AUTO_CHECK_0:
add r0,pc
b.w END_AUTO_CHECK_0
.balign 4
REL_AUTO_CHECK_0:
.word PREFIX-(PC_AUTO_CHECK_0+4)
END_AUTO_CHECK_0:
movw r12,#26495
movt r12,#4134
blx r12
cmp r0,#1
bhi.w AUTO_CHECK_no
movw r12,#26449
movt r12,#4134
blx r12
cmp r0,#0
bne.w AUTO_CHECK_no
mov r0,r4
pop {r4,pc}
AUTO_CHECK_no:
movs r0,#0
pop {r4,pc}
.balign 4

STORAGE_RETURN:


str r0,[r1]
push {r0-r3,r12,lr}
mrs r4,apsr
push {r4,r5}
nop.w
pop {r4,r5}
msr apsr_nzcvqg,r4
pop {r0-r3,r12,lr}
pop {r4,pc}
.balign 4

RELOAD_ACTION:
movs r0,#0
bx lr
.balign 4
PATH:
.byte 65,58,92,83,72,85,84,84,69,82,92,49,46,87,65,86,0

.balign 4
AUTO_NAME:
.byte 77,69,79,87,65,85,84,79

.balign 4
NAME:
.byte 77,69,79,87,67,65,82,68

.balign 4

.balign 4
PREFIX:
.byte 65,58,0

.balign 4
ORIGINAL_CONFIG_FILENAME_UNUSED:
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

.balign 4
ASSET:
@STARTUP_AUDIO@

.balign 4
BLOB:
@MENU@
.balign 4
CFG_FILENAME:
.byte 65,58,92,83,104,117,116,116,101,114,115,111,117,110,100,77,69,77,46,83,69,76,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

.balign 4
PATH_TABLE:
.word WAV_1-PATH_TABLE
.word WAV_2-PATH_TABLE
.word WAV_3-PATH_TABLE
.word WAV_4-PATH_TABLE
.word WAV_5-PATH_TABLE
.word WAV_6-PATH_TABLE
.word WAV_7-PATH_TABLE
.word WAV_8-PATH_TABLE
.word WAV_9-PATH_TABLE
.word WAV_10-PATH_TABLE
.word WAV_11-PATH_TABLE
.word WAV_12-PATH_TABLE
.word WAV_13-PATH_TABLE
.word WAV_14-PATH_TABLE
.word WAV_15-PATH_TABLE
WAV_1:
.byte 65,58,92,83,72,85,84,84,69,82,92,49,46,87,65,86,0
WAV_2:
.byte 65,58,92,83,72,85,84,84,69,82,92,50,46,87,65,86,0
WAV_3:
.byte 65,58,92,83,72,85,84,84,69,82,92,51,46,87,65,86,0
WAV_4:
.byte 65,58,92,83,72,85,84,84,69,82,92,52,46,87,65,86,0
WAV_5:
.byte 65,58,92,83,72,85,84,84,69,82,92,53,46,87,65,86,0
WAV_6:
.byte 65,58,92,83,72,85,84,84,69,82,92,54,46,87,65,86,0
WAV_7:
.byte 65,58,92,83,72,85,84,84,69,82,92,55,46,87,65,86,0
WAV_8:
.byte 65,58,92,83,72,85,84,84,69,82,92,56,46,87,65,86,0
WAV_9:
.byte 65,58,92,83,72,85,84,84,69,82,92,57,46,87,65,86,0
WAV_10:
.byte 65,58,92,83,72,85,84,84,69,82,92,49,48,46,87,65,86,0
WAV_11:
.byte 65,58,92,83,72,85,84,84,69,82,92,49,49,46,87,65,86,0
WAV_12:
.byte 65,58,92,83,72,85,84,84,69,82,92,49,50,46,87,65,86,0
WAV_13:
.byte 65,58,92,83,72,85,84,84,69,82,92,49,51,46,87,65,86,0
WAV_14:
.byte 65,58,92,83,72,85,84,84,69,82,92,49,52,46,87,65,86,0
WAV_15:
.byte 65,58,92,83,72,85,84,84,69,82,92,49,53,46,87,65,86,0
.balign 4
AUTHOR_FONT:
@LOCAL_FONT@
.balign 4

// Sidecar bytes 216-218: requested gain, applied gain, volume-only request.
// The default is index zero. These bytes are cleared with the sidecar.
GAIN_FACTOR:
    cmp r0,#7
    it hi
    movhi r0,#0
    adr.w r12,GAIN_TABLE
    ldrh r12,[r12,r0,lsl #1]
    bx lr
.balign 4
GAIN_TABLE:
    .hword 4096,5157,6492,8173,2584,2584,3254,10289
.balign 4

// Change the current asset using the retained, unmodified 8 kHz samples.
// The same audio semaphore, phase check and cache publish as CARD_LOADER apply.
VOLUME_APPLY:
    push {r4-r8,lr}
    mov r4,r0
    add r8,r4,#148
    mov r0,r8
    movw r12,#48813
    movt r12,#4126
    blx r12
    movs r7,#0
    cmp r0,#1
    bne VOLUME_APPLY_done
    bl CONTEXT
    cmp r0,r4
    bne VOLUME_APPLY_unlock
    ldr r0,[r4,#32]
    cmp r0,#1
    bne VOLUME_APPLY_unlock
    ldr r0,[r4,#144]
    cbnz r0,VOLUME_APPLY_unlock
    ldr r5,[r4,#20]
    movw r3,#0x2a00
    movt r3,#3
    cmp r5,r3
    bhi VOLUME_APPLY_unlock
    movw r0,#0xaaab
    movt r0,#0xaaaa
    umull r2,r1,r5,r0
    lsrs r2,r1,#4
    movs r0,#24
    mul r0,r2,r0
    cmp r0,r5
    bne VOLUME_APPLY_unlock
    cbz r2,VOLUME_APPLY_unlock
    ldr r6,[r4,#16]
    add.w r0,r4,#256
    cmp r0,r6
    bne VOLUME_APPLY_unlock
    // GAIN_FACTOR preserves r1-r3 and returns the multiplier in r12.
    ldrb r0,[r4,#216]
    bl GAIN_FACTOR
    mov r1,r6
    add r0,r6,r3
    bl EXPAND_GAIN
    cmp r0,r5
    bne VOLUME_APPLY_unlock
    mov r0,r6
    mov r1,r5
    movw r12,#48445
    movt r12,#4126
    blx r12
    dsb sy
    ldrb r0,[r4,#216]
    strb r0,[r4,#217]
    dmb sy
    movs r7,#1
VOLUME_APPLY_unlock:
    mov r0,r8
    movw r12,#48753
    movt r12,#4126
    blx r12
VOLUME_APPLY_done:
    mov r0,r7
    pop {r4-r8,pc}
.balign 4

// LOADER_CALLBACK confirms that its persistent task still owns the context.
// Result: 0 lost context, 1 continue silently, 2 preview an applied manual change.
VOLUME_FINISH:
    push {r4-r6,lr}
    mov r4,r0
    mov r5,r1
    ldrb r0,[r4,#216]
    ldrb r1,[r4,#217]
    cmp r0,r1
    bne VOLUME_FINISH_apply
    cmp r5,#1
    bne VOLUME_FINISH_done
    b VOLUME_FINISH_audition
VOLUME_FINISH_apply:
    mov r0,r4
    bl VOLUME_APPLY
    mov r6,r0
    bl CONTEXT
    cmp r0,r4
    bne VOLUME_FINISH_dead_context
    cmp r6,#1
    beq VOLUME_FINISH_save
    ldrb r0,[r4,#217]
    strb r0,[r4,#216]
    b VOLUME_FINISH_done
VOLUME_FINISH_save:
    // Save only explicit user changes here. Recovering a stored gain with a
    // missing WAV must not replace the remembered slot with the fallback.
    cmp r5,#1
    bne VOLUME_FINISH_done
    mov r0,r4
    bl CFG_SAVE
    bl CONTEXT
    cmp r0,r4
    bne VOLUME_FINISH_dead_context
VOLUME_FINISH_audition:
    movs r0,#2
    pop {r4-r6,pc}
VOLUME_FINISH_done:
    movs r0,#1
    pop {r4-r6,pc}
VOLUME_FINISH_dead_context:
    movs r0,#0
    pop {r4-r6,pc}
.balign 4
