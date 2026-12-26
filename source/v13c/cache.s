.syntax unified
.cpu arm7tdmi
.thumb

@ Preserve the original entry/exit addresses, stack and non-list callbacks.
.section .dispatch,"ax"
    ldr r3,[r0,#20]
    adr r2,callbacks
loop:
    ldmia r2!,{r1}
    cmp r1,#0
    beq resume
    cmp r1,r3
    bne loop
    ldr r3,=0x51b34ac7
    str r3,[sp,#56]
resume:
    ldr r3,=0x08004491
    bx r3
.balign 4
callbacks:
    .word 0x080cadd1,0x080cd7d5,0x080d3291,0x080cea89
    .word 0x080d9075,0x080d95ad,0x080d17ad,0x080d17c1,0
.ltorg

@ Shared stream entry. Skip the slow search while the next bit is clear.
.section .quick,"ax"
.thumb_func
item_quick:
    mov r2,r10
.thumb_func
quick:
    cmp r2,r10
    bne slow
    ldr r3,[r2]
    cmp r3,#1
    bne slow
    push {r4-r6}
    ldr r3,[r2,#56]
    ldr r4,=0x51b34ac7
    cmp r3,r4
    bne occupied
    ldr r6,[r2,#20]
    cmp r6,#126
    bhs occupied
    movs r3,r6
    subs r3,#62
    cmp r3,#4
    bls occupied
    lsrs r3,r6,#3
    adds r3,r2
    ldrb r4,[r3,#4]
    movs r5,#7
    ands r5,r6
    movs r2,#1
    lsls r2,r5
    tst r4,r2
    bne occupied
    orrs r4,r2
    strb r4,[r3,#4]
    mov r2,r10
    adds r1,r6,#1
    str r1,[r2,#20]
    adds r6,#0x70
    ldr r1,=0x03000054
    ldr r1,[r1]
    lsls r2,r6,#5
    adds r1,r2
    ldmia r0!,{r2-r5}
    stmia r1!,{r2-r5}
    ldmia r0!,{r2-r5}
    stmia r1!,{r2-r5}
    ldr r0,=0x03000058
    ldr r0,[r0]
    adds r0,r6
    pop {r4-r6}
    bx lr
occupied:
    pop {r4-r6}
    mov r2,r10
slow:
    ldr r3,=0x08fbbf71
    bx r3
.ltorg

@ Entry via v1.3b cache_context_enter. [sp]=cell, [sp+4]=context.
@ The marker is checked by each shared caller. A local context has only 20 bytes.
.section .cache,"ax"
    movs r4,r0
    adds r7,r2,#4
    ldr r0,=0x03000054
    ldr r5,[r0]
    cmp r2,r10
    beq shared
    movs r0,r4
    movs r1,r5
    bl lookup
    cmp r0,#0xee
    blo hit
shared:
    ldr r0,[sp,#4]
    ldr r0,[r0]
    cmp r0,#0
    beq refresh
    movs r1,#0
    str r1,[sp,#8]
    b ready
refresh:
    movs r0,#1
    str r0,[sp,#8]
    ldr r1,[sp]
    bl protect
    ldr r1,[sp,#4]
    str r0,[r1]
ready:
    cmp r0,#2
    bne allocate
    movs r0,r4
    movs r1,r5
    bl lookup
    cmp r0,#0xee
    blo done
allocate:
    movs r6,#0
    ldr r3,[sp,#4]
    cmp r3,r10
    bne local
    @ A 20-byte local context can alias the incoming r10. Never use its +20.
    ldr r0,[r3,#56]
    ldr r1,=0x51b34ac7
    cmp r0,r1
    bne local
    ldr r0,[sp,#8]
    cmp r0,#0
    bne scan
    ldr r6,[r3,#20]
    cmp r6,#126
    bhs exhausted
    b scan
local:
    movs r3,#0
scan:
    movs r0,r6
    subs r0,#62
    cmp r0,#4
    bhi usable
    movs r6,#67
usable:
    lsrs r1,r6,#3
    ldrb r0,[r7,r1]
    cmp r0,#255
    bne bit
    adds r1,#1
    lsls r6,r1,#3
    b advance
bit:
    movs r2,#7
    ands r2,r6
    movs r1,#1
    lsls r1,r2
    tst r0,r1
    beq free
    adds r6,#1
advance:
    cmp r6,#126
    blo scan
exhausted:
    ldr r0,[sp,#8]
    cmp r0,#0
    beq refresh
    movs r0,#0x2f
    b done
free:
    orrs r0,r1
    lsrs r1,r6,#3
    strb r0,[r7,r1]
    cmp r3,#0
    beq upload
    adds r0,r6,#1
    str r0,[r3,#20]
upload:
    adds r6,#0x70
    lsls r0,r6,#5
    adds r0,r5
    ldmia r4!,{r1-r3,r5}
    stmia r0!,{r1-r3,r5}
    ldmia r4!,{r1-r3,r5}
    stmia r0!,{r1-r3,r5}
    movs r0,r6
    b done
hit:
    ldr r1,[sp,#4]
    ldr r1,[r1]
    cmp r1,#0
    beq done
pin:
    movs r6,r0
    subs r6,#0x70
    lsrs r1,r6,#3
    movs r2,#7
    ands r6,r2
    movs r2,#1
    lsls r2,r6
    ldrb r3,[r7,r1]
    orrs r3,r2
    strb r3,[r7,r1]
done:
    ldr r1,=0x03000058
    ldr r1,[r1]
    adds r0,r1
    add sp,#12
    pop {r4-r7,pc}
.ltorg

@ r7 = 128-bit bitmap. Never lend AE..B2 (marks, D-pad, L and R).
.section .protect,"ax"
.thumb_func
protect:
    push {r4-r6,lr}
    movs r4,r1
    movs r0,#0
    str r0,[r7]
    str r0,[r7,#12]
    movs r1,#3
    lsls r1,#30
    str r1,[r7,#4]
    movs r1,#7
    str r1,[r7,#8]
    ldr r0,=0x03000050
    ldr r6,[r0,#8]
    adds r6,#0x70
    adds r0,#16
    ldr r5,=0x03c003c0
    bl pin_map
    mov r0,r10
    adds r0,#4
    cmp r0,r7
    bne count
    @ The game disables all backgrounds during the encyclopedia scene reset.
    movs r0,#4
    lsls r0,#24
    ldrh r0,[r0]
    cmp r0,#0x60
    beq count
    ldr r0,=0x03000050
    ldr r0,[r0]
    ldr r1,=0x0600f800
    cmp r0,r1
    bne count
    bl pin_map
count:
    @ Six rows use at most 60 transient slots in the admitted lists.
    ldr r0,[r7,#12]
    ldr r1,[r7,#8]
    subs r1,#7
    orrs r0,r1
    bne tally
    ldrb r0,[r7,#7]
    cmp r0,#0xc0
    beq low
tally:
    movs r0,#0
    movs r1,#12
word:
    ldr r2,[r7,r1]
    cmp r2,#0
    beq skip
more:
    adds r0,#1
    subs r3,r2,#1
    ands r2,r3
    bne more
skip:
    subs r1,#4
    bpl word
    cmp r0,#66
    blo low
    movs r0,#2
    pop {r4-r6,pc}
low:
    movs r0,#1
    pop {r4-r6,pc}
.ltorg

@ In pressure mode, ignore unreferenced stale copies. Only a live match saves a slot.
.section .match,"ax"
.thumb_func
lookup:
    push {r4-r6,lr}
    movs r4,r0
    movs r5,r1
    movs r6,#0x70
slot:
    lsls r0,r6,#5
    adds r0,r5
    .irp off,12,16,8,20,4,24,0,28
    ldr r1,[r0,#\off]
    ldr r2,[r4,#\off]
    cmp r1,r2
    bne next
    .endr
    subs r1,r7,#4
    ldr r1,[r1]
    cmp r1,#2
    bne found
    movs r1,r6
    subs r1,#0x70
    lsrs r2,r1,#3
    ldrb r2,[r7,r2]
    movs r3,#7
    ands r1,r3
    lsrs r2,r1
    lsls r2,#31
    bne found
next:
    adds r6,#1
    cmp r6,#0xae
    bne no_gap
    adds r6,#5
no_gap:
    cmp r6,#0xee
    blo slot
found:
    movs r0,r6
    pop {r4-r6,pc}

.section .half,"ax"
.thumb_func
copy_half:
    .irp off,0,4,8,12,16,20,24,28
    ldrh r4,[r0,#\off]
    strh r4,[r1,#\off]
    .endr
    bx lr

.section .map,"ax"

.thumb_func
pin_map:
    push {r4-r6,lr}
    @ With no tile offset every cache ID has bit 6 or 7 set.
    cmp r6,#0x70
    bne mask_ready
    ldr r5,=0x00c000c0
mask_ready:
    movs r3,#5
    lsls r3,#8
    adds r3,r0
    mov lr,r3
    mov r12,r4
pin_pair:
    ldmia r0!,{r1-r4}
    orrs r1,r2
    orrs r3,r4
    orrs r1,r3
    tst r1,r5
    bne check_group
next_group:
    cmp r0,lr
    blo pin_pair
    b pin_done
check_group:
    subs r0,#16
pin_word:
    ldr r1,[r0]
    tst r1,r5
    beq zero_pair
    cmp r6,#0x70
    bne pin_single
    movs r2,r1
    lsrs r2,#16
    ands r2,r1
    lsls r2,#23
    bmi zero_pair
pin_single:
    cmp r0,r12
    beq next_pin
    ldrh r1,[r0]
    lsls r1,#22
    lsrs r1,#22
    subs r1,r6
    cmp r1,#0x7d
    bhi next_pin
    lsrs r2,r1,#3
    movs r3,#7
    ands r1,r3
    movs r3,#1
    lsls r3,r1
    ldrb r1,[r7,r2]
    orrs r1,r3
    strb r1,[r7,r2]
next_pin:
    adds r0,#2
    lsls r1,r0,#30
    bmi pin_single
    b tail
zero_pair:
    adds r0,#4
tail:
    lsls r1,r0,#28
    bne pin_word
    b next_group
pin_done:
    pop {r4-r6,pc}
.ltorg

.section .clear,"ax"
.thumb_func
clear_cells:
    subs r1,r7,r3
    cmp r1,#8
    blo tail_cells
block:
    .irp off,0,2,4,6,8,10,12,14
    strh r6,[r0,#\off]
    .endr
    adds r0,#16
    subs r1,#8
    cmp r1,#8
    bhs block
tail_cells:
    cmp r1,#0
    beq cleared
cell:
    strh r6,[r0]
    adds r0,#2
    subs r1,#1
    bne cell
cleared:
    movs r3,r7
    bx lr

@ 08006614 returns a nibble. Keep the two columns and formatter scratch.
.section .quantity,"ax"
    ldr r1,=0x03001468
    ldr r2,=0x03001568
    movs r3,#32
    cmp r0,#10
    blo ones
    subs r0,#10
    movs r3,#49
    strb r3,[r2,#1]
ones:
    adds r0,#48
    strb r0,[r2]
    strb r3,[r1]
    strb r0,[r1,#1]
    movs r0,#0
    strb r0,[r1,#2]
    adds r3,r1,#3
    str r3,[r2,#32]
    movs r0,r5
    ldr r3,=0x08001a11
    bl draw
    pop {r4-r6}
    pop {r0}
    bx r0
draw:
    bx r3
.ltorg
