UI_START:
.word 827672915,3976812746,6,1536
.word UI_INIT-UI_START+8192
.word GETNODE-UI_START+8192
.word TEXT-UI_START+8192
.word READY-UI_START+8192
.word SELECT-UI_START+8192
.word BOOT-UI_START+8192
.space 8
BOOT_DONE:
.word 0

OWNER:
ldr.w pc,OWNER_ADDRESS
.balign 4
OWNER_ADDRESS:
.word 282265761
UI_INIT:
push {r4-r8,lr}
bl EXT_1002dab4
cmp r0,#0
beq UI_NO
movw r0,#36428
movt r0,#49818
bl EXT_10170df0
cmp r0,#1
bne UI_NO
bl OWNER
mov r5,r0
cmp r5,#0
bne UI_UNLOCK
bl EXT_10d30840
cmp r0,#0
beq UI_UNLOCK
movw r0,#1536
movs r1,#0
bl EXT_10164a44
mov r5,r0
cmp r5,#0
beq UI_UNLOCK
adr.w r1,RAW
movw r2,#1536
bl EXT_10170f80
adr.w r6,RELOCS
movs r7,#11
UI_RELOC:
ldrh r1,[r6],#2
ldr r0,[r5,r1]
add r0,r5
str r0,[r5,r1]
subs r7,#1
bne UI_RELOC
adr.w r0,SELECT
orr r0,r0,#1
str.w r0,[r5,#0x88]
adr.w r0,READY
orr r0,r0,#1
str.w r0,[r5,#0x94]
adr.w r0,UI_ON
orr r0,r0,#1
str.w r0,[r5,#404]
adr.w r0,UI_ON
orr r0,r0,#1
str.w r0,[r5,#420]
adr.w r0,UI_ON
orr r0,r0,#1
str.w r0,[r5,#564]
adr.w r0,UI_OFF
orr r0,r0,#1
str.w r0,[r5,#596]
adr.w r0,UI_OFF
orr r0,r0,#1
str.w r0,[r5,#612]
adr.w r0,UI_OFF
orr r0,r0,#1
str.w r0,[r5,#756]

mov r0,r5
bl EXT_10d308c0
cmp r0,#1
beq UI_UNLOCK
mov r0,r5
bl EXT_10164a56
movs r5,#0
UI_UNLOCK:
movw r0,#36428
movt r0,#49818
bl EXT_10170dea
mov r0,r5
pop {r4-r8,pc}
UI_NO:
movs r0,#0
pop {r4-r8,pc}
GETNODE:
push {r4,lr}
bl OWNER
cmp r0,#0
it ne
addne r0,r0,#0x40
pop {r4,pc}
READY:
push {r4,lr}
mov r4,r0
bl GETNODE
cmp r0,#0
beq READY_DONE
cmp r0,r4
ite eq
moveq r0,#1
movne r0,#0
READY_DONE:
pop {r4,pc}
SELECT:
push {r4-r6,lr}
mov r4,r0
bl READY
cmp r0,#1
bne SELECT_DONE
bl EXT_10d32900
movw r5,#0xf121
cmp r0,#0
it eq
addeq r5,#1
ldr r0,[r4,#36]
cmp r0,#0
beq SELECT_DONE
movw r6,#0xf121
mov r0,r4
mov r1,r6
movs r2,#0
bl EXT_10407964
mov r0,r4
adds r1,r6,#1
movs r2,#0
bl EXT_10407964
mov r0,r4
mov r1,r5
bl EXT_1040584e
mov r0,r4
mov r1,r5
movs r2,#1
bl EXT_10407964
SELECT_DONE:
movs r0,#0
pop {r4-r6,pc}
UI_ON:
push {r4,lr}
bl EXT_10408e7c
bl READY
cmp r0,#1
bne ACTION_DONE
bl EXT_1002e8b8
b ACTION_DONE
UI_OFF:
push {r4,lr}
bl EXT_10408e7c
bl READY
cmp r0,#1
bne ACTION_DONE
bl EXT_1002e8c0
ACTION_DONE:
movs r0,#0
pop {r4,pc}
TEXT:
push {r4-r8,lr}
mov r4,r0
mov r5,r1
ldr r6,[r4,#8]
movw r0,#0xf120
subs r7,r6,r0
cmp r7,#2
bhi TEXT_STOCK
ldr r0,[r4,#12]
cmp r0,#1
bne TEXT_STOCK
bl OWNER
cmp r0,#0
beq TEXT_STOCK
addw r8,r0,#0x460
movs r0,#10
str r0,[r4,#8]
mov r0,r4
mov r1,r5
bl EXT_10489f56
str r6,[r4,#8]
add r8,r8,r7,lsl #3
ldrd r2,r3,[r8]
str r2,[r5,#32]
str r3,[r5,#36]
str r3,[r5,#40]
@TEXT_STYLE@
pop {r4-r8,pc}
TEXT_STOCK:
mov r0,r4
mov r1,r5
pop {r4-r8,lr}
b.w EXT_10489f56
BOOT:
push {r4,lr}
adr.w r4,BOOT_DONE
ldr r0,[r4]
cmp r0,#1
beq BOOT_UI
bl CFG_LOAD
mov r1,r0
movs r0,#1
str r0,[r4]
cmp r1,#1
bne BOOT_UI
bl EXT_1002e8b8
BOOT_UI:
bl UI_INIT
movs r0,#1
pop {r4,pc}
CFG_LOAD:
push {r4-r6,lr}
sub sp,#16
adr.w r0,CFG_PATH
movs r1,#0
movs r2,#32
bl EXT_1027db32
mov r4,r0
cmp r4,#0
blt CFG_BAD
movs r1,#0
movs r2,#0
add r3,sp,#12
mov.w r0,#-1
str r0,[r3]
mov r0,r4
bl EXT_1027dc06
cmp r0,#1
bne CFG_CLOSE_BAD
mov r0,r4
mov r1,sp
movs r2,#8
add r3,sp,#12
bl EXT_1027dba8
mov r5,r0
ldr r6,[sp,#12]
mov r0,r4
bl EXT_1027db5c
cmp r0,#0
blt CFG_BAD
cmp r5,#0
blt CFG_BAD
cmp r6,#8
bne CFG_BAD
ldr r0,[sp]
movw r1,#19539
movt r1,#12621
cmp r0,r1
bne CFG_BAD
ldrb.w r6,[sp,#4]
cmp r6,#1
bhi CFG_BAD
ldrb.w r0,[sp,#5]
cmp r0,#1
bne CFG_BAD
mov r0,sp
movs r1,#8
movs r2,#0
bl EXT_10d32400
cmp r0,#0
bne CFG_BAD
mov r0,r6
b CFG_DONE
CFG_CLOSE_BAD:
mov r0,r4
bl EXT_1027db5c
CFG_BAD:
movs r0,#0
CFG_DONE:
add sp,#16
pop {r4-r6,pc}
.balign 4
CFG_PATH:
.byte 65,58,92,83,108,111,119,115,104,117,116,116,101,114,77,69,77,46,115,101,108,0
.balign 4
RELOCS:
.hword 80,104,120,124,128,384,388,924,1120,1128,1136
.balign 4
RAW:
@MENU@

.balign 4
EXT_1002dab4:
ldr.w pc,[pc,#0]
.word 268622517

.balign 4
EXT_10170df0:
ldr.w pc,[pc,#0]
.word 269946353

.balign 4
EXT_10d30840:
ldr.w pc,[pc,#0]
.word 282265665

.balign 4
EXT_10164a44:
ldr.w pc,[pc,#0]
.word 269896261

.balign 4
EXT_10170f80:
ldr.w pc,[pc,#0]
.word 269946752

.balign 4
EXT_10d308c0:
ldr.w pc,[pc,#0]
.word 282265793

.balign 4
EXT_10164a56:
ldr.w pc,[pc,#0]
.word 269896279

.balign 4
EXT_10170dea:
ldr.w pc,[pc,#0]
.word 269946347

.balign 4
EXT_10d32900:
ldr.w pc,[pc,#0]
.word 282274049

.balign 4
EXT_10407964:
ldr.w pc,[pc,#0]
.word 272660837

.balign 4
EXT_1040584e:
ldr.w pc,[pc,#0]
.word 272652367

.balign 4
EXT_10408e7c:
ldr.w pc,[pc,#0]
.word 272666237

.balign 4
EXT_1002e8b8:
ldr.w pc,[pc,#0]
.word 268626105

.balign 4
EXT_1002e8c0:
ldr.w pc,[pc,#0]
.word 268626113

.balign 4
EXT_10489f56:
ldr.w pc,[pc,#0]
.word 273194839

.balign 4
EXT_1027db32:
ldr.w pc,[pc,#0]
.word 271047475

.balign 4
EXT_1027dc06:
ldr.w pc,[pc,#0]
.word 271047687

.balign 4
EXT_1027dba8:
ldr.w pc,[pc,#0]
.word 271047593

.balign 4
EXT_1027db5c:
ldr.w pc,[pc,#0]
.word 271047517

.balign 4
EXT_10d32400:
ldr.w pc,[pc,#0]
.word 282272769
