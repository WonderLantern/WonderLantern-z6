.section .text.control

push {r4-r8,lr}
sub sp,#24
mov r4,r0
adr.w r5,#3272609536
ldr r6,[r5]
cmp r6,#0
bne.w turn_off

adr.w r1,#3272606976
subw r0,r4,#0x7e0
movw r2,#488
copy:
ldr r3,[r1],#4
str r3,[r0],#4
subs r2,#1
bne.w copy
subw r0,r4,#0x7e0
movw r1,#1984
movw r12,#39088
movt r12,#4099
blx r12
dsb sy
movs r6,#1
b publish
turn_off:
movw r0,#0x204
movw r12,#48831
movt r12,#4117
blx r12
sxth r0,r0
bl 3272606464
cmp r0,#0
beq.w disabled

movw r0,#0x20d
str r0,[sp]
movw r0,#0x204
str r0,[sp,#4]
movs r0,#0
str r0,[sp,#8]
mvn r0,#119
str r0,[sp,#12]
mov r0,sp
add r1,sp,#8
movs r2,#2
movw r12,#48823
movt r12,#4117
blx r12
cmp r0,#1
bne.w rejected
disabled:
movs r6,#0
publish:
dmb sy
str r6,[r5]
mov r0,r5
bic r0,r0,#63
movs r1,#64
movw r12,#39088
movt r12,#4099
blx r12
dsb sy
movs r0,#1
b summary
rejected:
movs r0,#0
summary:
mov r1,r6
movs r2,#10
movw r3,#900
add sp,#24
pop {r4-r8,pc}

.section .text.slots

        adr.w r2,#3272609024
        movs r3,#10
    next:
        ldr r1,[r2]
        cmp r0,r1
        beq found
        adds r2,#12
        subs r3,#1
        bne next
        movs r0,#0
        bx lr
    found:
        ldr r0,[r2,#4]
        ldr r1,[r2,#8]
        bx lr

.section .text.match

        push {r4,lr}
        ldr r2,[r0]
        cmp r2,#0
        ble no
        cmp.w r2,#1024
        bgt no
        ldr r3,[r0,#4]
        cmp r3,#0
        bge no
        movw r4,#10240
        rsbs r4,r4,#0
        cmp r3,r4
        blt no
        movs r4,#24
        mul r3,r3,r4
        adr.w r4,#3272609024
        movs r0,#10
    next:
        ldr r1,[r4]
        mul r1,r1,r2
        cmp r1,r3
        beq found
        adds r4,#12
        subs r0,#1
        bne next
    no:
        movs r0,#0
        pop {r4,pc}
    found:
        ldr r1,[r4,#4]
        ldr r0,[r4,#8]
        pop {r4,pc}
