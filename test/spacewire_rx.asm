; Synchronous loopback fixture. IN0 = Data, IN1 = Strobe. The initial NULL
; starts with a Strobe rise. TX supplies ceil(bits/8)-1. Drain RX as it runs.
    pull
    mov y, osr
    wait 1 pin 1 [4]
group:
    in pins, 2 [11]
    in pins, 2 [11]
    in pins, 2 [11]
    in pins, 2 [11]
    in pins, 2 [11]
    in pins, 2 [11]
    in pins, 2 [11]
    in pins, 2 [8]
    push
    jmp y--, group
    halt
