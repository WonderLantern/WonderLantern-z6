RUNTIME_START:
.word GET-RUNTIME_START
.word ENSURE-RUNTIME_START
.word ON-RUNTIME_START
.word OFF-RUNTIME_START
.word ARM-RUNTIME_START
.word DISARM-RUNTIME_START
.word START-RUNTIME_START
.word STOP-RUNTIME_START
.word TICK-RUNTIME_START
.word WORKER-RUNTIME_START
.word PENDING-RUNTIME_START
.word TASK_BRIDGE-RUNTIME_START
.word PRODUCER-RUNTIME_START
.word RESET-RUNTIME_START
.word ENCODE-RUNTIME_START
.word MECH_ARM-RUNTIME_START
.word MECH_DISARM-RUNTIME_START
.word CFG_WRITE-RUNTIME_START
.word CFG_CRC-RUNTIME_START
.word SAVE_PENDING-RUNTIME_START
.word SAVE_QUEUE-RUNTIME_START
GET:
push {r4,lr}
bl EXTERNAL_1002dab4
cmp r0,#0
beq.w GET_done
mov r4,r0
ldr r1,[r4,#248]
movw r2,#21331
movt r2,#21058
cmp r1,r2
bne.w GET_no
ldr r1,[r4,#244]
cmp r1,#0
beq.w GET_no
ldr r3,[r1,#36]
cmp r3,r2
bne.w GET_no
ldr r2,[r1,#32]
cmp r2,r4
bne.w GET_no
ldr r2,[r1,#44]
cmp r2,#2
bne.w GET_no
ldr r0,[r1,#40]
cmp r0,#0
beq.w GET_no
ldr r2,[r0,#96]
cmp r2,r1
bne.w GET_no
GET_done:
pop {r4,pc}
GET_no:
movs r0,#0
b.w GET_done
ENSURE:
push {r4-r8,lr}
bl EXTERNAL_1002dab4
cmp r0,#0
beq.w ENSURE_done
bl EXTERNAL_1002e034
mov r4,r0
cmp r4,#0
beq.w ENSURE_done
ldr r0,[r4,#44]
cmp r0,#0
bne.w ENSURE_done
movs r0,#1
str r0,[r4,#44]
movs r0,#192
movs r1,#0
bl EXTERNAL_10164a44
mov r5,r0
cmp r5,#0
beq.w ENSURE_failed
movs r1,#192
bl EXTERNAL_10170f2c
str r4,[r5,#96]
add r0,r5,#64
movw r1,#58132
movt r1,#49551
movs r2,#28
movw r12,#3968
movt r12,#4119
blx r12
adr.w r1,TASK_NAME
add r0,r5,#80
movs r2,#8
movw r12,#3968
movt r12,#4119
blx r12
mov r0,r5
add r1,r5,#64
adr.w r2,WORKER
orr r2,r2,#1
movs r3,#1
bl EXTERNAL_1002dea0
cmp r0,#1
bne.w ENSURE_task_failed
str r5,[r4,#40]
dmb sy
movs r0,#2
str r0,[r4,#44]
b.w ENSURE_done
ENSURE_task_failed:
// Do not free an object still owned by a failed native delete operation.
ldr r0,[r5]
ldr r1,[r5,#32]
orrs r0,r1
bne.w ENSURE_failed
mov r0,r5
bl EXTERNAL_10164a56
ENSURE_failed:
movs r0,#3
str r0,[r4,#44]
ENSURE_done:
// The ROM menu On stub calls ENSURE (export 1), not ON (export 2).
// ENSURE is also callable independently; never persist On while native Off.
bl EXTERNAL_10d32900
cmp r0,#0
beq ENSURE_return
movs r0,#1
bl SAVE_QUEUE
ENSURE_return:
pop {r4-r8,pc}
ON:
push {r4,lr}
movs r0,#1
bl EXTERNAL_1002e8c8
bl ENSURE
movs r0,#0
pop {r4,pc}
OFF:
push {r4,lr}
movs r0,#255
bl DISARM
movs r0,#0
bl EXTERNAL_1002e8c8
movs r0,#0
bl SAVE_QUEUE
movs r0,#0
pop {r4,pc}
ARM:
push {r4-r8,lr}
sub sp,#24
mov r7,r0
bl GET
mov r4,r0
cmp r4,#0
beq.w ARM_done
cmp r7,#12
bhs.w ARM_done
bl EXTERNAL_10d32900
cmp r0,#0
beq.w ARM_done
movw r0,#51732
movt r0,#49740
ldr r0,[r0]
cmp r0,#1
bls.w ARM_done
movw r0,#55744
movt r0,#49740
ldr r6,[r0]
adr.w r0,NOMINAL_TABLE
movs r1,#41
ARM_find:
ldrd r2,r5,[r0],#8
cmp r2,r6
beq.w ARM_found
subs r1,#1
bne.w ARM_find
b.w ARM_done
ARM_found:
// Bind the selected finite Tv to the exact exposure pair, including scale.
movw r0,#43088
movt r0,#49551
ldrd r2,r3,[r0]
cmp r2,#1
blo.w ARM_done
cmp r2,#1024
bhi.w ARM_done
mul r1,r6,r2
movs r0,#24
mul r0,r3,r0
cmp r0,r1
bne.w ARM_done
str r2,[sp]
str r3,[sp,#4]
str r6,[sp,#16]
ldr r0,[r4,#96]
ldr r0,[r0,#24]
str r0,[sp,#12]
mov r0,r7
add r1,sp,#8
bl EXTERNAL_1010effc
ldr r8,[sp,#8]
movw r0,#43056
movt r0,#49551
ldr r0,[r0]
str r0,[sp,#20]
subs r6,r8,r0
adds r6,#1
beq.w ARM_done
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42a6
movw r0,#43088
movt r0,#49551
ldrd r0,r1,[r0]
ldrd r2,r3,[sp]
cmp r0,r2
bne.w ARM_changed
cmp r1,r3
bne.w ARM_changed
movw r0,#42914
movt r0,#49551
ldrb r0,[r0]
cmp r0,r7
bne.w ARM_changed
ldr r0,[r4,#96]
ldr r0,[r0,#24]
ldr r1,[sp,#12]
cmp r0,r1
bne.w ARM_changed
movw r0,#55744
movt r0,#49740
ldr r0,[r0]
ldr r1,[sp,#16]
cmp r0,r1
bne.w ARM_changed
movw r0,#43056
movt r0,#49551
ldr r0,[r0]
ldr r1,[sp,#20]
cmp r0,r1
bne.w ARM_changed
movs r0,#0
str r0,[r4,#100]
ldr r0,[r4,#104]
adds r0,#1
str r0,[r4,#104]
str r7,[r4,#108]
str r6,[r4,#112]
str r8,[r4,#116]
str r5,[r4,#120]
str r5,[r4,#124]
ldr r0,[r4,#96]
ldr r0,[r0,#24]
str r0,[r4,#160]
ldrd r2,r3,[sp]
str r2,[r4,#140]
str r3,[r4,#144]
movs r0,#1
str r0,[r4,#128]
dmb sy
str r0,[r4,#100]
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42aa
mov r0,r4
movs r1,#1
bl EXTERNAL_10170d38
b.w ARM_done
ARM_changed:
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42aa
ARM_done:
add sp,#24
pop {r4-r8,pc}
DISARM:
push {r4-r6,lr}
mov r5,r0
bl GET
mov r4,r0
cmp r4,#0
beq.w DISARM_done
cmp r5,#255
beq.w DISARM_match
ldr r0,[r4,#108]
cmp r0,r5
bne.w DISARM_done
DISARM_match:
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42a6
ldr r0,[r4,#100]
cmp r0,#0
beq.w DISARM_unlock
movs r0,#0
str r0,[r4,#100]
ldr r0,[r4,#104]
adds r0,#1
str r0,[r4,#104]
movs r0,#2
str r0,[r4,#128]
dmb sy
DISARM_unlock:
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42aa
mov r0,r4
movs r1,#1
bl EXTERNAL_10170d38
DISARM_done:
pop {r4-r6,pc}
START:
push {r4,lr}
mov r4,r0
bl EXTERNAL_1010efd4
push {r0-r3,r12,lr}
mrs r3,apsr
push {r3,r5}
mov r0,r4
bl ARM
pop {r3,r5}
msr apsr_nzcvqg,r3
pop {r0-r3,r12,lr}
pop {r4,pc}
STOP:
push {r0-r3,r12,lr}
mrs r3,apsr
push {r3,r4}
bl DISARM
pop {r3,r4}
msr apsr_nzcvqg,r3
pop {r0-r3,r12,lr}
b.w EXTERNAL_1010efe8
TICK:
push {r4-r8,lr}
sub sp,#40
mov r4,r0
bl GET
cmp r0,r4
bne.w TICK_absent
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42a6
ldr r0,[r4,#100]
cmp r0,#0
beq.w TICK_snapshot_idle
ldr r5,[r4,#104]
ldrd r0,r1,[r4,#108]
strd r0,r1,[sp,#8]
ldrd r0,r1,[r4,#116]
strd r0,r1,[sp,#16]
ldrd r0,r1,[r4,#140]
strd r0,r1,[sp,#24]
ldr r0,[r4,#160]
str r0,[sp,#32]
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42aa
ldr r0,[r4,#96]
ldr r0,[r0,#24]
ldr r1,[sp,#32]
cmp r0,r1
bne.w TICK_invalid
ldr r7,[sp,#8]
cmp r7,#255
beq.w TICK_mech
movw r0,#42914
movt r0,#49551
ldrb r0,[r0]
ldr r7,[sp,#8]
cmp r0,r7
bne.w TICK_invalid
movw r0,#43088
movt r0,#49551
ldrd r0,r1,[r0]
ldr r2,[sp,#24]
cmp r0,r2
bne.w TICK_invalid
ldr r2,[sp,#28]
cmp r1,r2
bne.w TICK_invalid
mov r0,r7
mov r1,sp
bl EXTERNAL_1010f00a
ldr r0,[sp]
ldr r1,[sp,#16]
subs r6,r1,r0
adds r6,#1
beq.w TICK_invalid
ldr r7,[sp,#12]
cmp r6,r7
bhi.w TICK_invalid
ldr r2,[sp,#20]
umull r0,r1,r6,r2
subs r2,r7,#1
adds r0,r0,r2
adc r1,r1,#0
mov r2,r7
movs r3,#0
movw r12,#44616
movt r12,#4131
blx r12
mov r6,r0
cmp r1,#0
bne.w TICK_invalid
cmp r6,#1
blo.w TICK_invalid
ldr r0,[sp,#20]
cmp r6,r0
bhi.w TICK_invalid
// Quantize to visible value: whole seconds above the decimal boundary.
cmp r6,#100
blo.w TICK_publish
adds r6,#9
movs r0,#0
TICK_round:
subs r6,#10
adds r0,#10
cmp r6,#10
bhs.w TICK_round
mov r6,r0
TICK_publish:
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42a6
ldr r0,[r4,#104]
cmp r0,r5
bne.w TICK_unlock
ldr r0,[r4,#100]
cmp r0,#0
beq.w TICK_unlock
ldr r0,[r4,#124]
cmp r0,r6
beq.w TICK_unlock
str r6,[r4,#124]
movs r0,#1
str r0,[r4,#128]
dmb sy
TICK_unlock:
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42aa
b.w TICK_wake
TICK_mech:
// The mechanical stage clock is the same 1 MHz source used by EVTRACE.
movw r0,#43088
movt r0,#49551
ldrd r0,r1,[r0]
ldr r2,[sp,#24]
cmp r0,r2
bne.w TICK_invalid
ldr r2,[sp,#28]
cmp r1,r2
bne.w TICK_invalid
movw r0,#55744
movt r0,#49740
ldr r0,[r0]
ldr r1,[r4,#164]
cmp r0,r1
bne.w TICK_invalid
mov r0,sp
bl EXTERNAL_101b4d44
ldrd r0,r1,[sp]
ldr r2,[sp,#12]
ldr r3,[sp,#16]
subs r0,r2
sbcs r1,r3
cmp r1,#0
bne.w TICK_invalid
mov r6,r0
movs r2,#10
umull r0,r1,r6,r2
movw r2,#16960
movt r2,#15
movs r3,#0
movw r12,#44616
movt r12,#4131
blx r12
cmp r1,#0
bne.w TICK_invalid
ldr r2,[sp,#20]
cmp r0,r2
bhs.w TICK_mech_floor
subs r6,r2,r0
b.w TICK_publish
TICK_mech_floor:
movs r6,#1
b.w TICK_publish
TICK_invalid:
// A late sample of the previous shot must not cancel a newly armed shot.
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42a6
ldr r0,[r4,#104]
cmp r0,r5
bne.w TICK_invalid_unlock
movs r0,#0
str r0,[r4,#100]
ldr r0,[r4,#104]
adds r0,#1
str r0,[r4,#104]
movs r0,#2
str r0,[r4,#128]
dmb sy
TICK_invalid_unlock:
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42aa
b.w TICK_wake
TICK_snapshot_idle:
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42aa
TICK_wake:
ldr r0,[r4,#128]
cmp r0,#0
beq.w TICK_no_wake
movw r0,#6676
movt r0,#49746
movs r1,#4
bl EXTERNAL_103d427e
TICK_no_wake:
ldr r0,[r4,#100]
ldr r1,[r4,#128]
orrs r0,r1
b.w TICK_done
TICK_absent:
movs r0,#0
TICK_done:
add sp,#40
pop {r4-r8,pc}
WORKER:
push {r4-r8,lr}
mov r6,r4
WORKER_loop:
mov r0,r6
bl SAVE_PENDING
mov r0,r6
bl TICK
cmp r0,#0
beq.w WORKER_done
ldr r5,[r6,#104]
movs r0,#100
bl EXTERNAL_10170cca
cmp r0,#0
beq.w WORKER_loop
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42a6
ldr r0,[r6,#104]
cmp r0,r5
bne.w WORKER_failed_unlock
movs r0,#0
str r0,[r6,#100]
ldr r0,[r6,#104]
adds r0,#1
str r0,[r6,#104]
movs r0,#2
str r0,[r6,#128]
WORKER_failed_unlock:
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42aa
mov r0,r6
bl TICK
WORKER_done:
pop {r4-r8,pc}
PENDING:
push {r4-r8,lr}
mov r5,r0
bl GET
mov r4,r0
cmp r4,#0
beq.w PENDING_done
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42a6
ldr r0,[r4,#128]
cmp r0,#0
beq.w PENDING_unlock
movw r6,#45440
movt r6,#49551
ldr r0,[r6,#104]
ldr r1,[r6,#108]
orrs r0,r1
bne.w PENDING_unlock
movw r0,#45756
movt r0,#49551
ldrb r0,[r0]
bl EXTERNAL_1053b092
mov r7,r0
movs r0,#0
str r0,[r4,#128]
cmp r7,#0
beq.w PENDING_unlock
movw r0,#45308
movt r0,#49551
movs r1,#1
str r1,[r0]
str r1,[r5,#24]
PENDING_unlock:
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42aa
PENDING_done:
pop {r4-r8,pc}
TASK_BRIDGE:
push {r0-r7,r12,lr}
mrs r7,apsr
add r0,sp,#40
bl PENDING
msr apsr_nzcvqg,r7
pop {r0-r7,r12,lr}
ldr r0,[sp,#24]
cbnz r0,TASK_send
b.w EXTERNAL_1042d542
TASK_send:
b.w EXTERNAL_1042d53e
PRODUCER:
push {r0-r7,r12,lr}
bl GET
cmp r0,#0
beq.w PRODUCER_original
ldr r1,[r0,#100]
cmp r1,#0
beq.w PRODUCER_original
ldr r0,[r0,#124]
bl ENCODE
movs r0,#2
bl EXTERNAL_1053bbce
adds r1,r0,#1
beq.w PRODUCER_third
cmp r0,#0
beq.w PRODUCER_third
movs r1,#1
strb r1,[r4,#5]
PRODUCER_third:
movs r0,#3
bl EXTERNAL_1053bbce
adds r1,r0,#1
beq.w PRODUCER_success
cmp r0,#0
beq.w PRODUCER_success
movs r1,#1
strb r1,[r4,#6]
PRODUCER_success:
pop {r0-r7,r12,lr}
mov.w r8,#1
b.w EXTERNAL_1053b1c6
PRODUCER_original:
pop {r0-r7,r12,lr}
b.w EXTERNAL_10d32a00
RESET:
push {r0-r3,r12,lr}
mrs r3,apsr
push {r3,r4}
movs r0,#255
bl DISARM
pop {r3,r4}
msr apsr_nzcvqg,r3
pop {r0-r3,r12,lr}
// Stolen first instruction of the original combined reset.
push {r0-r3,r12,lr}
b.w EXTERNAL_1002f73c
ENCODE:
// r0 remaining tenths; r4 packed shoulder source. Existing hide guards hold.
movs r1,#1
strb r1,[r4,#7]
movs r1,#0
strb r1,[r4,#8]
strb r1,[r4,#13]
cmp r0,#100
blo.w ENCODE_decimal
adds r0,#9
movs r2,#0
ENCODE_seconds:
subs r0,#10
adds r2,#1
cmp r0,#10
bhs.w ENCODE_seconds
mov r0,r2
movs r1,#0
ENCODE_hundred:
cmp r0,#100
blo.w ENCODE_hundreds
subs r0,#100
adds r1,#1
b.w ENCODE_hundred
ENCODE_hundreds:
cmp r1,#0
bne.w ENCODE_store
movs r1,#255
ENCODE_store:
strb r1,[r4,#9]
b.w ENCODE_tens
ENCODE_decimal:
movs r1,#1
strb r1,[r4,#13]
movs r1,#255
strb r1,[r4,#9]
ENCODE_tens:
movs r1,#0
ENCODE_ten:
cmp r0,#10
blo.w ENCODE_digits
subs r0,#10
adds r1,#1
b.w ENCODE_ten
ENCODE_digits:
strb r1,[r4,#10]
strb r0,[r4,#11]
movs r1,#11
strb r1,[r4,#12]
bx lr
MECH_ARM:
// Arm only the finite 1 s and longer stage route; the native timer is untouched.
push {r4-r8,lr}
sub sp,#24
bl GET
mov r4,r0
cmp r4,#0
beq.w MECH_ARM_done
bl EXTERNAL_10d32900
cmp r0,#0
beq.w MECH_ARM_done
movw r0,#51732
movt r0,#49740
ldr r0,[r0]
cmp r0,#1
bls.w MECH_ARM_done
movw r0,#55744
movt r0,#49740
ldr r6,[r0]
adr.w r0,NOMINAL_TABLE
movs r1,#41
MECH_ARM_find:
ldrd r2,r5,[r0],#8
cmp r2,r6
beq.w MECH_ARM_found
subs r1,#1
bne.w MECH_ARM_find
b.w MECH_ARM_done
MECH_ARM_found:
cmp r5,#10
blo.w MECH_ARM_done
movw r0,#43088
movt r0,#49551
ldrd r2,r3,[r0]
cmp r2,#1
blo.w MECH_ARM_done
cmp r2,#1024
bhi.w MECH_ARM_done
mul r1,r6,r2
movs r0,#24
mul r0,r3,r0
cmp r0,r1
bne.w MECH_ARM_done
str r2,[sp]
str r3,[sp,#4]
str r6,[sp,#16]
ldr r0,[r4,#96]
ldr r0,[r0,#24]
str r0,[sp,#20]
add r0,sp,#8
bl EXTERNAL_101b4d44
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42a6
ldr r0,[r4,#100]
cmp r0,#0
bne.w MECH_ARM_unlock
movw r0,#55744
movt r0,#49740
ldr r0,[r0]
ldr r1,[sp,#16]
cmp r0,r1
bne.w MECH_ARM_unlock
movw r0,#43088
movt r0,#49551
ldrd r0,r1,[r0]
ldr r2,[sp]
cmp r0,r2
bne.w MECH_ARM_unlock
ldr r2,[sp,#4]
cmp r1,r2
bne.w MECH_ARM_unlock
ldr r0,[r4,#96]
ldr r0,[r0,#24]
ldr r1,[sp,#20]
cmp r0,r1
bne.w MECH_ARM_unlock
movs r0,#0
str r0,[r4,#100]
ldr r0,[r4,#104]
adds r0,#1
str r0,[r4,#104]
movs r0,#255
str r0,[r4,#108]
ldrd r0,r1,[sp,#8]
strd r0,r1,[r4,#112]
str r5,[r4,#120]
str r5,[r4,#124]
ldr r0,[sp,#20]
str r0,[r4,#160]
ldr r0,[sp,#16]
str r0,[r4,#164]
ldrd r2,r3,[sp]
str r2,[r4,#140]
str r3,[r4,#144]
movs r0,#1
str r0,[r4,#128]
dmb sy
str r0,[r4,#100]
MECH_ARM_unlock:
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42aa
ldr r0,[r4,#100]
cmp r0,#0
beq.w MECH_ARM_done
ldr r0,[r4,#108]
cmp r0,#255
bne.w MECH_ARM_done
mov r0,r4
movs r1,#1
bl EXTERNAL_10170d38
MECH_ARM_done:
add sp,#24
pop {r4-r8,pc}
MECH_DISARM:
push {r4-r6,lr}
bl GET
mov r4,r0
cmp r4,#0
beq.w MECH_DISARM_done
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42a6
ldr r0,[r4,#100]
cmp r0,#0
beq.w MECH_DISARM_unlock
ldr r0,[r4,#108]
cmp r0,#255
bne.w MECH_DISARM_unlock
movs r0,#0
str r0,[r4,#100]
ldr r0,[r4,#104]
adds r0,#1
str r0,[r4,#104]
movs r0,#2
str r0,[r4,#128]
dmb sy
MECH_DISARM_unlock:
movw r0,#7276
movt r0,#49746
bl EXTERNAL_103d42aa
mov r0,r4
movs r1,#1
bl EXTERNAL_10170d38
MECH_DISARM_done:
pop {r4-r6,pc}

// The UI path only posts a generation to the already existing slow worker.
SAVE_QUEUE:
push {r4-r6,lr}
mov r5,r0
bl GET
mov r4,r0
cmp r4,#0
beq SAVE_QUEUE_done
// Store the requested menu state in the worker itself. Descriptor +24 is
// a shutter-state field, not a pointer to the loaded slow core.
str r5,[r4,#180]
dmb sy
ldr r0,[r4,#168]
adds r0,#1
str r0,[r4,#168]
dmb sy
mov r0,r4
movs r1,#1
bl EXTERNAL_10170d38
SAVE_QUEUE_done:
pop {r4-r6,pc}

SAVE_PENDING:
push {r4-r6,lr}
mov r4,r0
ldr r5,[r4,#168]
ldr r0,[r4,#172]
cmp r5,r0
beq SAVE_PENDING_done
ldr r6,[r4,#180]
cmp r6,#1
bhi SAVE_PENDING_done
mov r0,r6
bl CFG_WRITE
cmp r0,#1
bne SAVE_PENDING_done
// A failed card write remains pending; acknowledge only after readback.
str r5,[r4,#172]
// A later menu toggle always has a newer generation and is saved next.
ldr r0,[r4,#168]
cmp r0,r5
bne SAVE_PENDING_done
str r5,[r4,#176]
SAVE_PENDING_done:
pop {r4-r6,pc}

CFG_CRC:
push {r4-r6,lr}
movs r2,#0
movw r4,#0x1021
CFG_CRC_byte:
cmp r1,#0
beq CFG_CRC_done
ldrb r3,[r0],#1
eor r2,r2,r3,lsl #8
movs r5,#8
CFG_CRC_bit:
tst r2,#0x8000
lsl.w r2,r2,#1
it ne
eorne r2,r2,r4
uxth r2,r2
subs r5,#1
bne CFG_CRC_bit
subs r1,#1
b CFG_CRC_byte
CFG_CRC_done:
mov r0,r2
pop {r4-r6,pc}

// SLM1, enabled byte, version byte, CRC16. Replace an existing file too.
CFG_WRITE:
push {r4-r7,lr}
sub sp,#20
mov r7,r0
mov r5,sp
movw r0,#0x4c53
movt r0,#0x314d
str r0,[r5]
strb r7,[r5,#4]
movs r0,#1
strb r0,[r5,#5]
mov r0,r5
movs r1,#6
bl CFG_CRC
rev16 r0,r0
strh r0,[r5,#6]
mov r0,r5
movs r1,#8
bl EXTERNAL_101ebd3c
adr.w r0,CFG_PATH
movw r1,#0x302
movs r2,#32
bl EXTERNAL_1027db32
mov r4,r0
cmp r4,#0
blt CFG_WRITE_fail
mov r0,r4
mov r1,r5
movs r2,#8
add r3,sp,#16
mov.w r6,#-1
str r6,[r3]
bl EXTERNAL_1027dbd8
mov r6,r0
ldr r7,[sp,#16]
mov r0,r4
bl EXTERNAL_1027db5c
cmp r0,#0
blt CFG_WRITE_fail
cmp r6,#0
blt CFG_WRITE_fail
cmp r7,#8
bne CFG_WRITE_fail
// The worker acknowledges a generation only after the same eight bytes
// can be read back from the card.
adr.w r0,CFG_PATH
movs r1,#0
movs r2,#32
bl EXTERNAL_1027db32
mov r4,r0
cmp r4,#0
blt CFG_WRITE_fail
mov r0,r4
movs r1,#0
movs r2,#0
add r3,sp,#16
mov.w r6,#-1
str r6,[r3]
bl EXTERNAL_1027dc06
cmp r0,#1
bne CFG_WRITE_verify_close_bad
mov r0,r4
add r1,r5,#8
movs r2,#8
add r3,sp,#16
mov.w r6,#-1
str r6,[r3]
bl EXTERNAL_1027dba8
mov r6,r0
ldr r7,[sp,#16]
mov r0,r4
bl EXTERNAL_1027db5c
cmp r0,#0
blt CFG_WRITE_fail
cmp r6,#0
blt CFG_WRITE_fail
cmp r7,#8
bne CFG_WRITE_fail
ldrd r0,r1,[r5]
ldrd r2,r3,[r5,#8]
cmp r0,r2
bne CFG_WRITE_fail
cmp r1,r3
bne CFG_WRITE_fail
movs r0,#1
b CFG_WRITE_done
CFG_WRITE_verify_close_bad:
mov r0,r4
bl EXTERNAL_1027db5c
CFG_WRITE_fail:
movs r0,#0
CFG_WRITE_done:
add sp,#20
pop {r4-r7,pc}

.balign 4
TASK_NAME:
.byte 83,76,79,87,67,68,0,0
.balign 4
CFG_PATH:
.byte 65,58,92,83,108,111,119,115,104,117,116,116,101,114,77,69,77,46,115,101,108,0
.balign 8
NOMINAL_TABLE:
.word 0,10
.word 4294967292,10
.word 4294967288,13
.word 4294967284,15
.word 4294967280,16
.word 4294967276,16
.word 4294967272,20
.word 4294967268,20
.word 4294967264,25
.word 4294967260,30
.word 4294967256,30
.word 4294967252,30
.word 4294967248,40
.word 4294967244,40
.word 4294967240,50
.word 4294967236,60
.word 4294967232,60
.word 4294967228,60
.word 4294967224,80
.word 4294967220,80
.word 4294967216,100
.word 4294967212,100
.word 4294967208,130
.word 4294967204,130
.word 4294967200,150
.word 4294967196,150
.word 4294967192,200
.word 4294967188,200
.word 4294967184,250
.word 4294967180,250
.word 4294967176,300
.word 4294967152,600
.word 4294967140,900
.word 4294967128,1200
.word 4294967116,1800
.word 4294967104,2400
.word 4294967096,3000
.word 4294967080,4800
.word 4294967072,6000
.word 4294967064,7200
.word 4294967056,9000

.balign 4
EXTERNAL_1002dab4:
ldr.w pc,[pc,#0]
.word 268622517

.balign 4
EXTERNAL_1002e034:
ldr.w pc,[pc,#0]
.word 268623925

.balign 4
EXTERNAL_10164a44:
ldr.w pc,[pc,#0]
.word 269896261

.balign 4
EXTERNAL_10170f2c:
ldr.w pc,[pc,#0]
.word 269946669

.balign 4
EXTERNAL_1002dea0:
ldr.w pc,[pc,#0]
.word 268623521

.balign 4
EXTERNAL_10164a56:
ldr.w pc,[pc,#0]
.word 269896279

.balign 4
EXTERNAL_10d32900:
ldr.w pc,[pc,#0]
.word 282274049

.balign 4
EXTERNAL_1002e8c8:
ldr.w pc,[pc,#0]
.word 268626121

.balign 4
EXTERNAL_1010effc:
ldr.w pc,[pc,#0]
.word 269545469

.balign 4
EXTERNAL_103d42a6:
ldr.w pc,[pc,#0]
.word 272450215

.balign 4
EXTERNAL_103d42aa:
ldr.w pc,[pc,#0]
.word 272450219

.balign 4
EXTERNAL_10170d38:
ldr.w pc,[pc,#0]
.word 269946169

.balign 4
EXTERNAL_1010efd4:
ldr.w pc,[pc,#0]
.word 269545429

.balign 4
EXTERNAL_1010efe8:
ldr.w pc,[pc,#0]
.word 269545449

.balign 4
EXTERNAL_1010f00a:
ldr.w pc,[pc,#0]
.word 269545483

.balign 4
EXTERNAL_101b4d44:
ldr.w pc,[pc,#0]
.word 270224709

.balign 4
EXTERNAL_103d427e:
ldr.w pc,[pc,#0]
.word 272450175

.balign 4
EXTERNAL_10170cca:
ldr.w pc,[pc,#0]
.word 269946059

.balign 4
EXTERNAL_1053b092:
ldr.w pc,[pc,#0]
.word 273920147

.balign 4
EXTERNAL_1042d542:
ldr.w pc,[pc,#0]
.word 272815427

.balign 4
EXTERNAL_1042d53e:
ldr.w pc,[pc,#0]
.word 272815423

.balign 4
EXTERNAL_1053bbce:
ldr.w pc,[pc,#0]
.word 273923023

.balign 4
EXTERNAL_1053b1c6:
ldr.w pc,[pc,#0]
.word 273920455

.balign 4
EXTERNAL_10d32a00:
ldr.w pc,[pc,#0]
.word 282274305

.balign 4
EXTERNAL_1002f73c:
ldr.w pc,[pc,#0]
.word 268629821

.balign 4
EXTERNAL_101ebd3c:
ldr.w pc,[pc,#0]
.word 270449981

.balign 4
EXTERNAL_1027db32:
ldr.w pc,[pc,#0]
.word 271047475

.balign 4
EXTERNAL_1027dbd8:
ldr.w pc,[pc,#0]
.word 271047641

.balign 4
EXTERNAL_1027db5c:
ldr.w pc,[pc,#0]
.word 271047517

.balign 4
EXTERNAL_1027dc06:
ldr.w pc,[pc,#0]
.word 271047687

.balign 4
EXTERNAL_1027dba8:
ldr.w pc,[pc,#0]
.word 271047593
