.section .text.combined_init
push {r4-r8,lr}
mov r8,r0
bl 268621956
mov r4,r0
movw r1,#21728
 movt r1,#7
cmp r8,r1
bne.w done
movw r1,#0
movt r1,#0xc970
cmp r4,r1
blo.w done
movw r1,#13376
 movt r1,#52277
cmp r4,r1
bhi.w done
tst r4,#63
bne.w done
movw r1,#52160
 movt r1,#10
add r1,r4
movw r2,#55608
 movt r2,#49551
ldr r2,[r2]
cmp r2,r1
blo.w done
movw r5,#50048
 movt r5,#10
add r5,r4
ldr r0,[r5]
movw r1,#22604
 movt r1,#21833
cmp r0,r1
bne.w fresh
ldr r0,[r5,#8]
cmp r0,#1
beq.w done
fresh:
mov r0,r5
movs r1,#0
movw r2,#528
clear:
str r1,[r0],#4
subs r2,#1
bne.w clear
movw r0,#22604
 movt r0,#21833
str r0,[r5]
movs r0,#122
str r0,[r5,#4]
addw r6,r5,#2048
movw r0,#22065
 movt r0,#19525
str r0,[r6]
movs r0,#1
str r0,[r6,#4]
str r4,[r6,#8]
dmb sy
str r0,[r5,#8]
done:
mov r0,r4
pop {r4-r8,pc}

.section .text.combined_reset
push {r0-r3,r12,lr}
mrs r3,apsr
push {r3,r4}
bl 282272512
cbz r0,replay
sub r1,r0,#32
movs r2,#0
str r2,[r1]
subw r1,r1,#2048
movs r2,#0
str r2,[r1,#8]
dmb sy
replay:
pop {r3,r4}
msr apsr_nzcvqg,r3
pop {r0-r3,r12,lr}
b.w 268625096

.section .text.native_active_tv_lower_bound
push {r0-r3,r12,lr}
        mrs r0,apsr
        push {r0,r1}
        movw r0,#0xd9c0
        movt r0,#0xc24c
        ldrsh.w r0,[r0]
        lsls r0,r0,#3
        cmp r7,r0
        bne done
        cmn.w r5,#960
        bne done
        ldrb r0,[r6]
        cmp r0,#3
        bne done
        bl #268630508
        cbz r0,done
        mov r5,r7
    done:
        pop {r0,r1}
        msr apsr_nzcvqg,r0
        pop {r0-r3,r12,lr}
        cmp r7,r5
        bge original_keep
        b.w #0x100dad6a
    original_keep:
        b.w #0x100dad6c

.section .text.native_classification_0
cmp r4,#67
            blo original
            cmp r4,#76
            bls slow
        original:
            cmp r4,#18
            bls old_taken
            b.w #271556248
        old_taken:
            b.w #0x102f9eb2
        slow:
            b.w #271556274

.section .text.native_classification_1
cmp r1,#67
            blo original
            cmp r1,#76
            bls slow
        original:
            cmp r1,#19
            blo old_taken
            b.w #271556288
        old_taken:
            b.w #0x102f9ecc
        slow:
            b.w #271556300

.section .text.native_classification_2
cmp r4,#67
            blo original
            cmp r4,#76
            bls slow
        original:
            adds r0,r4,#1
            beq old_taken
            b.w #272753994
        old_taken:
            b.w #0x1041e584
        slow:
            b.w #272754004

.section .text.native_classification_3
cmp r4,#67
            blo original
            cmp r4,#76
            bls slow
        original:
            cmp r4,#19
            blt old_taken
            b.w #272754484
        old_taken:
            b.w #0x1041e766
        slow:
            b.w #272754534

.section .text.native_context
movw r0,#0x8798
        movt r0,#0xc1f8
        ldr r0,[r0]
        movw r1,#0
        movt r1,#0xc970
        cmp r0,r1
        blo absent
        movw r1,#13376
 movt r1,#52277
        cmp r0,r1
        bhi absent
        tst r0,#63
        bne absent
        movw r1,#52160
 movt r1,#10
        add r1,r1,r0
        movw r2,#0xd938
        movt r2,#0xc18f
        ldr r2,[r2]
        cmp r1,r2
        bhi absent
        movw r1,#50048
 movt r1,#10
        add r0,r0,r1
        ldr r1,[r0]
        movw r2,#22604
        movt r2,#21833
        cmp r1,r2
        bne absent
        ldr r1,[r0,#4]
        cmp r1,#122
        bne absent
        ldr r1,[r0,#8]
        cmp r1,#1
        bne absent
        dmb sy
        bx lr
    absent:
        movs r0,#0
        bx lr

.section .text.native_diagnostic_helper
push {r4-r6,lr}
        sub sp,#352
        mov r4,sp
        movs r0,#0
        movs r1,#88
    clear:
        str r0,[r4],#4
        subs r1,#1
        bne clear
        mov r4,sp
        movw r0,#0x364e
        movt r0,#0x4c44
        str r0,[r4]
        movs r0,#12
        str r0,[r4,#4]
        movs r0,#352
        str r0,[r4,#8]
        movw r0,#900
        str r0,[r4,#12]
        adds r4,#16
        movw r6,#62740
 movt r6,#4098
    next:
        ldm r6!,{r1,r2}
        cbz r2,copied
    copy:
        ldrb r0,[r1],#1
        strb r0,[r4],#1
        subs r2,#1
        bne copy
        b next
    copied:
        add r0,sp,#260
        bl #0x10090102
        str r0,[sp,#264]
        add r0,#48
        ldm r0,{r1,r2,r3,r6}
        add r0,sp,#268
        stm r0,{r1,r2,r3,r6}
        ldr r1,[sp,#260]
        cmp r1,#122
        bne trace_done
        ldr r1,[sp,#264]
        sub r1,#52
        add r2,sp,#284
        movs r3,#10
    trace_copy:
        ldr r0,[r1],#4
        str r0,[r2],#4
        subs r3,#1
        bne trace_copy
    trace_done:
        mov r0,sp
        movs r1,#352
        movw r2,#63160
 movt r2,#4098
        bl #0x101af36e
        add sp,#352
        pop {r4-r6,pc}

.section .text.native_diagnostic_wrapper
push {r0-r5,r12,lr}
        mrs r4,apsr
        bl #268631620
        msr apsr_nzcvqg,r4
        pop {r0-r5,r12,lr}
        push {r4-r8,lr}
        b.w #273465586

.section .text.native_dial_boundary
push {r1,r2}
        ldr r1,[sp,#0x1c]
        cmp r1,#122
        bne done
        ldr r1,[r6,#0x3c]
        cmp r1,#0
        beq done
        cmp r8,#13
        bhi from_fast
        beq from_thirty
        cmp r8,#3
        blo from_special
        cmp r0,r8
        beq done
        blo longer
        add.w r0,r8,#1
        b done
    longer:
        sub.w r0,r8,#1
        b done
    from_special:
        cmp r0,#3
        blo done
        movs r0,#3
        b done
    from_thirty:
        cmp r0,#13
        bhs done
        movs r0,#12
        b done
    from_fast:
        cmp r0,#13
        bhi done
        movs r0,#13
    done:
        pop {r1,r2}
        cmp.w r9,#0
        b.w #0x1012a6d0

.section .text.native_dial_loop_boundary
cmp r7,#0
        bne plain
        push {r0,r1,r7,lr}
        sub sp,#8
        mov r0,sp
        bl #0x10090102
        ldr r1,[sp]
        cmp r1,#122
        bne unavailable
        ldr r1,[r0,#0x3c]
        cmp r1,#0
        beq unavailable
        add sp,#8
        movw r0,#0x204
        bl #0x1015bebe
        mov r7,r0
        pop {r0,r1}
        bl #0x1012a68c
        sxth r7,r7
        mov r0,r7
        sxth r0,r0
        bl #282271744
        cmp r0,#0
        bne stop
        movw r0,#0x204
        bl #0x1015bebe
        sxth r0,r0
        push {r0,r1}
        bl #282271744
        cmp r0,#0
        pop {r0,r1}
        bne stop
        movw r1,#0xff88
        sxth r1,r1
        cmp r0,r1
        bne resume
        cmp r7,r1
        bne stop
    resume:
        pop {r7,lr}
        b.w #0x1012a878
    stop:
        pop {r7,lr}
        b.w #0x1012a880
    unavailable:
        add sp,#8
        pop {r0,r1,r7,lr}
    plain:
        bl #0x1012a68c
        b.w #0x1012a878

.section .text.native_display
push {r0-r3,r12,lr}
        mrs r3,apsr
        push {r3,r4}
        bl #268630508
        cmp r0,#0
        beq original_index
        nop
        b store
    original_index:
        ldrb.w r0,[r8]
        sxtb r0,r0
    store:
        str r0,[r6,#0x18]
        str r0,[sp,#8]
        pop {r3,r4}
        msr apsr_nzcvqg,r3
        pop {r0-r3,r12,lr}
        b.w #0x1036a7d4

.section .text.native_display_observer_1500
push {r0-r3,r12,lr}
        ldr r0,[sp,#0x1d0]
        add r0,sp,#0x1dc
        bl #282271872
        cmp r0,#0
        beq original
        mov r2,r1
    selected:
        cmp r5,#0
        bne original
        movw r0,#0xc8fc
        movt r0,#0xc24c
        ldr r0,[r0]
        cmp r0,#3
        bne original
        movw r0,#0xc980
        movt r0,#0xc24c
        ldr r0,[r0]
        uxtb r0,r0
        cmp r0,#0
        bne original
        str r2,[sp]
        pop {r0-r3,r12,lr}
        ldr r1,[r4,#0x30]
        b.w #0x10473828
    original:
        pop {r0-r3,r12,lr}
        ldr r0,[sp,#0x1b8]
        cmp r0,r7
        b.w #0x10473814

.section .text.native_evf_packet_index
push {r0-r3,r12,lr}
        mrs r3,apsr
        push {r3,r4}
        bl #268630508
        cmp r0,#0
        beq original
        mov r5,r0
        b done
    original:
        ldrsb.w r5,[r7,#3]
    done:
        pop {r3,r4}
        msr apsr_nzcvqg,r3
        pop {r0-r3,r12,lr}
        b.w #0x1037a8c0

.section .text.native_getter
push {r4,lr}
        mov r4,r0
        bl #268630388
        cbz r0,fallback
        add r0,r0,#64
        cbz r4,done
        movs r1,#122
        str r1,[r4]
    done:
        pop {r4,pc}
    fallback:
        cbz r4,no_count
        movs r1,#112
        str r1,[r4]
    no_count:
        movw r0,#0x6920
        movt r0,#0xc181
        pop {r4,pc}

.section .text.native_ns
push {r2,r3,r4,r5,lr}
            sub sp,#4
            mov r4,r0
            mov r5,r1
            bl #282271872
            cbz r0,fallback
            movw r1,#51712
                movt r1,#15258
                umull r0,r1,r0,r1
            add sp,#4
            pop {r2,r3,r4,r5,pc}
        fallback:
            mov r0,r4
            mov r1,r5
            add sp,#4
            pop {r2,r3,r4,r5,lr}
            push {r2,r3,r4,lr}
            ldrd r1,r0,[r0]
            b.w #269599056

.section .text.native_predicate
movw r0,#0xd9c0
        movt r0,#0xc24c
        ldrsh.w r1,[r0]
        push {r3,lr}
        mov r0,r1
        bl #282271744
        mov r2,r0
        pop {r3,lr}
        cmp r2,#0
        beq no
    context:
        movw r0,#0xc8fc
        movt r0,#0xc24c
        ldr r1,[r0]
        cmp r1,#3
        bne no
        movw r0,#0xc980
        movt r0,#0xc24c
        ldrb r1,[r0]
        cmp r1,#0
        bne no
        movw r0,#0xc790
        movt r0,#0xc24c
        ldrb r1,[r0]
        cmp r1,#0
        bne no
        mov r0,r2
        bx lr
    no:
        movs r0,#0
        bx lr

.section .text.native_rational
push {r2,r3,r4,r5,lr}
            sub sp,#4
            mov r4,r0
            mov r5,r1
            bl #282271872
            cbz r0,fallback
            movs r2,#10
 mul r0,r0,r2
 strd r0,r2,[r5]
            add sp,#4
            pop {r2,r3,r4,r5,pc}
        fallback:
            mov r0,r4
            mov r1,r5
            add sp,#4
            pop {r2,r3,r4,r5,lr}
            push {r2,r3,r4,lr}
            movw r2,#34184
 movt r2,#49536
 mov r4,r1
            b.w #270288790

.section .text.native_shoulder_index
push {r0-r3,r12,lr}
            mrs r3,apsr
            push {r3,r5}
            bl #268630508
            cmp r0,#0
            beq original
            mov r4,r0
            b done
        original:
            ldr r0,[sp,#8]
            ldrsb.w r4,[r0,#3]
        done:
            pop {r3,r5}
            msr apsr_nzcvqg,r3
            pop {r0-r3,r12,lr}
            b.w #0x1041e71e

.section .text.native_synchronize
movs r0,#0
            movs r1,#0
            bl #0x1012ec70
            bl #0x101308c2
            b.w #0x1012a69a

.section .text.native_synchronize_upstream
movs r0,#0
            movs r1,#0
            bl #0x1012ec70
            movs r0,#0
            bl #0x10090102
            b.w #0x1012a78a

.section .text.native_typed1308_writer_trace
push {r0-r3,r12,lr}
        mrs r3,apsr
        push {r3,r5}
        movw r3,#0x1308
        cmp r0,r3
        bne done
        cmp r1,#8
        bne done
        bl #268630388
        cbz r0,done
        ldr r1,[r0,#28]
        adds r1,#1
        str r1,[r0,#28]
        ldr r1,[sp,#16]
        ldrd r2,r3,[r1]
        strd r2,r3,[r0,#32]
        ldr r1,[sp,#28]
        str r1,[r0,#40]
        movs r2,#0
        str r2,[r0,#44]
        str r2,[r0,#48]
        movw r2,#0x06e3
        movt r2,#0x1017
        cmp r1,r2
        bne done
        ldr r1,[sp,#0x3c]
        str r1,[r0,#44]
        movw r2,#0x077d
        movt r2,#0x1017
        cmp r1,r2
        bne done
        ldr r1,[sp,#0x4c]
        str r1,[r0,#48]
    done:
        pop {r3,r5}
        msr apsr_nzcvqg,r3
        pop {r0-r3,r12,lr}
        push {r3,r4,r5,lr}
        mov r5,r2
        b.w #0x100703e8

.section .text.native_ui204_writer_trace
push {r0-r3,r12,lr}
        mrs r3,apsr
        push {r3,r5}
        cmp r2,#2
        bne done
        ldr r3,[r0,#4]
        movw r12,#0x204
        cmp r3,r12
        bne done
        ldr r3,[r0]
        movw r12,#0x20d
        cmp r3,r12
        bne done
        bl #268630388
        cbz r0,done
        ldr r1,[r0,#12]
        adds r1,#1
        str r1,[r0,#12]
        ldr r1,[sp,#12]
        ldrd r2,r3,[r1]
        strd r2,r3,[r0,#16]
        ldr r1,[sp,#28]
        str r1,[r0,#24]
    done:
        pop {r3,r5}
        msr apsr_nzcvqg,r3
        pop {r0-r3,r12,lr}
        b.w #0x101d7fea

.section .text.native_us
push {r2,r3,r4,r5,lr}
            sub sp,#4
            mov r4,r0
            mov r5,r1
            bl #282271872
            cbz r0,fallback
            movw r1,#16960
                movt r1,#15
                umull r0,r1,r0,r1
            add sp,#4
            pop {r2,r3,r4,r5,pc}
        fallback:
            mov r0,r4
            mov r1,r5
            add sp,#4
            pop {r2,r3,r4,r5,lr}
            push {r2,r3,r4,lr}
            ldrd r1,r0,[r0]
            b.w #270289012

.section .text.resident_active
push {r4,lr}
bl 0x10d32300
cmp r0,#0
beq.w absent
ldr r1,[r0]
cmp r1,#1
bne.w absent
ldr r1,[r0,#16]
cmp r1,#1
bne.w absent
ldr r0,[r0,#8]
cmp r0,#0
beq.w absent
ldr.w r1,[r0,#0xf00]
cmp r1,#1
bne.w absent
dmb sy
pop {r4,pc}
absent:
movs r0,#0
pop {r4,pc}

.section .text.resident_crc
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

.section .text.resident_getter
push {r4,lr}
mov r4,r0
bl 0x10d32900
cmp r0,#0
mov r0,r4
pop {r4,lr}
beq.w fallback
b.w 268630204
fallback:
cmp r0,#0
beq.w no_count
movs r1,#112
str r1,[r0]
no_count:
movw r0,#0x6920
movt r0,#0xc181
bx lr

.section .text.resident_helper
push {r4,lr}
sub sp,#24
movs r0,#0
str r0,[sp,#4]
str r0,[sp,#8]
str r0,[sp,#12]
str r0,[sp,#16]
str r0,[sp,#20]
bl 0x10d32300
cmp r0,#0
beq.w logged
mov r4,r0
movw r1,#63192
movt r1,#4098
bl 0x10d32500
str r0,[sp,#4]
bl 0x10d32300
cmp r0,r4
bne.w logged
ldr r0,[r4]
cmp r0,#1
bne.w logged
movw r1,#63224
movt r1,#4098
ldr r12,[r4,#4]
mov r0,r4
blx r12
str r0,[sp,#8]
str r1,[sp,#12]
str r2,[sp,#16]
str r3,[sp,#20]
logged:
movw r0,#22065
 movt r0,#19525
str r0,[sp]
mov r0,sp
movs r1,#24
movw r2,#63256
movt r2,#4098
bl 270201710
add sp,#24
pop {r4,pc}

.section .text.resident_legal
cmp r6,#10
        bhs original_row
        push {r0-r3,r12,lr}
        bl 282274048
        cmp r0,#0
        pop {r0-r3,r12,lr}
        beq skip
        cmp r3,#0
        bne skip
        ldr r7,[sp,#0x98]
        ldrb.w r5,[r7,#0xa4]
        cmp r5,#0
        bne skip
        ldr.w r5,[r7,#0xb8]
        cmp r5,#3
        bne skip
        ldr r5,[r1,#0xc]
        ldr.w r7,[r8,r6,lsl #3]
        str.w r7,[r4,r5,lsl #2]
        adds r5,#1
        str r5,[r1,#0xc]
        b.w #0x101509a6
    original_row:
        add.w r5,r8,r6,lsl #3
        b.w #0x10150942
    skip:
        b.w #0x101509a6

.section .text.resident_lookup
movw r3,#0x8798
movt r3,#0xc1f8
ldr r0,[r3]
movw r1,#0
movt r1,#0xc970
cmp r0,r1
blo.w absent
movw r1,#13376
 movt r1,#52277
cmp r0,r1
bhi.w absent
tst r0,#63
bne.w absent
movw r2,#52096
 movt r2,#10
add r2,r2,r0
movw r1,#0xd938
movt r1,#0xc18f
ldr r1,[r1]
add.w r12,r2,#64
cmp r1,r12
blo.w absent
ldr r1,[r2]
movw r12,#22065
 movt r12,#19525
cmp r1,r12
bne.w absent
ldr r1,[r2,#8]
cmp r1,r0
bne.w absent
ldr r1,[r3]
cmp r1,r0
bne.w absent
dmb sy
add r0,r2,#32
bx lr
absent:
movs r0,#0
bx lr

.section .text.resident_match_bridge
push {r0,r4,lr}
sub sp,#4
bl 0x10d32900
cmp r0,#0
beq.w absent
addw r12,r0,#896
orr r12,r12,#1
ldr r0,[sp,#4]
blx r12
add sp,#8
pop {r4,pc}
absent:
movs r0,#0
add sp,#8
pop {r4,pc}

.section .text.resident_ptp
push {r0-r3,r12,lr}
bl 0x10d32900
cmp r0,#0
bne.w native
ldr r0,[sp]
movw r1,#37856
movt r1,#4
cmp r0,r1
bls native
movw r1,#21568
movt r1,#137
cmp r0,r1
bhi.w native
pop {r0-r3,r12,lr}
movw r0,#0x201c
bx lr
native:
pop {r0-r3,r12,lr}
push.w {r4-r12,lr}
b.w 271783492

.section .text.resident_readback_guard
push {r1-r3,r12}
            mrs r3,apsr
            push {r3,lr}
            mvn r1,#0x80000000
            cmp r0,r1
            bne done
            ldr r1,[sp,#0x210]
            cmp r1,#0
            bne done
            ldr r1,[sp,#0x214]
            push {r0,r12}
            mov r0,r1
            bl #268631536
            cmp r0,#0
            pop {r0,r12}
            beq done
        new_slot:
            ldr r1,[sp,#0x208]
            cmp r1,#112
            bne done
            movs r0,#3
        done:
            pop {r3,lr}
            msr apsr_nzcvqg,r3
            pop {r1-r3,r12}
            str r0,[r5]
            add.w r0,r4,r0,lsl #4
            b.w #0x1012ed94

.section .text.resident_slot_bridge
push {r0,r4,lr}
sub sp,#4
bl 0x10d32900
cmp r0,#0
beq.w absent
addw r12,r0,#768
orr r12,r12,#1
ldr r0,[sp,#4]
blx r12
add sp,#8
pop {r4,pc}
absent:
movs r0,#0
add sp,#8
pop {r4,pc}

.section .text.resident_unconditional_slot
movw r2,#7936
 movt r2,#4307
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

.section .text.resident_version
push {r0-r5,r12,lr}
mrs r4,apsr
bl 270201780
bl 282273792
bl 268631620
msr apsr_nzcvqg,r4
pop {r0-r5,r12,lr}
b.w 270773536

.section .text.bridges
.word RESOLVE
.word ENSURE
.word ON
.word OFF
.word START
.word STOP
.word TASK_BRIDGE
.word PRODUCER
.word RESET
RESOLVE:
push {r4,lr}
mov r4,r0
bl 0x10d32300
cmp r0,#0
beq.w no
ldr r1,[r0]
cmp r1,#1
bne.w no
ldr r1,[r0,#16]
cmp r1,#1
bne.w no
ldr r1,[r0,#8]
cmp r1,#0
beq.w no
ldr.w r2,[r1,#0xf08]
movw r3,#17475
movt r3,#12621
cmp r2,r3
bne.w no
ldr.w r2,[r1,#0xf0c]
movw r3,#4115
movt r3,#896
cmp r2,r3
bne.w no
addw r2,r1,#0xf10
ldr r0,[r2,r4,lsl #2]
cmp r0,#4096
blo.w no
movw r2,#8190
cmp r0,r2
bhi.w no
tst r0,#1
bne.w no
add r0,r1
orr r0,r0,#1
pop {r4,pc}
no:
movs r0,#0
pop {r4,pc}
ON:
push {r4,lr}
movs r0,#1
bl 0x1002e8c8
bl ENSURE
movs r0,#0
pop {r4,pc}
ENSURE:
sub sp,#40
stmia sp,{r0-r3,r12,lr}
mrs r3,apsr
str r3,[sp,#24]
movs r0,#1
bl RESOLVE
cmp r0,#0
bne.w ENSURE_found
adr.w r0,ENSURE_fallback
orr r0,r0,#1
ENSURE_found:
str r0,[sp,#36]
ldr r3,[sp,#24]
msr apsr_nzcvqg,r3
ldmia sp!,{r0-r3,r12,lr}
add sp,#12
pop {pc}
OFF:
sub sp,#40
stmia sp,{r0-r3,r12,lr}
mrs r3,apsr
str r3,[sp,#24]
movs r0,#3
bl RESOLVE
cmp r0,#0
bne.w OFF_found
adr.w r0,OFF_fallback
orr r0,r0,#1
OFF_found:
str r0,[sp,#36]
ldr r3,[sp,#24]
msr apsr_nzcvqg,r3
ldmia sp!,{r0-r3,r12,lr}
add sp,#12
pop {pc}
START:
sub sp,#40
stmia sp,{r0-r3,r12,lr}
mrs r3,apsr
str r3,[sp,#24]
movs r0,#6
bl RESOLVE
cmp r0,#0
bne.w START_found
adr.w r0,START_fallback
orr r0,r0,#1
START_found:
str r0,[sp,#36]
ldr r3,[sp,#24]
msr apsr_nzcvqg,r3
ldmia sp!,{r0-r3,r12,lr}
add sp,#12
pop {pc}
STOP:
sub sp,#40
stmia sp,{r0-r3,r12,lr}
mrs r3,apsr
str r3,[sp,#24]
movs r0,#7
bl RESOLVE
cmp r0,#0
bne.w STOP_found
adr.w r0,STOP_fallback
orr r0,r0,#1
STOP_found:
str r0,[sp,#36]
ldr r3,[sp,#24]
msr apsr_nzcvqg,r3
ldmia sp!,{r0-r3,r12,lr}
add sp,#12
pop {pc}
TASK_BRIDGE:
sub sp,#40
stmia sp,{r0-r3,r12,lr}
mrs r3,apsr
str r3,[sp,#24]
movs r0,#11
bl RESOLVE
cmp r0,#0
bne.w TASK_BRIDGE_found
adr.w r0,TASK_BRIDGE_fallback
orr r0,r0,#1
TASK_BRIDGE_found:
str r0,[sp,#36]
ldr r3,[sp,#24]
msr apsr_nzcvqg,r3
ldmia sp!,{r0-r3,r12,lr}
add sp,#12
pop {pc}
PRODUCER:
sub sp,#40
stmia sp,{r0-r3,r12,lr}
mrs r3,apsr
str r3,[sp,#24]
movs r0,#12
bl RESOLVE
cmp r0,#0
bne.w PRODUCER_found
adr.w r0,PRODUCER_fallback
orr r0,r0,#1
PRODUCER_found:
str r0,[sp,#36]
ldr r3,[sp,#24]
msr apsr_nzcvqg,r3
ldmia sp!,{r0-r3,r12,lr}
add sp,#12
pop {pc}
RESET:
sub sp,#40
stmia sp,{r0-r3,r12,lr}
mrs r3,apsr
str r3,[sp,#24]
movs r0,#13
bl RESOLVE
cmp r0,#0
bne.w RESET_found
adr.w r0,RESET_fallback
orr r0,r0,#1
RESET_found:
str r0,[sp,#36]
ldr r3,[sp,#24]
msr apsr_nzcvqg,r3
ldmia sp!,{r0-r3,r12,lr}
add sp,#12
pop {pc}
ENSURE_fallback:
bx lr
OFF_fallback:
movs r0,#0
b.w 0x1002e8c8
START_fallback:
b.w 0x1010efd4
STOP_fallback:
b.w 0x1010efe8
TASK_BRIDGE_fallback:
ldr r0,[sp,#24]
cbnz r0,TASK_send
b.w 0x1042d542
TASK_send:
b.w 0x1042d53e
PRODUCER_fallback:
b.w 0x10d32a00
RESET_fallback:
push {r0-r3,r12,lr}
b.w 0x1002f73c

.section .text.wrappers
.word WRAP_STAGE0
.word WRAP_STAGE2
WRAP_STAGE0:
push {r4,lr}
bl 0x1017aee8
push {r0-r3,r12,lr}
mrs r3,apsr
push {r3,r4}
movs r0,#15
bl 0x10d49728
cmp r0,#0
beq.w WRAP_STAGE0_done
blx r0
WRAP_STAGE0_done:
pop {r3,r4}
msr apsr_nzcvqg,r3
pop {r0-r3,r12,lr}
pop {r4,pc}
WRAP_STAGE2:
push {r4,lr}
bl 0x1017aee8
push {r0-r3,r12,lr}
mrs r3,apsr
push {r3,r4}
movs r0,#16
bl 0x10d49728
cmp r0,#0
beq.w WRAP_STAGE2_done
blx r0
WRAP_STAGE2_done:
pop {r3,r4}
msr apsr_nzcvqg,r3
pop {r0-r3,r12,lr}
pop {r4,pc}

.section .text.slow_loader
// Resident code loader: r0=stable32B descriptor, r1=path. Serialized caller.
// Descriptor: ready,entry,code,raw,loaded,loading,generation,error.
// Retains validated executable allocation until shutdown; does not call entry.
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
bl 271047474
cmp r0,#0
bmi.w failed
mov r6,r0
mov r0,r6
movs r1,#0
movs r2,#2
add r3,sp,#32
mov.w r12,#-1
str r12,[r3]
bl 271047686
cmp r0,#1
bne.w failed
ldr r0,[sp,#32]
cmp r0,#34
blo.w failed
movw r1,#12320
cmp r0,r1
bhi.w failed
str r0,[sp,#36]
mov r0,r6
movs r1,#0
movs r2,#0
add r3,sp,#32
mov.w r12,#-1
str r12,[r3]
bl 271047686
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
bl 271047592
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
movw r1,#12288
cmp r9,r1
bne.w failed
movw r1,#12288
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
bl 269896260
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
bl 271047592
cmp r0,#0
bmi.w failed
ldr r0,[sp,#32]
mov r1,r9
cmp r0,r1
bne.w failed
mov r0,r6
bl 271047516
mov.w r6,#-1
cmp r0,#0
bmi.w failed
mov r0,sp
movs r1,#32
movs r2,#0
bl 0x10d32400
mov r2,r0
mov r0,r8
mov r1,r9
bl 0x10d32400
ldr r1,[sp,#40]
cmp r0,r1
bne.w failed
ldr.w r0,[r8,#0xf04]
movw r1,#22065
 movt r1,#19525
cmp r0,r1
bne.w failed
ldr.w r0,[r8,#0xf08]
movw r1,#17475
movt r1,#12621
cmp r0,r1
bne.w failed
ldr.w r0,[r8,#0xf0c]
movw r1,#4115
movt r1,#896
cmp r0,r1
bne.w failed
addw r0,r8,#0xf10
movs r1,#17
extension_exports:
ldr r2,[r0],#4
cmp r2,#4096
blo.w failed
movw r3,#8190
cmp r2,r3
bhi.w failed
tst r2,#1
bne.w failed
subs r1,#1
bne.w extension_exports

movw r0,#8192
add r0,r8
ldr r1,[r0]
movw r2,#18771
movt r2,#12629
cmp r1,r2
bne failed
ldr r1,[r0,#4]
movw r2,#22730
movt r2,#60681
cmp r1,r2
bne failed
ldr r1,[r0,#8]
cmp r1,#6
bne failed
ldr r1,[r0,#12]
cmp r1,#1536
bne failed
adds r0,#16
movs r1,#6
ui_exports:
ldr r2,[r0],#4
cmp r2,#8192
blo failed
movw r3,#12286
cmp r2,r3
bhi failed
tst r2,#1
bne failed
subs r1,#1
bne ui_exports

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
bl 0x10d32300
cmp r0,r4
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
b.w returned
failed:
cmp r6,#0
bmi.w free_failed
mov r0,r6
bl 271047516
mov.w r6,#-1
free_failed:
cmp r7,#0
beq.w marked_failed
mov r0,r7
bl 269896278
marked_failed:
bl 0x10d32300
cmp r0,r4
bne.w unavailable
movs r0,#0
str r0,[r4,#20]
movs r1,#1
str r1,[r4,#28]
b.w returned
busy:
movs r0,#2
b.w returned
unavailable:
movs r0,#0
returned:
add sp,#60
pop.w {r4-r11,pc}

.section .text.shoulder
push {r0-r7,r12,lr}
movw r0,#51732
 movt r0,#49740
ldr r0,[r0]
cmp r0,#1
bls original
movw r0,#55744
 movt r0,#49740
ldr r0,[r0]
bl 282271744
cbz r0,original
mov r3,r1
movs r1,#1
strb r1,[r4,#7]
movs r1,#0
strb r1,[r4,#8]
hundred_loop:
cmp r3,#100
blo.w hundred_done
subs r3,r3,#100
adds r1,r1,#1
b hundred_loop
hundred_done:
cmp r1,#0
bne.w hundreds
movs r1,#255
hundreds:
strb r1,[r4,#9]
movs r1,#0
ten_loop:
cmp r3,#10
blo.w ten_done
subs r3,r3,#10
adds r1,r1,#1
b ten_loop
ten_done:
strb r1,[r4,#10]
strb r3,[r4,#11]
movs r1,#11
strb r1,[r4,#12]
movs r1,#0
strb r1,[r4,#13]
movs r0,#2
bl 0x1053BBCE
adds r1,r0,#1
beq.w third
cbz r0,third
movs r1,#1
strb r1,[r4,#5]
third:
movs r0,#3
bl 0x1053BBCE
adds r1,r0,#1
beq.w success
cbz r0,success
movs r1,#1
strb r1,[r4,#6]
success:
pop {r0-r7,r12,lr}
mov.w r8,#1
b.w 0x1053B1C6
original:
pop {r0-r7,r12,lr}
bl 0x1053BBCE
b.w 0x1053B172

.section .text.match_tail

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
        movw r4,#7936
 movt r4,#4307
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
