.section .text.touch_gate
push {r0-r5,r12,lr}
mrs r5,apsr
movw r1,#0x261
cmp r0,r1
bne stock
bl 0x10408e7c
bl 0x1002f800
cmp r0,#1
bne stock
pop {r0-r5,r12,lr}
movs r0,#0
bx lr
stock:
msr apsr_nzcvqg,r5
pop {r0-r5,r12,lr}
push.w {r1,r2,r3,r4,r5,r6,r7,r8,r9,lr}
b.w 0x10503fe0

.section .text.sound_owner
push {r1-r5,lr}
mov r4,r0
bl 282265696
mov r1,r0
cmp r1,#0
beq no
addw r2,r1,#0x560
cmp r4,r2
beq main
addw r2,r1,#0xa00
cmp r4,r2
bne no
movw r3,#0x3b2
b check
main:
movw r3,#0x3b1
check:
ldrb r2,[r4]
cmp r2,#2
bne no
ldrh r2,[r4,#2]
cmp r2,r3
bne no
movs r0,#1
pop {r1-r5,pc}
no:
movs r0,#0
pop {r1-r5,pc}

.section .text.host
b.w ENSURE
.space 28
b.w GET_SOUND
.space 28
b.w REGISTER_SOUND
.space 28
b.w GET_SLOW
.space 28
b.w REGISTER_SLOW
.space 28

ROOT:
push {r3-r5,lr}
bl ROOT_RAW
mov r4,r0
cmp r4,#0
beq ROOT_RETURN
bl LIVE_CONTEXT
cmp r0,#0
beq ROOT_RETURN
ldr.w r3,[r4,#0x514]
cmp r0,r3
bne ROOT_ABSENT
ldr.w r3,[r4,#0x518]
cmp r2,r3
bne ROOT_ABSENT
ldr.w r3,[r4,#0x51c]
cmp r1,r3
ite eq
moveq r0,r4
movne r0,#0
ROOT_RETURN:
pop {r3-r5,pc}
ROOT_ABSENT:
movs r0,#0
b ROOT_RETURN
LIVE_CONTEXT:
push {r4,lr}
bl 0x1002dab4
cmp r0,#0
beq LIVE_DONE
ldr.w r1,[r0,#248]
movw r2,#21331
movt r2,#21058
cmp r1,r2
bne LIVE_NO
ldr.w r1,[r0,#244]
cmp r1,#0
beq LIVE_NO
tst r1,#3
bne LIVE_NO
ldr r3,[r1,#36]
cmp r3,r2
bne LIVE_NO
ldr r3,[r1,#32]
cmp r3,r0
bne LIVE_NO
ldr r2,[r1,#24]
b LIVE_DONE
LIVE_NO:
movs r0,#0
LIVE_DONE:
pop {r4,pc}
ROOT_RAW:
movw r0,#31856
movt r0,#49539
ldr r0,[r0]
cmp r0,#0
beq ZERO
tst r0,#3
bne ZERO
movw r1,#18240
movt r1,#49543
cmp r0,r1
beq ZERO
ldr r1,[r0,#24]
movw r2,#21554
movt r2,#18515
cmp r1,r2
bne ZERO
ldr r1,[r0,#28]
cmp r1,#1536
bne ZERO
bx lr
ZERO:
movs r0,#0
bx lr
ENSURE:
push {r4-r8,lr}
bl ROOT
cmp r0,#0
bne ENSURE_DONE
bl LIVE_CONTEXT
mov r6,r0
mov r7,r2
mov r8,r1
cmp r6,#0
beq ENSURE_NO
movw r4,#31816
movt r4,#49539
ldr r0,[r4,#36]
cmp r0,#0
bne ENSURE_NO
bl ROOT_RAW
mov r5,r0
cmp r5,#0
bne ENSURE_REBIND
ldr r0,[r4,#40]
movw r1,#18240
movt r1,#49543
cmp r0,r1
bne ENSURE_NO
movw r0,#1536
movs r1,#0
bl 0x10164a44
mov r5,r0
cmp r5,#0
beq ENSURE_DONE
movw r1,#1536
bl 0x10170f2c
mov r0,r5
movw r1,#18240
movt r1,#49543
movs r2,#24
blx 0x10170f80
add r0,r5,#32
movw r1,#25100
movt r1,#4410
movw r2,#1008
blx 0x10170f80
addw r0,r5,#0x464
movw r1,#9436
movt r1,#4414
movs r2,#144
blx 0x10170f80
add r0,r5,#32
str r0,[r5,#12]
addw r0,r5,#0x464
str r0,[r5,#16]
movs r0,#36
strh r0,[r5,#20]
movw r0,#21554
movt r0,#18515
str r0,[r5,#24]
str.w r0,[r5,#0x500]
movw r0,#1536
str r0,[r5,#28]
movs r0,#2
str.w r0,[r5,#0x504]
str.w r6,[r5,#0x514]
str.w r7,[r5,#0x518]
str.w r8,[r5,#0x51c]
ldr r0,[r4,#36]
cmp r0,#0
bne ENSURE_FREE
ldr r0,[r4,#40]
movw r1,#18240
movt r1,#49543
cmp r0,r1
bne ENSURE_FREE
dmb sy
str r5,[r4,#40]
mov r0,r5
b ENSURE_DONE
ENSURE_REBIND:
// Old UI allocations remain pinned; no new callbacks can acquire them.
movs r0,#0
str.w r0,[r5,#0x508]
str.w r0,[r5,#0x50c]
str.w r0,[r5,#0x520]
str.w r0,[r5,#0x524]
str.w r0,[r5,#0x510]
str.w r6,[r5,#0x514]
str.w r7,[r5,#0x518]
str.w r8,[r5,#0x51c]
movs r0,#36
strh r0,[r5,#20]
dmb sy
mov r0,r5
b ENSURE_DONE
ENSURE_FREE:
mov r0,r5
bl 0x10164a56
ENSURE_NO:
movs r0,#0
ENSURE_DONE:
pop {r4-r8,pc}
GET_SOUND:
movw r3,#0x508
b GET
GET_SLOW:
movw r3,#0x50c
b GET
GET_GRID:
movw r3,#0x520
GET:
push {r3,lr}
bl ROOT
pop {r3,lr}
cmp r0,#0
beq ZERO
ldr r0,[r0,r3]
cmp r0,#0
beq ZERO
tst r0,#3
bne ZERO
ldr r1,[r0,#24]
cmp r3,#0x520
beq GET_GRID_ID
movw r2,#18767
movt r2,#19797
cmp r1,r2
bne ZERO
cmp r3,#0x508
ite eq
movweq r2,#6528
movwne r2,#1536
b GET_SIZE
GET_GRID_ID:
movw r2,#21809
movt r2,#18253
cmp r1,r2
bne ZERO
movw r2,#5120
GET_SIZE:
ldr r1,[r0,#28]
cmp r1,r2
bne ZERO
bx lr
REGISTER_SOUND:
movw r1,#0x508
movw r2,#6528
movw r3,#18767
movt r3,#19797
b.w 282369280
REGISTER_SLOW:
movw r1,#0x50c
movw r2,#1536
movw r3,#18767
movt r3,#19797
b.w 282369280
REGISTER_GRID:
movw r1,#0x520
movw r2,#5120
movw r3,#21809
movt r3,#18253
b.w 282369280

.section .text.register
REGISTER:
push {r4-r8,lr}
mov r4,r0
mov r6,r1
mov r7,r2
cmp r4,#0
beq REG_NO
tst r4,#3
bne REG_NO
ldr r0,[r4,#24]
cmp r0,r3
bne REG_NO
ldr r0,[r4,#28]
cmp r0,r7
bne REG_NO
bl 282265664
mov r5,r0
cmp r5,#0
beq REG_NO
ldr r0,[r5,r6]
cmp r0,r4
beq REG_YES
cmp r0,#0
bne REG_NO
movw r0,#31852
movt r0,#49539
ldr r0,[r0]
cmp r0,#0
bne REG_NO
str r4,[r5,r6]
// Recompute bitmap and all appended rows in a deterministic order.
movs r7,#36
movs r6,#0

ldr.w r8,[r5,#1288]
cmp r8,#0
beq AFTER_sound
orr r6,r6,#1
movw r0,#28
mul r0,r7,r0
add r0,r5
adds r0,#32
addw r1,r8,#1040
movs r2,#28
blx 0x10170f80
ldr.w r0,[r8,#1216]
addw r1,r5,#1124
str r0,[r1,r7,lsl #2]
adds r7,#1
AFTER_sound:

ldr.w r8,[r5,#1292]
cmp r8,#0
beq AFTER_slow
orr r6,r6,#2
movw r0,#28
mul r0,r7,r0
add r0,r5
adds r0,#32
addw r1,r8,#896
movs r2,#28
blx 0x10170f80
ldr.w r0,[r8,#924]
addw r1,r5,#1124
str r0,[r1,r7,lsl #2]
adds r7,#1
AFTER_slow:

ldr.w r8,[r5,#1312]
cmp r8,#0
beq AFTER_grid
orr r6,r6,#4
movw r0,#28
mul r0,r7,r0
add r0,r5
adds r0,#32
addw r1,r8,#1040
movs r2,#28
blx 0x10170f80
ldr.w r0,[r8,#1216]
addw r1,r5,#1124
str r0,[r1,r7,lsl #2]
adds r7,#1
AFTER_grid:

str.w r6,[r5,#0x510]
dmb sy
strh r7,[r5,#20]
REG_YES:
movs r0,#1
b REG_DONE
REG_NO:
movs r0,#0
REG_DONE:
pop {r4-r8,pc}

.section .text.routing
SLOW_RESOLVE:
push {r4,lr}
mov r4,r0
cmp r4,#6
bhs RESOLVE_NO
bl 0x10d32300
cmp r0,#0
beq RESOLVE_NO
ldr r1,[r0]
cmp r1,#1
bne RESOLVE_NO
ldr r1,[r0,#16]
cmp r1,#1
bne RESOLVE_NO
ldr r1,[r0,#8]
cmp r1,#0
beq RESOLVE_NO
movw r2,#8192
add r2,r1
ldr r0,[r2]
movw r3,#18771
movt r3,#12629
cmp r0,r3
bne RESOLVE_NO
ldr r0,[r2,#4]
movw r3,#22730
movt r3,#60681
cmp r0,r3
bne RESOLVE_NO
adds r2,#16
ldr r0,[r2,r4,lsl #2]
cmp r0,#8192
blo RESOLVE_NO
movw r2,#12286
cmp r0,r2
bhi RESOLVE_NO
tst r0,#1
bne RESOLVE_NO
add r0,r1
orr r0,r0,#1
pop {r4,pc}
RESOLVE_NO:
movs r0,#0
pop {r4,pc}
SLOW_BOOT:
push {r4,lr}
bl 0x1002dab4
cmp r0,#0
beq SLOW_BOOT_DONE
bl 0x1002e034
cmp r0,#0
beq SLOW_BOOT_DONE
bl 0x10d32300
mov r4,r0
cmp r4,#0
beq SLOW_BOOT_DONE
ldr r0,[r4]
cmp r0,#1
beq SLOW_BOOT_READY
ldr r0,[r4,#28]
cmp r0,#0
bne SLOW_BOOT_MISSING
mov r0,r4
movw r1,#63192
movt r1,#4098
bl 0x10d32500
SLOW_BOOT_READY:
movs r0,#5
bl SLOW_RESOLVE
cmp r0,#0
beq SLOW_BOOT_DONE
blx r0
b SLOW_BOOT_DONE
SLOW_BOOT_MISSING:
// Loader failure is sticky this boot. 2 is terminal absent, 0 is retry.
movs r0,#2
SLOW_BOOT_DONE:
pop {r4,pc}
AUTO_CALLBACK:
push {r4-r10,lr}
mov r6,r4
tst r0,#1
beq AUTO_DONE
ldr r0,[r6,#56]
cmp r0,#0
bne AUTO_DONE
movs r0,#1
str r0,[r6,#56]
movw r0,#5000
bl 0x10170cca
cmp r0,#0
bne AUTO_SLEEP_FAILED
movs r5,#32
AUTO_RETRY:
bl 0x1002de50
cmp r0,#0
beq AUTO_WAIT
mov r7,r0
bl SLOW_BOOT
mov r8,r0
movw r12,#3929
movt r12,#4307
blx r12
mov r9,r0
mov r0,r7
bl 0x1002e0e0
cmp r0,#1
bne AUTO_SOUND_UNREADY
mov r0,r7
bl 0x1002e6bc
cmp r0,#1
bne AUTO_WAIT
b AUTO_COMBINE
AUTO_SOUND_UNREADY:
// Distinguish sticky file/identity failure from not-yet-ready context.
bl 0x1002dab4
cmp r0,#0
beq AUTO_WAIT
ldr.w r0,[r0,#244]
cmp r0,#0
beq AUTO_WAIT
ldr r0,[r0,#28]
cmp r0,#1
bne AUTO_WAIT
AUTO_COMBINE:
cmp r9,#0
beq AUTO_WAIT
cmp r8,#0
beq AUTO_WAIT
movs r0,#2
str r0,[r7,#188]
str r0,[r6,#56]
b AUTO_DONE
AUTO_WAIT:
movs r0,#250
bl 0x10170cca
cmp r0,#0
bne AUTO_SLEEP_FAILED
subs r5,#1
bne AUTO_RETRY
movs r0,#3
str r0,[r6,#56]
b AUTO_DONE
AUTO_SLEEP_FAILED:
movs r0,#4
str r0,[r6,#56]
AUTO_DONE:
pop {r4-r10,pc}
SOUND_UI:
// Use the existing read-only router with UI_INIT's export index.
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#12
b.w 0x1002e13c
GETNODE:
cmp r0,#2
bne NODE_STOCK
movw r2,#0x19b
cmp r1,r2
beq NODE_ROOT
movw r2,#0x3b3
cmp r1,r2
beq NODE_SLOW
movw r2,#948
subs r2,r1,r2
cmp r2,#2
bls GRID_NODE
b.w 0x1002e590
NODE_ROOT:
push {r0-r3,r4,lr}
bl SOUND_UI
movs r0,#0
bl SLOW_RESOLVE
cmp r0,#0
beq NODE_ROOT_DONE
blx r0
NODE_ROOT_DONE:
bl GRID_UI
pop {r0-r3,r4,lr}
b NODE_STOCK
NODE_SLOW:
push {r4,lr}
movs r0,#1
bl SLOW_RESOLVE
cmp r0,#0
beq NODE_SLOW_DONE
blx r0
NODE_SLOW_DONE:
pop {r4,pc}
NODE_STOCK:
cmp r0,#7
mov r2,r0
b.w 0x103ff946
NAV:
push {r1,r2}
cmp r5,#0
beq NAV_STOCK
ldrh r1,[r5]
cmp r1,#2
bne NAV_STOCK
movw r2,#0x3b3
cmp r4,r2
beq NAV_PRIVATE
movw r2,#948
subs r1,r4,r2
cmp r1,#2
bhi NAV_SOUND
NAV_PRIVATE:
pop {r1,r2}
cmp r4,r0
b.w 0x10405308
NAV_SOUND:
movw r2,#0x3b1
subs r1,r4,r2
cmp r1,#1
bhi NAV_STOCK
pop {r1,r2}
b.w 0x1002e5a4
NAV_STOCK:
pop {r1,r2}
cmp r4,r0
bhs NAV_LOW
b.w 0x10405308
NAV_LOW:
b.w 0x104052c6
TEXT:
push {r0,r1,r4,lr}
ldr r1,[r0,#8]
movw r2,#0xf120
subs r1,r2
cmp r1,#2
bhi TEXT_SOUND
movs r0,#2
bl SLOW_RESOLVE
mov r12,r0
pop {r0,r1,r4,lr}
cmp r12,#0
beq TEXT_STOCK
bx r12
TEXT_SOUND:
ldr r1,[r0,#8]
movw r2,#61760
subs r1,r2
cmp r1,#19
bls TEXT_GRID
pop {r0,r1,r4,lr}
b.w 0x1002e5b8
TEXT_GRID:
pop {r0,r1,r4,lr}
b GRID_TEXT
TEXT_STOCK:
b.w 0x10489f56
GRID_UI:
push {r4,lr}
movs r0,#0
movw r12,#59705
movt r12,#4098
blx r12
cmp r0,#0
beq GRID_UI_DONE
blx r0
GRID_UI_DONE:
pop {r4,pc}
GRID_NODE:
push {r0-r3,r4,lr}
movs r0,#1
movw r12,#59705
movt r12,#4098
blx r12
mov r12,r0
pop {r0-r3,r4,lr}
cmp r12,#0
bne GRID_NODE_CALL
movs r0,#0
bx lr
GRID_NODE_CALL:
bx r12
GRID_TEXT:
push {r0-r3,r4,lr}
movs r0,#2
movw r12,#59705
movt r12,#4098
blx r12
mov r12,r0
pop {r0-r3,r4,lr}
cmp r12,#0
beq TEXT_STOCK
bx r12
