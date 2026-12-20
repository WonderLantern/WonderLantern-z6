.section .text.entry
b.w 3272607488

.section .text.init_entry
mov r2,pc
mov r0,r2
addw r0,r0,#2252
addw r2,r2,#493
b.w 3272605728

.section .text.init




push {r4-r7,lr}
sub sp,#20
str r3,[sp,#4]
ldr r12,[r3,#24]
str r12,[sp,#8]
mov r4,r0
mov r5,r1
mov r6,r2
cmp r4,#0
beq.w failure
tst r4,#3
bne.w failure
tst r6,#1
beq.w failure
ldr r0,[r4]
cmp r0,#0
bne.w installed
movs r0,#32
movs r1,#0
movw r12,#19013
movt r12,#4118
blx r12
cmp r0,#0
beq.w failure
mov r7,r0
movs r1,#0
movs r2,#0
clear:
str r1,[r7,r2]
adds r2,#4
cmp r2,#32
blo.w clear
mov r0,r7
mov r1,r5
blx r6
cmp r0,#1
bne.w release
movw r12,#10213
movt r12,#4307
blx r12
ldr r1,[sp,#4]
cmp r0,r1
bne.w release_profile
ldr r1,[r0,#24]
ldr r2,[sp,#8]
cmp r1,r2
bne.w release_profile
dmb sy
str r7,[r4]
movs r0,#1
b done
release_profile:
ldr r0,[r7,#12]
movw r12,#19031
movt r12,#4118
blx r12
release:
mov r0,r7
movw r12,#19031
movt r12,#4118
blx r12
failure:
movs r0,#0
b done
installed:
movs r0,#2
done:
add sp,#20
pop {r4-r7,pc}

.section .text.load
push.w {r4-r8,lr}
sub sp,#48
mov r4,r0
movs r6,#0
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
ldr r8,[r4,#24]
movs r0,#1
str r0,[r4,#20]
adr.w r5,3272606976
movs r0,#0
copy_cfg:
ldr r1,[r5,r0]
str r1,[sp,r0]
adds r0,#4
cmp r0,#40
blo.w copy_cfg
ldr r7,[sp,#20]
movs r0,#0
str r0,[sp,#20]
mov r0,sp
movs r1,#40
movs r2,#0
bl 3272607232
cmp r0,r7
bne.w failed
ldr r0,[sp]
movw r1,#0x365a
movt r1,#0x5247
cmp r0,r1
bne.w failed
ldr r0,[sp,#4]
cmp r0,#1
bne.w failed
ldr r0,[sp,#8]
movw r1,#0x600
movt r1,#0x380
cmp r0,r1
bne.w failed
ldr r0,[sp,#12]
cmp r0,#0
bne.w failed
ldr r0,[sp,#16]
cmp r0,#8
bne.w failed
ldr r0,[sp,#24]
ldr r1,[sp,#28]
orrs r0,r1
bne.w failed
movs r0,#32
range_loop:
ldrh r1,[sp,r0]
cmp r1,#2
blo.w failed
cmp r1,#9
bhi.w failed
adds r0,#2
cmp r0,#36
blo.w range_loop
ldr r0,[sp,#36]
cmp r0,#0
bne.w failed
movs r0,#135
movs r1,#0
movw r12,#19013
movt r12,#4118
blx r12
cmp r0,#0
beq.w failed
mov r6,r0
add.w r7,r6,#63
bic r7,r7,#63
movs r0,#0
movs r1,#0
clear_payload:
str r1,[r7,r0]
adds r0,#4
cmp r0,#64
blo.w clear_payload
ldr r0,[sp,#32]
str r0,[r7]
ldr r0,[sp,#36]
str r0,[r7,#4]
mov r0,r7
movs r1,#64
movw r12,#0x98b0
movt r12,#0x1003
blx r12
dsb sy
ldr r0,[r4,#24]
cmp r0,r8
bne.w failed
ldr r0,[r4,#16]
cmp r0,#0
bne.w failed
str r6,[r4,#12]
str r7,[r4,#8]
movs r0,#0
str r0,[r4,#4]
str r0,[r4,#20]
str r0,[r4,#28]
movs r0,#1
str r0,[r4,#16]
dmb sy
str r0,[r4]
b returned
failed:
cmp r6,#0
beq.w marked
mov r0,r6
movw r12,#19031
movt r12,#4118
blx r12
marked:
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
add sp,#48
pop.w {r4-r8,pc}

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

.section .text.control
push {r4-r6,lr}
mov r3,r0
mov r4,pc
addw r4,r4,#472
ldr r0,[r4]
cmp r0,#0
bne.w toggle
bl 3272605712
b summary
toggle:
ldr r1,[r0]
eor r1,r1,#1
dmb sy
str r1,[r0]
movs r0,#2
summary:
mov r5,r0
mov r0,r4
bic r0,r0,#63
movs r1,#64
movw r12,#0x98b0
movt r12,#0x1003
blx r12
ldr r0,[r4]
cmp r0,#0
beq.w cleaned
bic r0,r0,#63
movs r1,#128
movw r12,#0x98b0
movt r12,#0x1003
blx r12
dsb sy
cleaned:
mov r0,r5
movs r1,#0
movs r2,#0
movs r3,#0
ldr r12,[r4]
cmp r12,#0
beq.w done
ldr r1,[r12]
ldr r12,[r12,#8]
ldrh r2,[r12]
ldrh r3,[r12,#2]
done:
pop {r4-r6,pc}

.section .text.count
push {r4,lr}
mov r4,pc
addw r4,r4,#218
ldr r4,[r4]
mov r0,r2
dmb sy
cmp r4,#0
beq.w done
ldr r3,[r4]
cmp r3,#1
bne.w done
cmp r1,#1
bhi.w done
ldr r4,[r4,#8]
cmp r4,#0
beq.w done
lsl.w r1,r1,#1
ldrh r3,[r4,r1]
cmp r3,#2
blo.w done
cmp r3,#9
bhi.w done
subs r0,r3,#1
done:
pop {r4,pc}
