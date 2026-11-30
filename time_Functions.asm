


define(fp, x29)
define(lr, x30)

    .data

fmt_mochi: .string "A wild Mochi the Panda appeared\nThis Panda looks hungry, feed it some food by pressing 1 as fast as you can!\n" 
fmt_mochi_in: .string "%ld"
fmt_mochi_wrong: .string "Wrong Button\n"
fmt_mochi_e: .string "Feed Mochi\n"
fmt_mochi_end: .string "Mochi the panda is now satisfied\nAs a reward, mochi has increased your hp by %d\n "

.bss 
.balign 8
start_time:   .skip 16
end_time:      .skip 16


.text
.global get_time, event




//x0 will store the the .bss address either start time or end time 
get_time:
    stp     fp, lr, [sp, -16]!
    mov     x1, x0
    mov     fp, sp
    mov     x0, #1    
    mov     x8, #113
    svc     0
    ldp     fp, lr, [sp], 16
    ret


//x0 location of the struct
event: 
    stp     fp, lr, [sp, -48]!
    str     x28, [sp, 16]
    str     x27, [sp, 24]
    str     x26, [sp, 32]
    str     x25, [sp, 40]
    mov x28, x0 //now has location of hte struct
    add x28, x28, #20 //now is pointing to max hp 
    mov x27, #0 //number to add to hp 
    ldr x0, =fmt_mochi
    bl printf
    ldr x0, =start_time
    bl get_time
    ldr x26, [x1]
event_loop: 
    ldr x0, =fmt_mochi_e
    bl printf
    ldr x0, =end_time
    bl get_time
    ldr x25, [x1]
    sub x2, x25,x26
    cmp x2, #10
    b.ge event_end

    ldr x0, =fmt_mochi_in
    bl scanf
    cmp x0, #1
    b.eq event_loop_sucess
    bl clear_input
    ldr x0, =fmt_mochi_wrong
    bl printf 
    b event_end
event_loop_sucess:
    add x27, x27, #1//added one to hp 
    b event_loop
event_end: 
    mov     w26, w27
    ldr     w2, [x28]
    add     w27, w27, w2
    str     w27, [x28]
    ldr     x0, =fmt_mochi_end
    mov     w1, w26
    bl printf
    ldr     x28, [sp, 16]
    ldr     x27, [sp, 24]
    ldr     x26, [sp, 32]
    ldr     x25, [sp, 40]
    ldp     fp, lr, [sp], 48
    ret
