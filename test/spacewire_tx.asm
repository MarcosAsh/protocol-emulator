; OUT0 Data, OUT2 Strobe. TX: bit count minus one, first data address.
; Memory: eight (Strobe, Data) pairs per word, low bit first.
    .side_set 1
    set pins, 0 side 0
    pull side 0
    mov y, osr side 0
    pull side 0
    mov x, osr side 0
    seek side 0 [1]
    out null, 16 side 0
; Keep the old Strobe until Data changes. Two jumps on either path.
from_low:
    out x, 1 side 0
    jmp x--, rise
    jmp low
rise:
    jmp high
from_high:
    out x, 1 side 1
    jmp x--, stay
    jmp low
stay:
    jmp high
; Each bit costs 5 + 2 + 1 + 2 + 2 cycles.
low:
    out pins, 1 side 0 [4]
    jmp y--, from_low
    halt side 0
high:
    out pins, 1 side 1 [4]
    jmp y--, from_high
    halt side 1
