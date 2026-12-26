    set p, 12              ; deadlines are 12 cycles apart
    set pins, 0
idle:
    wait tx                ; until the host sends a byte
    pull
    set x, 7               ; eight bits
    mov t, now
    add t, p
bit:
    wait t+
    set pins, 1            ; rise
    out y, 1               ; the next bit, lowest first
    jmp y--, one
    wait t+
    set pins, 0            ; a 0 falls after 12
    wait t+
    wait t+
    jmp next
one:
    wait t+
    wait t+
    wait t+
    set pins, 0            ; a 1 falls after 36
next:
    jmp x--, bit
    jmp idle
