.section .text.transport_0x10d49ea0
push.w {r0-r12,lr}
mrs r4,apsr
movw r2,#0x95e8
subs r2,r1,r2
cmp r2,#2
bhi native
movs r3,#28
mul r2,r2,r3
movw r0, #9280
movt r0, #4307
add r0,r2
str r0,[sp]
msr apsr_nzcvqg,r4
pop.w {r0-r12,lr}
bx lr
native:
msr apsr_nzcvqg,r4
pop.w {r0-r12,lr}
movs r2,#0
b.w 0x102e9d0c

.section .text.transport_0x10d49ee0
movs r3,#0
b.n common
movs r3,#1
nop
common:
push {r4-r6,lr}
mov r4,r1
mov r5,r3
movw r12, #9377
movt r12, #4307
blx r12
cbz r0,no_core
ldr r2,[r0]
cmp r2,#1
bne no_core
ldr r6,[r0,#8]
cbz r6,no_core
ldr r2,[r6,#4]
movw r3, #21331
movt r3, #21315
cmp r2,r3
bne no_core
movw r2, #24568
movt r2, #0
ldr r2,[r6,r2]
movw r3, #10006
movt r3, #13056
cmp r2,r3
bne no_core
mov r0,r4
mov r1,r6
cmp r5,#0
bne execute
movw r12, #8193
movt r12, #0
b.n call
execute:
movw r12, #8197
movt r12, #0
call:
add r12,r6
blx r12
pop {r4-r6,pc}
no_core:
sub sp,#8
movs r2,#0
str r2,[sp]
mov r3,r2
mov r0,r4
movw r1,#0x2005
movw r12, #8895
movt r12, #4160
blx r12
add sp,#8
movs r0,#0
pop {r4-r6,pc}
