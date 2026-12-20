.section .text.context
movw r0, #0x8798
movt r0, #0xc1f8
ldr r0, [r0]
movw r1, #0
movt r1, #0xc970
cmp r0, r1
blo.w absent
movw r1, #0x3c80
movt r1, #0xcc35
cmp r0, r1
bhi.w absent
tst r0, #63
bne.w absent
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
absent:
movs r0, #0
bx lr

.section .text.decoder
push {r4-r11, lr}
sub sp, #4
mov r4, r0
mov r5, r1
mov r6, r2
cmp r4, #0
beq.w reject
cmp r5, #0
beq.w reject
orr r0, r4, r5
tst r0, #1
bne.w reject
cmp r6, #1
blo.w reject
movw r0, #0
movt r0, #1
cmp r6, r0
bhi.w reject
lsls r0, r6, #1
cmp r3, r0
blo.w reject
str r0, [sp]
adds r10, r5, r0
bcs reject
lsrs r1, r6, #1
adds r1, #4
adds r9, r4, r1
bcs reject
cmp r5, r9
bhs.w disjoint
cmp r4, r10
blo.w reject
disjoint:
ldrb r8, [r4, #2]
cmp r8, #88
bhi.w reject
ldrb r0, [r4, #3]
cmp r0, #0
bne.w reject
ldrsh r7, [r4]
strh r7, [r5], #2
adds r4, #4
subs r6, #1
beq.w done
adr r9, steps
adr r10, indices
movs r11, #0
decode:
ldrb r0, [r4]
cmp r11, #0
beq.w low_nibble
lsrs r0, #4
adds r4, #1
low_nibble:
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
bne.w decode
done:
ldr r0, [sp]
b finish
reject:
movs r0, #0
finish:
add sp, #4
pop {r4-r11, pc}
.balign 4
steps:
.short 7,8,9,10,11,12,13,14,16,17,19,21,23,25,28,31,34,37,41,45,50,55,60,66,73,80,88,97,107,118,130,143,157,173,190,209,230,253,279,307,337,371,408,449,494,544,598,658,724,796,876,963,1060,1166,1282,1411,1552,1707,1878,2066,2272,2499,2749,3024,3327,3660,4026,4428,4871,5358,5894,6484,7132,7845,8630,9493,10442,11487,12635,13899,15289,16818,18500,20350,22385,24623,27086,29794,32767
indices:
.byte 255,255,255,255,2,4,6,8,255,255,255,255,2,4,6,8

.section .text.expand
push.w {r4-r11, r12, lr}
cmp r0, #0
beq.w invalid
cmp r1, #0
beq.w invalid
orr.w r12, r0, r1
tst.w r12, #1
bne.w invalid
cmp r2, #0
beq.w invalid
mov.w r12, #65536
cmp r2, r12
bhi.w invalid
add.w r11, r2, r2, lsl #1
lsl.w r11, r11, #3
cmp r3, r11
blo.w invalid
adds.w r3, r1, r11
bcs invalid
adds.w r12, r0, r2, lsl #1
bcs invalid
cmp r0, r3
bhs.w valid
cmp r1, r12
blo.w invalid
valid:
mov r4, r0
mov r5, r1
mov r6, r2
movw r10, #0xaaab
movt r10, #0xaaaa
sample:
ldrsh.w r7, [r4]
mov r8, r7
cmp r6, #1
beq.w last_sample
ldrsh.w r8, [r4, #2]
last_sample:
sub.w r12, r8, r7
movs r9, #0
phase:
mul r0, r12, r9
add.w r1, r7, r7, lsl #1
add.w r0, r0, r1, lsl #1

asrs r1, r0, #31
eors r0, r1
subs r0, r0, r1
umull r2, r3, r0, r10
lsrs r0, r3, #2
eors r0, r1
subs r0, r0, r1
strh r0, [r5], #2
strh r0, [r5], #2
adds r9, #1
cmp r9, #6
bne.w phase
adds r4, #2
subs r6, #1
bne.w sample
mov r0, r11
pop.w {r4-r11, r12, pc}
invalid:
movs r0, #0
pop.w {r4-r11, r12, pc}

.section .text.auto_arm
push {r4-r8,lr}
bl 268622516
mov r4,r0
cbnz r4,CB_LOCAL_0
b.w done
CB_LOCAL_0:
ldr r0,[r4,#32]
cmp r0,#1
bne.w done
ldr r0,[r4,#184]
cbz r0,CB_LOCAL_1
b.w done
CB_LOCAL_1:
movs r0,#1
str r0,[r4,#184]
dmb sy
movs r0,#96
movs r1,#0
bl 0x10164a44
mov r5,r0
cbnz r5,CB_LOCAL_2
b.w failed
CB_LOCAL_2:
movs r1,#96
bl 0x10170f2c
add r0,r5,#64
movw r1,#0xe314
movt r1,#0xc18f
movs r2,#28
movw r3,#0x0f80
movt r3,#0x1017
blx r3
add r0,r5,#80
movw r1,#59420
movt r1,#4098
movs r2,#8
movw r3,#0x0f80
movt r3,#0x1017
blx r3
str r5,[r4,#184]
dmb sy
bl 268623380
b done
failed:
movs r0,#3
str r0,[r4,#188]
done:
pop {r4-r8,pc}

.section .text.auto_create
push {r6,lr}
mov r0,r5
add r1,r5,#64
movw r2,#57277
movt r2,#4098
movs r3,#1
bl 268623520
cmp r0,#1
bne.w failed
movs r0,#1
str r0,[r4,#188]
dmb sy
mov r0,r5
movs r1,#1
bl 0x10170d38
cmp r0,#0
beq.w done
failed:
movs r0,#3
str r0,[r4,#188]
done:
pop {r6,pc}

.section .text.auto_check
push {r4,lr}
bl 268622516
mov r4,r0
cbnz r4,CB_LOCAL_0
b.w no
CB_LOCAL_0:
ldr r0,[r4,#32]
cmp r0,#1
bne.w no
ldr r0,[r4,#184]
cmp r0,r6
bne.w no
ldr r0,[r4,#188]
cmp r0,#1
bne.w no
movw r0,#59416
movt r0,#4098
bl 0x1026677e
cmp r0,#1
bhi.w no
bl 0x10266750
cmp r0,#0
bne.w no
mov r0,r4
pop {r4,pc}
no:
movs r0,#0
pop {r4,pc}

.section .text.task_init
push {r4-r8,lr}
mov r4,r0
mov r5,r1
mov r6,r2
mov r8,r3
ldr r0,[r4,#52]
cmp r0,#2
beq.w ready
cmp r0,#0
bne.w failure_return
cmp r8,#0
beq.w mark_failed
movs r0,#1
str r0,[r4,#52]
add r0,r4,#32
add r1,r5,#16
bl 0x10171008
ldr r0,[r4,#32]
cmp r0,#0
ble.w mark_failed
str r6,[r4,#44]
str r8,[r4,#48]
mov r0,r4
movw r1,#0x0ced
movt r1,#0x1017
mov r2,r5
bl 0x10170bf6
mov r7,r0
ldr r0,[r4]
cmp r0,#0
ble.w delete_event
cmp r7,#0
bne.w delete_task
mov r0,r4
bl 0x10170d32
cmp r0,#0
bne.w delete_task
dsb sy
movs r0,#2
str r0,[r4,#52]
dmb sy
ready:
movs r0,#1
pop {r4-r8,pc}
delete_task:
ldr r0,[r4]
movw r3,#0x6048
movt r3,#0x1003
blx r3
cmp r0,#0
bne.w mark_failed
movs r0,#0
str r0,[r4]
delete_event:
ldr r0,[r4,#32]
movw r3,#0x2f20
movt r3,#0x1005
blx r3
cmp r0,#0
bne.w mark_failed
movs r0,#0
str r0,[r4,#32]
mark_failed:
movs r0,#3
str r0,[r4,#52]
dmb sy
failure_return:
movs r0,#0
pop {r4-r8,pc}

.section .text.shutter
mov r1, sp
movw r0, #4
movt r0, #0x0419
blx r2
push {r0-r3, r12, lr}
mrs r3, apsr
push {r3, r4}
bl 268625256
pop {r3, r4}
msr apsr_nzcvq, r3
pop {r0-r3, r12, lr}
b.w 0x100725b8

.section .text.audio_return
strd r3,r2,[r1,#8]
push {r0-r3,r12,lr}
mrs r4,apsr
push {r4,r5}
bl 268623240
pop {r4,r5}
msr apsr_nzcvqg,r4
pop {r0-r3,r12,lr}
pop {r4,pc}

.section .text.storage_return
str r0,[r1]
push {r0-r3,r12,lr}
mrs r4,apsr
push {r4,r5}
nop.w
pop {r4,r5}
msr apsr_nzcvqg,r4
pop {r0-r3,r12,lr}
pop {r4,pc}

.section .text.controller
push {r4-r6,lr}
mov r4,r0
bl 268622516
cmp r0,#0
beq.w absent
cmp r0,r4
bne.w absent
ldr r5,[r4,#244]
cmp r5,#0
beq.w allocate
tst r5,#3
bne.w absent
ldr r0,[r4,#248]
movw r1,#0x5353
movt r1,#0x5242
cmp r0,r1
bne.w absent
ldr r0,[r5,#36]
cmp r0,r1
bne.w absent
ldr r0,[r5,#32]
cmp r0,r4
bne.w absent
mov r0,r5
b done
allocate:
movs r0,#40
movs r1,#0
bl 0x10164a44
mov r5,r0
cmp r0,#0
beq.w absent
tst r0,#3
bne.w release
bl 268622516
cmp r0,r4
bne.w release
cmp r0,#0
beq.w release

mov r0,r5
movs r1,#0
movs r2,#10
clear:
str r1,[r0],#4
subs r2,#1
bne.w clear
str r4,[r5,#32]
movw r1,#0x5353
movt r1,#0x5242
str r1,[r5,#36]
str r1,[r4,#248]
dmb sy
str r5,[r4,#244]
mov r0,r5
b done
release:
mov r0,r5
bl 0x10164a56
absent:
movs r0,#0
done:
pop {r4-r6,pc}

.section .text.ensure
push {r4-r6,lr}
mov r4,r0
bl 268623924
mov r5,r0
cbnz r0,CB_LOCAL_0
b.w failed
CB_LOCAL_0:
ldr r0,[r5]
cmp r0,#1
beq.w ready
ldr r0,[r5,#28]
cmp r0,#0
bne.w failed
mov r0,r5
adr.w r1,SHCORE_PATH
bl 268624332
bl 268622516
cmp r0,r4
bne.w failed
cbnz r0,CB_LOCAL_1
b.w failed
CB_LOCAL_1:
ldr r0,[r5]
cmp r0,#1
bne.w failed
ready:
movs r0,#1
pop {r4-r6,pc}
failed:
movs r0,#0
pop {r4-r6,pc}
.balign 4
SHCORE_PATH:
.byte 65,58,92,83,72,67,79,82,69,46,66,73,78,0
.balign 4

.section .text.router
bl 268622516
cbnz r0,CB_LOCAL_0
b.w fallback
CB_LOCAL_0:
ldr r1,[r0,#248]
movw r2,#0x5353
movt r2,#0x5242
cmp r1,r2
bne.w fallback
ldr r1,[r0,#244]
cbnz r1,CB_LOCAL_1
b.w fallback
CB_LOCAL_1:
tst r1,#3
bne.w fallback
ldr r2,[r1,#32]
cmp r2,r0
bne.w fallback
ldr r2,[r1]
dmb sy
cmp r2,#1
bne.w fallback
ldr r0,[r1,#8]
cbnz r0,CB_LOCAL_2
b.w fallback
CB_LOCAL_2:
ldr r1,[r0,#4]
movw r2,#0x5353
movt r2,#0x5343
cmp r1,r2
bne.w fallback
ldr r1,[r0,#8]
cmp r4,r1
bhs.w fallback
add r1,r0,#16
ldr r12,[r1,r4,lsl #2]
add r12,r0
orr r12,r12,#1
b selected
fallback:
movw r0,#59088
movt r0,#4098
ldr r12,[r0,r4,lsl #2]
selected:
str r12,[sp,#24]
pop {r1,r4}
msr apsr_nzcvqg,r1
pop {r0-r3,r12,lr}
bx r12

.section .text.loader
push.w {r4-r11,lr}
sub sp,#60
mov r4,r0
mov r5,r1
movs r7,#0
mov.w r6,#-1
cmp r4,#0
beq.w unavailable
tst r4,#3
bne.w unavailable
ldr r0,[r4,#16]
cmp r0,#0
bne.w busy
ldr r0,[r4,#20]
cmp r0,#0
bne.w busy
ldr r0,[r4]
cmp r0,#0
bne.w unavailable
ldr r11,[r4,#24]
movs r0,#1
str r0,[r4,#20]
mov r0,r5
movs r1,#0
movs r2,#32
bl 0x1027db32
cmp r0,#0
bmi.w failed
mov r6,r0
mov r0,r6
movs r1,#0
movs r2,#2
add r3,sp,#32
mov.w r12,#-1
str r12,[r3]
bl 0x1027dc06
cmp r0,#1
bne.w failed
ldr r0,[sp,#32]
cmp r0,#34
blo.w failed
movw r1,#16416
cmp r0,r1
bhi.w failed
str r0,[sp,#36]
mov r0,r6
movs r1,#0
movs r2,#0
add r3,sp,#32
mov.w r12,#-1
str r12,[r3]
bl 0x1027dc06
cmp r0,#1
bne.w failed
ldr r0,[sp,#32]
cmp r0,#0
bne.w failed
mov r0,r6
mov r1,sp
movs r2,#32
add r3,sp,#32
mov.w r12,#-1
str r12,[r3]
bl 0x1027dba8
cmp r0,#0
bmi.w failed
ldr r0,[sp,#32]
cmp r0,#32
bne.w failed
ldr r0,[sp]
movw r1,#0x365a
movt r1,#0x4352
cmp r0,r1
bne.w failed
ldr r0,[sp,#4]
cmp r0,#2
bne.w failed
ldr r0,[sp,#8]
movw r1,#0x0600
movt r1,#0x0380
cmp r0,r1
bne.w failed
ldr r10,[sp,#12]
cmp r10,#0
bne.w failed
tst r10,#3
bne.w failed
ldr r9,[sp,#16]
movw r0,#342
cmp r9,r0
blo.w failed
movw r1,#16384
cmp r9,r1
bhi.w failed
tst r9,#1
bne.w failed
sub r0,r9,#2
cmp r10,r0
bhi.w failed
add r0,r9,#32
ldr r1,[sp,#36]
cmp r0,r1
bne.w failed
ldr r0,[sp,#20]
lsrs r1,r0,#16
bne.w failed
str r0,[sp,#40]
movs r0,#0
str r0,[sp,#20]
ldr r0,[sp,#24]
cmp r0,#0
bne.w failed
ldr r0,[sp,#28]
cmp r0,#0
bne.w failed
add r0,r9,#127
movs r1,#0
bl 0x10164a44
cmp r0,#0
beq.w failed
mov r7,r0
add r8,r7,#63
bic r8,r8,#63
mov r0,r6
mov r1,r8
mov r2,r9
add r3,sp,#32
mov.w r12,#-1
str r12,[r3]
bl 0x1027dba8
cmp r0,#0
bmi.w failed
ldr r0,[sp,#32]
mov r1,r9
cmp r0,r1
bne.w failed
mov r0,r6
bl 0x1027db5c
mov.w r6,#-1
cmp r0,#0
bmi.w failed
mov r0,sp
movs r1,#32
movs r2,#0
bl 268625048
mov r2,r0
mov r0,r8
mov r1,r9
bl 268625048
ldr r1,[sp,#40]
cmp r0,r1
bne.w failed

ldr r0,[r8,#4]
movw r1,#0x5353
movt r1,#0x5343
cmp r0,r1
bne.w failed
ldr r0,[r8,#8]
cmp r0,#81
bne.w failed
ldr r0,[r8,#12]
movw r1,#41977
movt r1,#11138
cmp r0,r1
bne.w failed
add r1,r8,#16
sub r2,r9,#2
movs r3,#81
api_check:
ldr r0,[r1],#4
movw r12,#340
cmp r0,r12
blo.w failed
tst r0,#1
bne.w failed
cmp r0,r2
bhi.w failed
subs r3,#1
bne.w api_check

add r0,r9,#63
bic r0,r0,#63
str r0,[sp,#44]
mov r1,r0
mov r0,r8
movw r12,#0x98b0
movt r12,#0x1003
blx r12
dsb sy
mov r0,r8
ldr r1,[sp,#44]
movw r12,#0x9890
movt r12,#0x1003
blx r12
dsb sy
isb sy
bl 268622516
cbnz r0,CB_LOCAL_0
b.w failed
CB_LOCAL_0:
ldr r1,[r4,#32]
cmp r0,r1
bne.w failed
ldr r1,[r0,#244]
cmp r1,r4
bne.w failed
ldr r0,[r4,#24]
cmp r0,r11
bne.w failed
ldr r0,[r4,#16]
cmp r0,#0
bne.w failed
str r7,[r4,#12]
str r8,[r4,#8]
add r0,r8,r10
orr r0,r0,#1
str r0,[r4,#4]
movs r0,#1
str r0,[r4,#16]
movs r0,#0
str r0,[r4,#20]
str r0,[r4,#28]
dmb sy
movs r0,#1
str r0,[r4]
b returned
failed:
cmp r6,#0
bmi.w free_failed
mov r0,r6
bl 0x1027db5c
mov.w r6,#-1
free_failed:
cmp r7,#0
beq.w marked_failed
mov r0,r7
bl 0x10164a56
marked_failed:
movs r0,#0
str r0,[r4,#20]
movs r1,#1
str r1,[r4,#28]
b returned
busy:
movs r0,#2
b returned
unavailable:
movs r0,#0
returned:
add sp,#60
pop.w {r4-r11,pc}

.section .text.crc
push {r4,lr}
movw r4,#0x1021
next:
cmp r1,#0
beq.w done
ldrb r3,[r0],#1
eor r2,r2,r3,lsl #8
movs r3,#8
bit_loop:
lsls r2,r2,#1
tst r2,#0x10000
it ne
eorne r2,r2,r4
uxth r2,r2
subs r3,#1
bne.w bit_loop
subs r1,#1
b next
done:
mov r0,r2
pop {r4,pc}

.section .text.reset
push {r0-r3,r12,lr}
mrs r3,apsr
push {r3,r4}
bl 268622516
cbnz r0,CB_LOCAL_0
b.w reset_replay
CB_LOCAL_0:
movw r1,#0x4558
movt r1,#0x4d53
str r1,[r0]
ldr r1,[r0,#248]
movw r2,#0x5353
movt r2,#0x5242
cmp r1,r2
bne.w reset_replay
ldr r1,[r0,#244]
cbnz r1,CB_LOCAL_1
b.w reset_replay
CB_LOCAL_1:
ldr r2,[r1,#24]
adds r2,#1
str r2,[r1,#24]
dmb sy
reset_replay:
pop {r3,r4}
msr apsr_nzcvqg,r3
pop {r0-r3,r12,lr}
str r0,[r1]
pop.w {r4,lr}
b.w 0x101e59bc

.section .text.fallback_getnode
cmp r0,#7
mov r2,r0
b.w 0x103ff946

.section .text.fallback_nav
cmp r4,r0
bhs.w nav_low
b.w 0x10405308
nav_low:
b.w 0x104052c6

.section .text.fallback_text
b.w 0x10489f56

.section .text.fallback_preempt
cmp r0,#4
beq.w pre_allow
cmp r0,#5
beq.w pre_allow
b.w 0x1006b1ce
pre_allow:
b.w 0x1006b1b4

.section .text.fallback_dispatch
b.w 268876486

.section .text.fallback_busy
movs r0,#0
bx lr

.section .text.fallback_completion
b.w 268877154

.section .text.fallback_menu_wrapper
push {r4-r8,lr}
b.w 0x104cc0f2

.section .text.fallback_zero
movs r0,#0
bx lr

.section .text.stub_producer
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#50
b.w 268624188

.section .text.stub_preempt
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#62
b.w 268624188

.section .text.stub_getnode
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#15
b.w 268624188

.section .text.stub_nav
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#16
b.w 268624188

.section .text.stub_text
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#14
b.w 268624188

.section .text.stub_dispatch
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#19
b.w 268624188

.section .text.stub_busy
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#20
b.w 268624188

.section .text.stub_completion
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#61
b.w 268624188

.section .text.stub_menu_wrapper
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#69
b.w 268624188

.section .text.stub_select
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#63
b.w 268624188

.section .text.stub_ready
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#18
b.w 268624188

.section .text.stub_on
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#65
b.w 268624188

.section .text.stub_off
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#66
b.w 268624188

.section .text.stub_reload_action
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#80
b.w 268624188

.section .text.stub_choose
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#2
b.w 268624188

.section .text.stub_sound_select
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#4
b.w 268624188

.section .text.stub_preview
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#3
b.w 268624188

.section .text.stub_cfg_auto_request
push {r0-r3,r12,lr}
mrs r1,apsr
push {r1,r4}
movw r4,#40
b.w 268624188

.section .text.numbered_init_helper
str r0,[r9]
movs r0,#1
str r0,[r9,#192]
str r0,[r9,#196]
add r0,r9,#148
bx lr

.section .text.init_1
push {r4-r10, lr}
sub sp,#8
movs r1,#0
str r1,[sp]
mov r4, r0
movw r0, #0x8e4c
movt r0, #0xc29a
bl 0x10170df0
movw r7, #0xd938
movt r7, #0xc18f
ldr r5, [r7]


movw r0, #0x8798
movt r0, #0xc1f8
ldr r10, [r0]
movw r0, #0
movt r0, #0xc970
cmp r10, r0
blo.w fresh
movw r0, #0x3c80
movt r0, #0xcc35
cmp r10, r0
bhi.w fresh
tst r10, #63
bne.w fresh

movw r0,#0x5500
movt r0,#7
add r0,r0,r10
ldr r1,[r0]
movw r2,#0x454f
movt r2,#0x4d53
cmp r1,r2
beq.w cache_tag
movw r2,#0x4558
movt r2,#0x4d53
cmp r1,r2
bne.w cache_done
cache_tag:
ldr r1,[r0,#248]
movw r2,#0x5353
movt r2,#0x5242
cmp r1,r2
bne.w cache_done
ldr r1,[r0,#244]
cbnz r1,CB_LOCAL_0
b.w cache_done
CB_LOCAL_0:
tst r1,#3
bne.w cache_done
ldr r3,[r1,#36]
cmp r3,r2
bne.w cache_done
ldr r3,[r1,#32]
cmp r3,r0
bne.w cache_done
str r1,[sp]
cache_done:

movw r0, #0xc380
movt r0, #10
add r0, r0, r10
cmp r0, r5
bhi.w fresh
movw r0, #0x5500
movt r0, #7
add r0, r0, r10
ldr r0, [r0]
movw r1, #0x454f
movt r1, #0x4d53
cmp r0, r1
bne.w fresh
mov r5, r10
movs r8, #0
b unlock
fresh:
adds r6, r4, #63
bic r6, r6, #63
movs r8, #0
movw r0, #0x54e0
movt r0, #7
cmp r4, r0
bne.w reserve
movw r0, #0
movt r0, #0xc970
cmp r5, r0
blo.w reserve
movw r0, #0x3c80
movt r0, #0xcc35
cmp r5, r0
bhi.w reserve
tst r5, #63
bne.w reserve
movw r6, #0xc380
movt r6, #10
movs r8, #1
reserve:
add r0, r5, r6
str r0, [r7]
unlock:
movw r0, #0x8e4c
movt r0, #0xc29a
bl 0x10170dea
cmp r8, #0
beq.w returned
movw r9, #0x5500
movt r9, #7
add r9, r9, r5
mov r0, r9
movs r1, #0
movs r2, #64
clear:
str r1, [r0], #4
subs r2, #1
bne.w clear
movw r0, #0x454f
movt r0, #0x4d53
str r0, [r9]

add r0, r9, #148
movs r1, #0
bl 0x101ebde6
ldr r0, [r9, #148]
cmp r0, #0
ble returned
add r10, r9, #256
str r10, [r9, #16]
movw r0, #0x2a00
movt r0, #3
str r0, [r9, #20]
str r10, [r9, #24]
str r0, [r9, #28]

add r10, r10, r0
movw r0, #59904
movt r0, #4098
mov r1, r10
movw r2, #2800
movw r3, #17280
bl 268621956
movw r1, #5600
cmp r0, r1
bne.w returned
mov r0, r10
ldr r1, [r9, #16]
movw r2, #2800
movw r3,#0x0680
movt r3,#1
str r3,[r9,#20]
str r3,[r9,#28]
bl 268621956
ldr r1, [r9, #20]
cmp r0, r1
bne.w returned
ldr r0, [r9, #16]
ldr r1, [r9, #20]
bl 0x101ebd3c
dsb sy

ldr r0,[sp]
cbnz r0,CB_LOCAL_1
b.w cache_rebound
CB_LOCAL_1:
str r9,[r0,#32]
ldr r1,[r0,#24]
adds r1,#1
str r1,[r0,#24]
movw r1,#0x5353
movt r1,#0x5242
str r1,[r9,#248]
dmb sy
str r0,[r9,#244]
cache_rebound:

movs r0, #1
dmb sy
str r0, [r9, #32]
dmb sy
returned:
mov r0, r5
add sp,#8
pop {r4-r10, pc}

.section .text.init_2
bl 268625956
nop.w

.section .text.touch_guard
push {r0-r5,r12,lr}
mrs r5,apsr
sub sp,#64
bl 0x10408e7c
mov r4,r0
bl 0x1002f800
cmp r0,#1
bne.w stock
ldrh r0,[r4,#2]
movw r1,#0x3b2
cmp r0,r1
beq.w blocked
ldr r0,[r4,#36]
movs r1,#1
movs r2,#4
bl 0x103ffb8e
cbnz r0,CB_LOCAL_0
b.w stock
CB_LOCAL_0:
mov r4,r0
ldr r0,[sp,#64]
mov r1,sp
movs r2,#15
copy_event:
ldr r3,[r0],#4
str r3,[r1],#4
subs r2,#1
bne.w copy_event
mov r0,sp
bl 0x1033570a
ldrh r0,[sp,#0x12]
ldrh r1,[r4,#0x98]
cmp r0,r1
blo.w stock
ldrh r1,[r4,#0x9c]
cmp r0,r1
bhs.w stock
ldrh r0,[sp,#0x14]
ldrh r1,[r4,#0x9a]
cmp r0,r1
blo.w stock
ldrh r1,[r4,#0x9e]
cmp r0,r1
bhs.w stock
blocked:
add sp,#64
pop {r0-r5,r12,lr}
movs r0,#0
bx lr
stock:
add sp,#64
msr apsr_nzcvqg,r5
pop {r0-r5,r12,lr}
push.w {r4,r5,r6,r7,r8,r9,r10,r11,lr}
b.w 273686760

.section .text.touch_0
push {r1,r2}
ldrb r1,[r5]
cmp r1,#2
bne stock
ldrh r1,[r5,#2]
movw r2,#0x3b1
subs r1,r2
cmp r1,#1
bhi stock
ldr r0,[r5,#40]
ldrh r0,[r0]
orr r0,r0,#0x100
b done
stock:
ldr r0,[r5,#40]
ldrh r0,[r0]
done:
pop {r1,r2}
b.w 273687234

.section .text.touch_1
push {r1,r2}
ldrb r1,[r5]
cmp r1,#2
bne stock
ldrh r1,[r5,#2]
movw r2,#0x3b1
subs r1,r2
cmp r1,#1
bhi stock
ldr r0,[r5,#40]
ldrh r0,[r0]
orr r0,r0,#0x100
b done
stock:
ldr r0,[r5,#40]
ldrh r0,[r0]
done:
pop {r1,r2}
b.w 272658690

.section .text.auto_callback
push {r4-r8,lr}
mov r6,r4
tst r0,#1
beq.w done
ldr r0,[r6,#56]
cbz r0,CB_LOCAL_0
b.w done
CB_LOCAL_0:
movs r0,#1
str r0,[r6,#56]
movw r0,#5000
bl 0x10170cca
cmp r0,#0
bne.w sleep_failed
movs r5,#32
retry:
bl 268623440
cbnz r0,CB_LOCAL_1
b.w wait
CB_LOCAL_1:
mov r7,r0
bl 268624096
cmp r0,#1
bne.w wait
mov r0,r7
bl 268625596
cmp r0,#1
bne.w wait
movs r0,#2
str r0,[r7,#188]
str r0,[r6,#56]
b done
wait:
movs r0,#250
bl 0x10170cca
cmp r0,#0
bne.w sleep_failed
subs r5,#1
bne.w retry

movs r0,#3
str r0,[r6,#56]
b done
sleep_failed:
movs r0,#4
str r0,[r6,#56]
done:
pop {r4-r8,pc}
