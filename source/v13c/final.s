.syntax unified
.cpu arm7tdmi
.thumb
.section .guard,"ax"
@ Only the 0x1652 formatter uses this entry. SP+52 is its caller's saved LR.
@ r6 bit 0 remains the ASCII selector. Bit 1 marks a cleared list window.
init:
    movs r6,#0
    ldr r0,[sp,#52]
    ldr r3,=0x08fbcee8
next:
    ldmia r3!,{r2}
    cmp r2,r0
    beq selected
    @ The sixth address ends at 08fbcf00.
    lsls r2,r3,#24
    bne next
route_done:
    b init+0x244
selected:
    ldr r0,=0x03001462
    ldrb r0,[r0]
    cmp r0,#0
    bne route_done
    movs r6,#2
    b route_done
.ltorg
.section .emit,"ax"
entry:
    push {r4-r7,lr}
    movs r4,r3
    .inst.n 0x4d0f  @ ldr r5,[pc,#60] at 0800133c reads 03000040 from 0800137c
    cmp r6,#2
    bhs entry+0xda   @ fast via 08001412, r2 still holds the glyph ID
    movs r0,#4
    ldrsb r6,[r5,r0]
    movs r0,#5
    ldrsb r1,[r5,r0]
    lsls r0,r6,#31
    bne entry+0x24
.section .mode,"ax"
    movs r0,#4
    ldrsb r6,[r5,r0]
    movs r0,#5
    ldrsb r1,[r5,r0]
    ldr r0,=0x08fbce45
    bx r0
.ltorg

.section .formatter,"ax"
formatted:
    @ Match print's 24-byte frame including two local words, not restored.
    push {r2-r6,lr}
    movs r4,r0
    b formatted-0x154
    b formatted+0x220

.section .ascii,"ax"
ascii:
    movs r1,#1
    ands r1,r6
    bl ascii+(0x4d90-0x15b4)

@ The title is already present in the six rendered rows.
.section .head,"ax"
.global from_row
.thumb_func
from_row:
  ldr r2,[sp,#16]
  ldr r1,=0x080cd859
  cmp r2,r1
  bne slow
  movs r1,r6
  subs r1,#4
  ldr r1,[r1]
  ldrh r2,[r1,#24]
  ldrh r3,[r1,#30]
  subs r2,r3
  cmp r2,#5
  bhi slow
  lsls r2,r2,#7
  ldr r1,=0x030000c4
  adds r0,r1,r2
  adds r0,#40
  movs r2,r1
  movs r1,#0
copy:
  ldrh r3,[r0,r1]
  strh r3,[r2,r1]
  adds r1,#2
  cmp r1,#20
  blo copy
  ldr r0,=0x03001461
  movs r3,#1
  strb r3,[r0]
  movs r1,#10
  ldr r3,=0xd010
trim:
  subs r1,#1
  lsls r0,r1,#1
  ldrh r0,[r2,r0]
  cmp r0,r3
  bne found
  cmp r1,#0
  bhi trim
  b slow
found:
  adds r1,#19
  strb r1,[r5,#4]
  ldr r0,=0x080cc571
  bx r0
slow:
  movs r0,r4
  bl from_row + 0x51c4
  ldr r3,=0x080cc569
  bx r3
.ltorg

@ Mode 0, cleared destination only. Expand four pixels at a time.
.section .draw,"ax"
.thumb_func
faster:
 cmp r4,#1
 beq draw_finish
 push {r4-r7}
 mov r0,r8
 push {r0}
 lsls r2,#5
 ldr r3,=0x080ddcc4
 adds r3,r2
 movs r0,#240
 muls r1,r0
 lsls r1,#3
 ldr r0,=0x03000560
 adds r0,r1
 lsls r1,r6,#1
 adds r1,r6
 lsrs r2,r1,#2
 lsls r2,#5
 adds r0,r2
 movs r4,#2
 tst r1,r4
 beq set_shift
 adds r0,#2
 movs r4,#30
set_shift:
 movs r2,#1
 ands r1,r2
 lsls r1,#1
 adds r1,#1
 mov r8,r1
 movs r1,r3
 ldr r2,=0x08fbcc58
 movs r3,#16
 movs r5,#30
row:
 ldrh r6,[r1]
 cmp r6,#0
 beq skip
 mov r7,r8
 lsls r6,r7
 movs r7,r6
 ands r7,r5
 ldrh r7,[r2,r7]
 ldrh r5,[r0]
 orrs r7,r5
 strh r7,[r0]
 movs r5,#30
 lsrs r7,r6,#4
 ands r7,r5
 ldrh r7,[r2,r7]
 strh r7,[r0,r4]
 lsrs r7,r6,#8
 ands r7,r5
 ldrh r7,[r2,r7]
 strh r7,[r0,#32]
 lsrs r6,#12
 ands r6,r5
 beq skip
 ldrh r7,[r2,r6]
 adds r6,r0,r4
 strh r7,[r6,#32]
skip:
 adds r0,#4
 adds r1,#2
 subs r3,#1
 beq exit_draw
 cmp r3,#8
 bne row
 movs r6,#232
 lsls r6,#2
 adds r0,r6
 b row
exit_draw:
 pop {r0}
 mov r8,r0
 pop {r4-r7}
draw_finish:
 ldr r0,=0x08001369
 bx r0
.ltorg

.section .decimal,"ax"
price:
 push {r0,r1,r4,r6}
 ldr r0,=0x03001468
 ldr r3,=0x20202020
 str r3,[r0]
 movs r3,#0
 strb r3,[r0,r1]
 adds r1,r0
 adds r0,#255
 ldr r4,=52429
 movs r6,#10
digit:
 @ exact for all unsigned 16-bit prices
 movs r3,r2
 muls r2,r4
 lsrs r2,r2,#19
 push {r2}
 muls r2,r6
 subs r3,r2
 adds r3,#48
 subs r1,#1
 strb r3,[r1]
 b price-0x2d0
.ltorg
.section .finish,"ax"
finish:
 adds r0,#1
 strb r3,[r0]
 pop {r2}
 cmp r2,#0
 beq done
 b finish+0x2d0+20
done:
 pop {r0,r2,r4,r6}
 ldr r1,=0x03001468
 ldr r3,=0x03001588
 adds r2,r1
 adds r2,#1
 str r2,[r3]
 ldr r3,=0x08001a11
 bx r3
.ltorg

.section .sale,"ax"
.balign 4
.global sale_mao, sale_narikiri

@ The caller already saved LR. Leave the normal item and gald updates intact.
sale_mao:
    bl confirm
    ldr r2, =0x080d11f1
    cmp r0, #0
    bne cancel
    ldr r0, [r6, #8]
    muls r0, r4
    lsrs r0, r0, #1
    ldr r1, =0x080d11f9
    b check_total

sale_narikiri:
    bl confirm
    ldr r2, =0x080d8f1d
    cmp r0, #0
    bne cancel
    movs r0, r5
    ldr r1, =0x080d8f05

check_total:
    ldr r3, =0x02002758
    ldr r3, [r3]
    adds r0, r0, r3
    ldr r3, =9999999
    cmp r0, r3
    bhi over_limit
    bx r1

over_limit:
    @ Reuse the shop error sound, then the shop's own cancellation path.
    mov lr, r2
    movs r0, #0x43
    ldr r3, =0x080dbecd
    bx r3
cancel:
    bx r2
confirm:
    ldr r3, =0x080d1965
    bx r3
.ltorg

.section .unit,"ax"
.global unit
unit:
    @ Keep half-gald precision until the quantity is known.
    beq sell
    lsls r7, r7, #1
sell:
    lsrs r0, r7, #1

.section .total,"ax"
.global total
total:
    ldr r0, [r0, r6]
    bl total - (0xd164e - 0x1660)
    movs r0, #12
    movs r1, #1
    bl total - (0xd164e - 0x1674)
     .inst.n 0x4809  @ ldr r0, [pc, #36], original 0x080d1684 literal
    adds r1, r5, #0
    bl total - (0xd164e - 0x1660)
    adds r0, r5, #0
    muls r0, r7
    lsrs r0, r0, #1
