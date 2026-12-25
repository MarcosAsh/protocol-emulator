module sram_macro (
    clock,
    men,
    wen,
    ren,
    addr,
    din,
    bm,
    dout
);

    input clock;
    input men;
    input wen;
    input ren;
    input [8:0] addr;
    input [15:0] din;
    input [15:0] bm;
    output [15:0] dout;

    wire [15:0] signal_const;
    wire [8:0] signal_const_2;
    wire gnd;
    wire [15:0] signal_wire;
    wire vdd;
    wire [15:0] signal_wire_1;
    wire [8:0] signal_wire_2;
    wire signal_wire_3;
    wire signal_wire_4;
    wire signal_wire_5;
    wire signal_wire_6;
    wire [15:0] signal_inst;
    wire [15:0] signal_wire_7;
    assign signal_const = 16'b0000000000000000;
    assign signal_const_2 = 9'b000000000;
    assign gnd = 1'b0;
    assign signal_wire = bm;
    assign vdd = 1'b1;
    assign signal_wire_1 = din;
    assign signal_wire_2 = addr;
    assign signal_wire_3 = ren;
    assign signal_wire_4 = wen;
    assign signal_wire_5 = men;
    assign signal_wire_6 = clock;
    RM_IHPSG13_1P_512x16_c2_bm_bist
        sram
        ( .A_CLK(signal_wire_6),
          .A_MEN(signal_wire_5),
          .A_WEN(signal_wire_4),
          .A_REN(signal_wire_3),
          .A_ADDR(signal_wire_2),
          .A_DIN(signal_wire_1),
          .A_DLY(vdd),
          .A_BM(signal_wire),
          .A_BIST_CLK(gnd),
          .A_BIST_EN(gnd),
          .A_BIST_MEN(gnd),
          .A_BIST_WEN(gnd),
          .A_BIST_REN(gnd),
          .A_BIST_ADDR(signal_const_2),
          .A_BIST_DIN(signal_const),
          .A_BIST_BM(signal_const),
          .A_DOUT(signal_inst[15:0]) );
    assign signal_wire_7 = signal_inst;
    assign dout = signal_wire_7;

endmodule
module host_fifo (
    clock,
    clear,
    push$valid,
    push$value,
    pop,
    flush,
    head,
    level,
    empty,
    full
);

    input clock;
    input clear;
    input push$valid;
    input [15:0] push$value;
    input pop;
    input flush;
    output [15:0] head;
    output [3:0] level;
    output empty;
    output full;

    wire [3:0] signal_select;
    wire signal_or;
    wire [15:0] signal_const;
    reg [15:0] data_before_collision;
    wire [15:0] signal_wire;
    (* RAM_STYLE="block" *)
    reg [15:0] signal_multiport_mem[0:15];
    wire [15:0] signal_mem_read_port;
    reg [15:0] ram_rbw_data;
    wire [3:0] signal_const_1;
    wire [3:0] signal_const_2;
    wire [3:0] READ_ADDRESS_NEXT;
    (* extract_reset="FALSE" *)
    reg [3:0] READ_ADDRESS;
    wire [3:0] signal_wire_1;
    wire signal_and;
    wire [3:0] RA;
    wire [3:0] WRITE_ADDRESS_NEXT;
    (* extract_reset="FALSE" *)
    reg [3:0] WRITE_ADDRESS;
    wire [3:0] signal_wire_2;
    wire signal_eq;
    wire signal_not;
    wire signal_and_1;
    wire signal_xor;
    wire signal_const_5;
    wire [4:0] signal_const_6;
    wire signal_lt;
    reg used_gt_one;
    wire signal_or_1;
    wire signal_and_2;
    wire signal_and_3;
    reg collision;
    wire [15:0] memory;
    wire signal_xor_1;
    wire signal_eq_1;
    reg used_is_one;
    wire signal_and_4;
    wire signal_and_5;
    wire [4:0] signal_const_10;
    wire [4:0] signal_const_11;
    wire [4:0] signal_sub;
    reg [4:0] USED_MINUS_1 = 5'b11111;
    wire [4:0] signal_wire_3;
    wire [4:0] signal_add;
    reg [4:0] USED_PLUS_1 = 5'b00001;
    wire [4:0] signal_wire_4;
    wire [4:0] signal_mux;
    reg [4:0] USED;
    wire [4:0] signal_wire_5;
    wire [4:0] signal_const_17;
    wire signal_eq_2;
    reg full_0;
    wire signal_wire_6;
    wire signal_wire_7;
    wire signal_not_1;
    wire signal_not_2;
    wire signal_wire_8;
    wire signal_wire_9;
    wire signal_or_2;
    wire signal_wire_10;
    wire [4:0] signal_const_19;
    wire signal_lt_1;
    wire signal_not_3;
    reg nearly_full;
    wire signal_and_6;
    wire full_1;
    wire signal_not_4;
    wire signal_wire_11;
    wire signal_and_7;
    wire WR_INT;
    wire signal_wire_12;
    wire signal_not_5;
    wire signal_wire_13;
    wire RD_INT;
    wire signal_xor_2;
    wire [4:0] USED_NEXT;
    wire signal_eq_3;
    wire signal_not_6;
    reg not_empty;
    wire signal_wire_14;
    wire signal_not_7;
    wire signal_and_8;
    wire bypass_cond;
    wire [15:0] signal_mux_1;
    reg [15:0] signal_reg;
    assign signal_select = signal_wire_5[3:0];
    assign signal_or = bypass_cond | RD_INT;
    assign signal_const = 16'b0000000000000000;
    always @(posedge signal_wire_10) begin
        data_before_collision <= signal_wire;
    end
    assign signal_wire = push$value;
    always @(posedge signal_wire_10) begin
        if (signal_and_2)
            signal_multiport_mem[signal_wire_2] <= signal_wire;
    end
    assign signal_mem_read_port = signal_multiport_mem[RA];
    always @(posedge signal_wire_10) begin
        ram_rbw_data <= signal_mem_read_port;
    end
    assign signal_const_1 = 4'b0000;
    assign signal_const_2 = 4'b0001;
    assign READ_ADDRESS_NEXT = signal_wire_1 + signal_const_2;
    always @(posedge signal_wire_10) begin
        if (signal_or_2)
            READ_ADDRESS <= signal_const_1;
        else
            if (signal_and)
                READ_ADDRESS <= READ_ADDRESS_NEXT;
    end
    assign signal_wire_1 = READ_ADDRESS;
    assign signal_and = RD_INT & used_gt_one;
    assign RA = signal_and ? READ_ADDRESS_NEXT : signal_wire_1;
    assign WRITE_ADDRESS_NEXT = signal_wire_2 + signal_const_2;
    always @(posedge signal_wire_10) begin
        if (signal_or_2)
            WRITE_ADDRESS <= signal_const_1;
        else
            if (signal_and_2)
                WRITE_ADDRESS <= WRITE_ADDRESS_NEXT;
    end
    assign signal_wire_2 = WRITE_ADDRESS;
    assign signal_eq = signal_wire_2 == RA;
    assign signal_not = ~ RD_INT;
    assign signal_and_1 = used_is_one & signal_not;
    assign signal_xor = RD_INT ^ WR_INT;
    assign signal_const_5 = 1'b0;
    assign signal_const_6 = 5'b00001;
    assign signal_lt = signal_const_6 < USED_NEXT;
    always @(posedge signal_wire_10) begin
        if (signal_or_2)
            used_gt_one <= signal_const_5;
        else
            if (signal_xor)
                used_gt_one <= signal_lt;
    end
    assign signal_or_1 = used_gt_one | signal_and_1;
    assign signal_and_2 = WR_INT & signal_or_1;
    assign signal_and_3 = signal_and_2 & signal_eq;
    always @(posedge signal_wire_10) begin
        collision <= signal_and_3;
    end
    assign memory = collision ? data_before_collision : ram_rbw_data;
    assign signal_xor_1 = RD_INT ^ WR_INT;
    assign signal_eq_1 = USED_NEXT == signal_const_6;
    always @(posedge signal_wire_10) begin
        if (signal_or_2)
            used_is_one <= signal_const_5;
        else
            if (signal_xor_1)
                used_is_one <= signal_eq_1;
    end
    assign signal_and_4 = used_is_one & WR_INT;
    assign signal_and_5 = signal_and_4 & RD_INT;
    assign signal_const_10 = 5'b00000;
    assign signal_const_11 = 5'b11111;
    assign signal_sub = USED_NEXT - signal_const_6;
    always @(posedge signal_wire_10) begin
        if (signal_or_2)
            USED_MINUS_1 <= signal_const_11;
        else
            if (signal_xor_2)
                USED_MINUS_1 <= signal_sub;
    end
    assign signal_wire_3 = USED_MINUS_1;
    assign signal_add = USED_NEXT + signal_const_6;
    always @(posedge signal_wire_10) begin
        if (signal_or_2)
            USED_PLUS_1 <= signal_const_6;
        else
            if (signal_xor_2)
                USED_PLUS_1 <= signal_add;
    end
    assign signal_wire_4 = USED_PLUS_1;
    assign signal_mux = RD_INT ? signal_wire_3 : signal_wire_4;
    always @(posedge signal_wire_10) begin
        if (signal_or_2)
            USED <= signal_const_10;
        else
            if (signal_xor_2)
                USED <= USED_NEXT;
    end
    assign signal_wire_5 = USED;
    assign signal_const_17 = 5'b10001;
    assign signal_eq_2 = USED_NEXT == signal_const_17;
    always @(posedge signal_wire_10) begin
        if (signal_or_2)
            full_0 <= signal_const_5;
        else
            if (signal_xor_2)
                full_0 <= signal_eq_2;
    end
    assign signal_wire_6 = full_0;
    assign signal_wire_7 = signal_wire_6;
    assign signal_not_1 = ~ signal_wire_7;
    assign signal_not_2 = ~ signal_wire_13;
    assign signal_wire_8 = flush;
    assign signal_wire_9 = clear;
    assign signal_or_2 = signal_wire_9 | signal_wire_8;
    assign signal_wire_10 = clock;
    assign signal_const_19 = 5'b01111;
    assign signal_lt_1 = USED_NEXT < signal_const_19;
    assign signal_not_3 = ~ signal_lt_1;
    always @(posedge signal_wire_10) begin
        if (signal_or_2)
            nearly_full <= signal_const_5;
        else
            if (signal_xor_2)
                nearly_full <= signal_not_3;
    end
    assign signal_and_6 = nearly_full & signal_not_2;
    assign full_1 = signal_and_6;
    assign signal_not_4 = ~ full_1;
    assign signal_wire_11 = push$valid;
    assign signal_and_7 = signal_wire_11 & signal_not_4;
    assign WR_INT = signal_and_7 & signal_not_1;
    assign signal_wire_12 = signal_not_7;
    assign signal_not_5 = ~ signal_wire_12;
    assign signal_wire_13 = pop;
    assign RD_INT = signal_wire_13 & signal_not_5;
    assign signal_xor_2 = RD_INT ^ WR_INT;
    assign USED_NEXT = signal_xor_2 ? signal_mux : signal_wire_5;
    assign signal_eq_3 = USED_NEXT == signal_const_10;
    assign signal_not_6 = ~ signal_eq_3;
    always @(posedge signal_wire_10) begin
        if (signal_or_2)
            not_empty <= signal_const_5;
        else
            if (signal_xor_2)
                not_empty <= signal_not_6;
    end
    assign signal_wire_14 = not_empty;
    assign signal_not_7 = ~ signal_wire_14;
    assign signal_and_8 = signal_not_7 & WR_INT;
    assign bypass_cond = signal_and_8 | signal_and_5;
    assign signal_mux_1 = bypass_cond ? signal_wire : memory;
    always @(posedge signal_wire_10) begin
        if (signal_or_2)
            signal_reg <= signal_const;
        else
            if (signal_or)
                signal_reg <= signal_mux_1;
    end
    assign head = signal_reg;
    assign level = signal_select;
    assign empty = signal_not_7;
    assign full = full_1;

endmodule
module line_stuff (
    clock,
    clear,
    start,
    enable,
    step,
    stuffing,
    data,
    finish,
    sent,
    owed,
    held,
    count,
    draining
);

    input clock;
    input clear;
    input start;
    input enable;
    input step;
    input stuffing;
    input data;
    input finish;
    output sent;
    output owed;
    output [14:0] held;
    output [3:0] count;
    output draining;

    wire signal_not;
    wire signal_select;
    wire signal_select_1;
    wire signal_select_2;
    wire signal_select_3;
    wire signal_select_4;
    wire signal_select_5;
    wire signal_select_6;
    wire signal_select_7;
    wire signal_select_8;
    wire signal_select_9;
    wire signal_select_10;
    wire signal_select_11;
    wire signal_select_12;
    wire signal_select_13;
    wire [14:0] signal_const;
    wire [15:0] signal_cat;
    wire [14:0] signal_select_14;
    wire signal_and;
    wire [14:0] signal_mux;
    wire [14:0] signal_mux_1;
    reg [14:0] held_reg;
    wire [14:0] held_0;
    wire signal_select_15;
    wire [3:0] signal_const_2;
    wire [3:0] signal_sub;
    reg oldest;
    wire [3:0] signal_const_3;
    wire [3:0] signal_add;
    wire [3:0] signal_const_7;
    wire full;
    wire signal_not_1;
    wire signal_and_1;
    wire [3:0] signal_mux_2;
    wire [3:0] signal_sub_1;
    wire signal_not_2;
    wire signal_and_2;
    wire signal_const_9;
    wire signal_wire;
    wire signal_wire_1;
    wire vdd;
    wire gnd;
    wire signal_and_3;
    wire signal_and_4;
    wire signal_mux_3;
    wire signal_wire_2;
    wire signal_and_5;
    wire signal_mux_4;
    wire signal_mux_5;
    reg draining_reg;
    wire draining_0;
    wire signal_not_3;
    wire taking;
    wire signal_or;
    wire [3:0] signal_mux_6;
    wire [3:0] count_next;
    wire signal_wire_3;
    wire stepping;
    wire [3:0] signal_mux_7;
    wire signal_wire_4;
    wire [3:0] signal_mux_8;
    reg [3:0] count_reg;
    wire [3:0] count_0;
    wire empty;
    wire signal_mux_9;
    wire signal_wire_5;
    wire signal_not_4;
    wire signal_and_6;
    wire signal_wire_6;
    wire signal_wire_7;
    wire sent_0;
    assign signal_not = ~ empty;
    assign signal_select = held_0[14:14];
    assign signal_select_1 = held_0[13:13];
    assign signal_select_2 = held_0[12:12];
    assign signal_select_3 = held_0[11:11];
    assign signal_select_4 = held_0[10:10];
    assign signal_select_5 = held_0[9:9];
    assign signal_select_6 = held_0[8:8];
    assign signal_select_7 = held_0[7:7];
    assign signal_select_8 = held_0[6:6];
    assign signal_select_9 = held_0[5:5];
    assign signal_select_10 = held_0[4:4];
    assign signal_select_11 = held_0[3:3];
    assign signal_select_12 = held_0[2:2];
    assign signal_select_13 = held_0[1:1];
    assign signal_const = 15'b000000000000000;
    assign signal_cat = { held_0,
                          signal_wire_6 };
    assign signal_select_14 = signal_cat[14:0];
    assign signal_and = stepping & taking;
    assign signal_mux = signal_and ? signal_select_14 : held_0;
    assign signal_mux_1 = signal_wire_4 ? signal_const : signal_mux;
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            held_reg <= signal_const;
        else
            held_reg <= signal_mux_1;
    end
    assign held_0 = held_reg;
    assign signal_select_15 = held_0[0:0];
    assign signal_const_2 = 4'b0001;
    assign signal_sub = count_0 - signal_const_2;
    always @* begin
        case (signal_sub)
        0:
            oldest <= signal_select_15;
        1:
            oldest <= signal_select_13;
        2:
            oldest <= signal_select_12;
        3:
            oldest <= signal_select_11;
        4:
            oldest <= signal_select_10;
        5:
            oldest <= signal_select_9;
        6:
            oldest <= signal_select_8;
        7:
            oldest <= signal_select_7;
        8:
            oldest <= signal_select_6;
        9:
            oldest <= signal_select_5;
        10:
            oldest <= signal_select_4;
        11:
            oldest <= signal_select_3;
        12:
            oldest <= signal_select_2;
        13:
            oldest <= signal_select_1;
        default:
            oldest <= signal_select;
        endcase
    end
    assign signal_const_3 = 4'b0000;
    assign signal_add = count_0 + signal_const_2;
    assign signal_const_7 = 4'b1111;
    assign full = count_0 == signal_const_7;
    assign signal_not_1 = ~ full;
    assign signal_and_1 = taking & signal_not_1;
    assign signal_mux_2 = signal_and_1 ? signal_add : count_0;
    assign signal_sub_1 = count_0 - signal_const_2;
    assign signal_not_2 = ~ signal_wire_5;
    assign signal_and_2 = empty & signal_not_2;
    assign signal_const_9 = 1'b0;
    assign signal_wire = clear;
    assign signal_wire_1 = clock;
    assign vdd = 1'b1;
    assign gnd = 1'b0;
    assign signal_and_3 = stepping & draining_0;
    assign signal_and_4 = signal_and_3 & taking;
    assign signal_mux_3 = signal_and_4 ? gnd : draining_0;
    assign signal_wire_2 = finish;
    assign signal_and_5 = signal_wire_7 & signal_wire_2;
    assign signal_mux_4 = signal_and_5 ? vdd : signal_mux_3;
    assign signal_mux_5 = signal_wire_4 ? gnd : signal_mux_4;
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            draining_reg <= signal_const_9;
        else
            draining_reg <= signal_mux_5;
    end
    assign draining_0 = draining_reg;
    assign signal_not_3 = ~ draining_0;
    assign taking = signal_not_3 | signal_and_2;
    assign signal_or = taking | empty;
    assign signal_mux_6 = signal_or ? count_0 : signal_sub_1;
    assign count_next = signal_wire_5 ? signal_mux_2 : signal_mux_6;
    assign signal_wire_3 = step;
    assign stepping = signal_wire_7 & signal_wire_3;
    assign signal_mux_7 = stepping ? count_next : count_0;
    assign signal_wire_4 = start;
    assign signal_mux_8 = signal_wire_4 ? signal_const_3 : signal_mux_7;
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            count_reg <= signal_const_3;
        else
            count_reg <= signal_mux_8;
    end
    assign count_0 = count_reg;
    assign empty = count_0 == signal_const_3;
    assign signal_mux_9 = empty ? signal_wire_6 : oldest;
    assign signal_wire_5 = stuffing;
    assign signal_not_4 = ~ signal_wire_5;
    assign signal_and_6 = signal_not_4 & signal_mux_9;
    assign signal_wire_6 = data;
    assign signal_wire_7 = enable;
    assign sent_0 = signal_wire_7 ? signal_and_6 : signal_wire_6;
    assign sent = sent_0;
    assign owed = signal_not;
    assign held = held_0;
    assign count = count_0;
    assign draining = draining_0;

endmodule
module engine (
    clock,
    clear,
    config$side_set_count,
    config$side_set_base,
    config$side_set_pindirs,
    config$in_base,
    config$in_count,
    config$out_base,
    config$out_count,
    config$set_base,
    config$set_count,
    config$jmp_pin,
    config$capture_pin,
    config$capture_rising,
    config$in_shift_right,
    config$out_shift_right,
    config$autopush,
    config$push_threshold,
    config$autopull,
    config$pull_threshold,
    config$crc_width,
    config$crc_poly,
    config$crc_init,
    config$crc_reflect,
    config$stuff_threshold,
    config$stuff_level,
    config$wrap_bottom,
    config$wrap_top,
    config$period_fraction,
    config$autopull_data,
    config$manchester,
    config$line_code,
    config$route,
    config$crc_poly_high,
    config$crc_init_high,
    config$crc_complement,
    start,
    program_write$valid,
    program_write$addr,
    program_write$data,
    program_read$valid,
    program_read$value,
    data_word,
    tx$valid,
    tx$value,
    rx_pop,
    clear_irq,
    stop,
    flush,
    inputs,
    line_write$valid,
    line_write$addr,
    line_write$data,
    premises$period$valid,
    premises$period$value,
    premises$floor,
    premises$single_edge,
    route_full,
    pin_out,
    pin_dir,
    pc,
    data_ptr,
    data_addr,
    x,
    y,
    p,
    t,
    t_fraction,
    osr,
    osr_count,
    isr,
    isr_count,
    now,
    stall,
    halted,
    free,
    irq,
    fault$underflow,
    fault$overflow,
    fault$missed_deadline,
    fault$decode,
    fault$assumption,
    faulted,
    capture,
    capture_armed,
    tx_level,
    rx_level,
    rx_head,
    instruction,
    program_word,
    decode_ok,
    opcode_onehot,
    wait_select,
    crc,
    crc_sending,
    stuff_run,
    flip_pending,
    flip_bit,
    push$valid,
    push$value,
    line_tx,
    line_rx,
    line_flag,
    line_last,
    line_stuff$sent,
    line_stuff$owed,
    line_stuff$held,
    line_stuff$count,
    line_stuff$draining
);

    input clock;
    input clear;
    input [1:0] config$side_set_count;
    input [4:0] config$side_set_base;
    input config$side_set_pindirs;
    input [4:0] config$in_base;
    input [4:0] config$in_count;
    input [4:0] config$out_base;
    input [4:0] config$out_count;
    input [4:0] config$set_base;
    input [2:0] config$set_count;
    input [4:0] config$jmp_pin;
    input [4:0] config$capture_pin;
    input config$capture_rising;
    input config$in_shift_right;
    input config$out_shift_right;
    input config$autopush;
    input [4:0] config$push_threshold;
    input config$autopull;
    input [4:0] config$pull_threshold;
    input [5:0] config$crc_width;
    input [15:0] config$crc_poly;
    input [15:0] config$crc_init;
    input config$crc_reflect;
    input [4:0] config$stuff_threshold;
    input config$stuff_level;
    input [8:0] config$wrap_bottom;
    input [8:0] config$wrap_top;
    input [15:0] config$period_fraction;
    input config$autopull_data;
    input config$manchester;
    input config$line_code;
    input config$route;
    input [15:0] config$crc_poly_high;
    input [15:0] config$crc_init_high;
    input config$crc_complement;
    input start;
    input program_write$valid;
    input [8:0] program_write$addr;
    input [15:0] program_write$data;
    input program_read$valid;
    input [8:0] program_read$value;
    input [15:0] data_word;
    input tx$valid;
    input [15:0] tx$value;
    input rx_pop;
    input clear_irq;
    input stop;
    input flush;
    input [31:0] inputs;
    input line_write$valid;
    input [4:0] line_write$addr;
    input [15:0] line_write$data;
    input premises$period$valid;
    input [15:0] premises$period$value;
    input premises$floor;
    input premises$single_edge;
    input route_full;
    output [31:0] pin_out;
    output [31:0] pin_dir;
    output [8:0] pc;
    output [8:0] data_ptr;
    output [8:0] data_addr;
    output [15:0] x;
    output [15:0] y;
    output [15:0] p;
    output [23:0] t;
    output [15:0] t_fraction;
    output [15:0] osr;
    output [4:0] osr_count;
    output [15:0] isr;
    output [4:0] isr_count;
    output [23:0] now;
    output [4:0] stall;
    output halted;
    output free;
    output irq;
    output fault$underflow;
    output fault$overflow;
    output fault$missed_deadline;
    output fault$decode;
    output fault$assumption;
    output faulted;
    output [23:0] capture;
    output capture_armed;
    output [3:0] tx_level;
    output [3:0] rx_level;
    output [15:0] rx_head;
    output [15:0] instruction;
    output [15:0] program_word;
    output decode_ok;
    output [7:0] opcode_onehot;
    output [31:0] wait_select;
    output [31:0] crc;
    output crc_sending;
    output [4:0] stuff_run;
    output flip_pending;
    output flip_bit;
    output push$valid;
    output [15:0] push$value;
    output [3:0] line_tx;
    output [3:0] line_rx;
    output line_flag;
    output line_last;
    output line_stuff$sent;
    output line_stuff$owed;
    output [14:0] line_stuff$held;
    output [3:0] line_stuff$count;
    output line_stuff$draining;

    wire signal_select;
    wire [3:0] signal_select_1;
    wire [14:0] signal_select_2;
    wire signal_and;
    wire [7:0] signal_cat;
    wire [15:0] signal_const;
    wire [15:0] signal_select_3;
    wire signal_select_4;
    wire [15:0] rx_head_0;
    wire [3:0] signal_select_5;
    wire [3:0] signal_select_6;
    wire signal_or;
    wire signal_or_1;
    wire signal_or_2;
    wire signal_or_3;
    wire signal_const_1;
    reg faulted_0;
    wire signal_not;
    wire signal_and_1;
    wire signal_or_4;
    wire signal_mux;
    wire signal_mux_1;
    wire signal_mux_2;
    reg signal_reg;
    wire seen;
    wire signal_eq;
    wire [4:0] d$wait_index;
    wire signal_eq_1;
    wire [1:0] signal_const_4;
    wire signal_eq_2;
    wire [1:0] signal_const_5;
    wire signal_eq_3;
    wire signal_or_5;
    wire signal_and_2;
    wire signal_and_3;
    wire signal_and_4;
    wire signal_and_5;
    wire releases;
    wire signal_mux_3;
    wire signal_mux_4;
    wire signal_mux_5;
    reg signal_reg_1;
    wire holding;
    wire signal_and_6;
    wire second_edge;
    wire signal_select_7;
    wire signal_select_8;
    wire signal_select_9;
    wire signal_select_10;
    wire signal_select_11;
    wire signal_select_12;
    wire signal_select_13;
    wire signal_select_14;
    wire signal_select_15;
    wire signal_select_16;
    wire signal_select_17;
    wire signal_select_18;
    wire signal_select_19;
    wire signal_select_20;
    wire signal_select_21;
    wire signal_select_22;
    wire signal_select_23;
    wire signal_select_24;
    wire signal_select_25;
    wire signal_select_26;
    wire signal_select_27;
    wire signal_select_28;
    wire signal_select_29;
    wire signal_select_30;
    wire signal_select_31;
    wire signal_select_32;
    wire signal_select_33;
    wire signal_select_34;
    wire signal_select_35;
    wire signal_select_36;
    wire signal_select_37;
    wire signal_select_38;
    reg signal_mux_6;
    wire capture_level;
    wire [3:0] signal_const_6;
    wire signal_eq_4;
    wire signal_and_7;
    wire arms;
    wire armed_at_level;
    wire signal_or_6;
    wire signal_wire;
    wire edge_off;
    wire signal_lt;
    wire [15:0] signal_wire_1;
    wire signal_eq_5;
    wire signal_not_1;
    wire signal_wire_2;
    wire signal_mux_7;
    wire signal_wire_3;
    wire [1:0] signal_const_8;
    wire signal_eq_6;
    wire signal_and_8;
    wire [2:0] signal_const_9;
    wire signal_eq_7;
    wire signal_and_9;
    wire signal_eq_8;
    wire [2:0] signal_const_11;
    wire signal_eq_9;
    reg is_opcode$4;
    wire signal_and_10;
    wire signal_or_7;
    wire writes_p;
    wire signal_and_11;
    wire signal_mux_8;
    wire signal_eq_10;
    wire [2:0] signal_const_13;
    wire signal_eq_11;
    reg is_opcode$5;
    wire sets_p;
    wire signal_and_12;
    wire signal_mux_9;
    wire signal_mux_10;
    reg signal_reg_2;
    wire p_loaded;
    wire [2:0] signal_const_14;
    wire signal_eq_12;
    wire signal_eq_13;
    wire [1:0] signal_const_16;
    wire signal_eq_14;
    wire signal_eq_15;
    reg is_opcode$6;
    wire signal_and_13;
    wire signal_and_14;
    wire signal_and_15;
    wire signal_and_16;
    wire signal_or_8;
    wire uses_p;
    wire signal_and_17;
    wire signal_and_18;
    wire period_off;
    wire signal_or_9;
    reg fault$assumption_0;
    wire signal_not_2;
    wire signal_and_19;
    reg fault$decode_0;
    wire [23:0] signal_const_20;
    wire [23:0] signal_sub;
    wire signal_eq_16;
    wire signal_not_3;
    wire [23:0] signal_sub_1;
    wire signal_select_39;
    wire signal_not_4;
    wire deadline_late;
    wire signal_and_20;
    wire signal_and_21;
    reg fault$missed_deadline_0;
    wire signal_and_22;
    wire signal_and_23;
    reg fault$overflow_0;
    wire signal_and_24;
    wire signal_and_25;
    wire signal_and_26;
    wire signal_or_10;
    wire signal_and_27;
    wire signal_or_11;
    wire signal_and_28;
    reg fault$underflow_0;
    wire signal_wire_4;
    wire signal_mux_11;
    wire [3:0] signal_const_25;
    wire signal_eq_17;
    wire signal_and_29;
    wire signal_and_30;
    wire signal_mux_12;
    wire signal_wire_5;
    reg irq_0;
    wire [8:0] signal_const_26;
    wire [8:0] signal_select_40;
    wire [8:0] signal_const_28;
    wire [8:0] signal_add;
    wire [8:0] signal_mux_13;
    wire [8:0] signal_mux_14;
    wire signal_or_12;
    wire [8:0] signal_mux_15;
    wire [8:0] data_ptr_next;
    reg [8:0] data_ptr_reg;
    wire [8:0] data_ptr_0;
    wire signal_and_31;
    wire signal_or_13;
    wire [31:0] signal_const_29;
    wire [15:0] signal_select_41;
    wire [15:0] signal_select_42;
    wire [31:0] signal_cat_1;
    wire [7:0] signal_select_43;
    wire [23:0] signal_select_44;
    wire [31:0] signal_cat_2;
    wire [3:0] signal_select_45;
    wire [27:0] signal_select_46;
    wire [31:0] signal_cat_3;
    wire [1:0] signal_select_47;
    wire [29:0] signal_select_48;
    wire [31:0] signal_cat_4;
    wire signal_select_49;
    wire [30:0] signal_select_50;
    wire [31:0] signal_cat_5;
    wire [10:0] signal_const_30;
    wire [15:0] signal_cat_6;
    wire [31:0] signal_cat_7;
    wire signal_select_51;
    wire [31:0] signal_mux_16;
    wire signal_select_52;
    wire [31:0] signal_mux_17;
    wire signal_select_53;
    wire [31:0] signal_mux_18;
    wire signal_select_54;
    wire [31:0] signal_mux_19;
    wire signal_select_55;
    wire [31:0] signal_mux_20;
    wire [31:0] signal_and_32;
    wire [31:0] signal_const_32;
    wire [15:0] signal_select_56;
    wire [15:0] signal_select_57;
    wire [31:0] signal_cat_8;
    wire [7:0] signal_select_58;
    wire [23:0] signal_select_59;
    wire [31:0] signal_cat_9;
    wire [3:0] signal_select_60;
    wire [27:0] signal_select_61;
    wire [31:0] signal_cat_10;
    wire [1:0] signal_select_62;
    wire [29:0] signal_select_63;
    wire [31:0] signal_cat_11;
    wire signal_select_64;
    wire [30:0] signal_select_65;
    wire [31:0] signal_cat_12;
    wire [7:0] signal_const_34;
    wire [7:0] signal_select_66;
    wire [15:0] signal_cat_13;
    wire [3:0] signal_const_35;
    wire [11:0] signal_select_67;
    wire [15:0] signal_cat_14;
    wire [13:0] signal_select_68;
    wire [15:0] signal_cat_15;
    wire [15:0] signal_const_37;
    wire [15:0] signal_const_38;
    wire signal_select_69;
    wire [15:0] signal_mux_21;
    wire signal_select_70;
    wire [15:0] signal_mux_22;
    wire signal_select_71;
    wire [15:0] signal_mux_23;
    wire signal_select_72;
    wire [15:0] signal_mux_24;
    wire signal_select_73;
    wire [15:0] signal_mux_25;
    wire [15:0] signal_not_5;
    wire [31:0] signal_cat_16;
    wire signal_select_74;
    wire [31:0] signal_mux_26;
    wire signal_select_75;
    wire [31:0] signal_mux_27;
    wire signal_select_76;
    wire [31:0] signal_mux_28;
    wire signal_select_77;
    wire [31:0] signal_mux_29;
    wire signal_select_78;
    wire [31:0] signal_mux_30;
    wire [31:0] signal_and_33;
    wire [31:0] signal_not_6;
    wire [31:0] signal_and_34;
    wire [31:0] signal_or_14;
    wire [2:0] signal_const_40;
    wire signal_eq_18;
    wire [31:0] signal_mux_31;
    wire [15:0] signal_select_79;
    wire [15:0] signal_select_80;
    wire [31:0] signal_cat_17;
    wire [7:0] signal_select_81;
    wire [23:0] signal_select_82;
    wire [31:0] signal_cat_18;
    wire [3:0] signal_select_83;
    wire [27:0] signal_select_84;
    wire [31:0] signal_cat_19;
    wire [1:0] signal_select_85;
    wire [29:0] signal_select_86;
    wire [31:0] signal_cat_20;
    wire signal_select_87;
    wire [30:0] signal_select_88;
    wire [31:0] signal_cat_21;
    wire [31:0] signal_cat_22;
    wire signal_select_89;
    wire [31:0] signal_mux_32;
    wire signal_select_90;
    wire [31:0] signal_mux_33;
    wire signal_select_91;
    wire [31:0] signal_mux_34;
    wire signal_select_92;
    wire [31:0] signal_mux_35;
    wire signal_select_93;
    wire [31:0] signal_mux_36;
    wire [31:0] signal_and_35;
    wire [15:0] signal_select_94;
    wire [15:0] signal_select_95;
    wire [31:0] signal_cat_23;
    wire [7:0] signal_select_96;
    wire [23:0] signal_select_97;
    wire [31:0] signal_cat_24;
    wire [3:0] signal_select_98;
    wire [27:0] signal_select_99;
    wire [31:0] signal_cat_25;
    wire [1:0] signal_select_100;
    wire [29:0] signal_select_101;
    wire [31:0] signal_cat_26;
    wire signal_select_102;
    wire [30:0] signal_select_103;
    wire [31:0] signal_cat_27;
    wire [7:0] signal_select_104;
    wire [15:0] signal_cat_28;
    wire [11:0] signal_select_105;
    wire [15:0] signal_cat_29;
    wire [13:0] signal_select_106;
    wire [15:0] signal_cat_30;
    wire signal_select_107;
    wire [15:0] signal_mux_37;
    wire signal_select_108;
    wire [15:0] signal_mux_38;
    wire signal_select_109;
    wire [15:0] signal_mux_39;
    wire signal_select_110;
    wire [15:0] signal_mux_40;
    wire signal_select_111;
    wire [15:0] signal_mux_41;
    wire [15:0] signal_not_7;
    wire [31:0] signal_cat_31;
    wire signal_select_112;
    wire [31:0] signal_mux_42;
    wire signal_select_113;
    wire [31:0] signal_mux_43;
    wire signal_select_114;
    wire [31:0] signal_mux_44;
    wire signal_select_115;
    wire [31:0] signal_mux_45;
    wire signal_select_116;
    wire [31:0] signal_mux_46;
    wire [31:0] signal_and_36;
    wire [31:0] signal_not_8;
    wire [31:0] signal_and_37;
    wire [31:0] signal_or_15;
    wire signal_eq_19;
    wire [31:0] signal_mux_47;
    wire [15:0] signal_select_117;
    wire [15:0] signal_select_118;
    wire [31:0] signal_cat_32;
    wire [7:0] signal_select_119;
    wire [23:0] signal_select_120;
    wire [31:0] signal_cat_33;
    wire [3:0] signal_select_121;
    wire [27:0] signal_select_122;
    wire [31:0] signal_cat_34;
    wire [1:0] signal_select_123;
    wire [29:0] signal_select_124;
    wire [31:0] signal_cat_35;
    wire signal_select_125;
    wire [30:0] signal_select_126;
    wire [31:0] signal_cat_36;
    wire signal_not_9;
    wire signal_select_127;
    wire [1:0] signal_cat_37;
    wire [13:0] signal_const_51;
    wire [15:0] signal_cat_38;
    wire [31:0] signal_cat_39;
    wire signal_select_128;
    wire [31:0] signal_mux_48;
    wire signal_select_129;
    wire [31:0] signal_mux_49;
    wire signal_select_130;
    wire [31:0] signal_mux_50;
    wire signal_select_131;
    wire [31:0] signal_mux_51;
    wire signal_select_132;
    wire [31:0] signal_mux_52;
    wire [31:0] signal_and_38;
    wire [15:0] signal_select_133;
    wire [15:0] signal_select_134;
    wire [31:0] signal_cat_40;
    wire [7:0] signal_select_135;
    wire [23:0] signal_select_136;
    wire [31:0] signal_cat_41;
    wire [3:0] signal_select_137;
    wire [27:0] signal_select_138;
    wire [31:0] signal_cat_42;
    wire [1:0] signal_select_139;
    wire [29:0] signal_select_140;
    wire [31:0] signal_cat_43;
    wire [31:0] signal_const_54;
    wire [31:0] signal_const_55;
    wire signal_select_141;
    wire [31:0] signal_mux_53;
    wire signal_select_142;
    wire [31:0] signal_mux_54;
    wire signal_select_143;
    wire [31:0] signal_mux_55;
    wire signal_select_144;
    wire [31:0] signal_mux_56;
    wire signal_select_145;
    wire [31:0] signal_mux_57;
    wire [31:0] signal_and_39;
    wire [31:0] signal_not_10;
    wire [31:0] signal_and_40;
    wire [31:0] signal_or_16;
    wire [15:0] signal_select_146;
    wire [15:0] signal_select_147;
    wire [31:0] signal_cat_44;
    wire [7:0] signal_select_148;
    wire [23:0] signal_select_149;
    wire [31:0] signal_cat_45;
    wire [3:0] signal_select_150;
    wire [27:0] signal_select_151;
    wire [31:0] signal_cat_46;
    wire [1:0] signal_select_152;
    wire [29:0] signal_select_153;
    wire [31:0] signal_cat_47;
    wire signal_select_154;
    wire [30:0] signal_select_155;
    wire [31:0] signal_cat_48;
    wire signal_select_156;
    wire signal_and_41;
    wire signal_select_157;
    wire line_level;
    wire signal_not_11;
    wire [1:0] signal_cat_49;
    wire [15:0] signal_cat_50;
    wire [15:0] out_pins_value;
    wire [31:0] signal_cat_51;
    wire signal_select_158;
    wire [31:0] signal_mux_58;
    wire signal_select_159;
    wire [31:0] signal_mux_59;
    wire signal_select_160;
    wire [31:0] signal_mux_60;
    wire signal_select_161;
    wire [31:0] signal_mux_61;
    wire signal_select_162;
    wire [31:0] signal_mux_62;
    wire [31:0] signal_and_42;
    wire [15:0] signal_select_163;
    wire [15:0] signal_select_164;
    wire [31:0] signal_cat_52;
    wire [7:0] signal_select_165;
    wire [23:0] signal_select_166;
    wire [31:0] signal_cat_53;
    wire [3:0] signal_select_167;
    wire [27:0] signal_select_168;
    wire [31:0] signal_cat_54;
    wire [1:0] signal_select_169;
    wire [29:0] signal_select_170;
    wire [31:0] signal_cat_55;
    wire signal_select_171;
    wire [30:0] signal_select_172;
    wire [31:0] signal_cat_56;
    wire [7:0] signal_select_173;
    wire [15:0] signal_cat_57;
    wire [11:0] signal_select_174;
    wire [15:0] signal_cat_58;
    wire [13:0] signal_select_175;
    wire [15:0] signal_cat_59;
    wire signal_select_176;
    wire [15:0] signal_mux_63;
    wire signal_select_177;
    wire [15:0] signal_mux_64;
    wire signal_select_178;
    wire [15:0] signal_mux_65;
    wire signal_select_179;
    wire [15:0] signal_mux_66;
    wire [4:0] signal_const_65;
    wire signal_lt_1;
    wire signal_not_12;
    wire [4:0] signal_mux_67;
    wire [4:0] out_pins_count;
    wire signal_select_180;
    wire [15:0] signal_mux_68;
    wire [15:0] signal_not_13;
    wire [31:0] signal_cat_60;
    wire signal_select_181;
    wire [31:0] signal_mux_69;
    wire signal_select_182;
    wire [31:0] signal_mux_70;
    wire signal_select_183;
    wire [31:0] signal_mux_71;
    wire signal_select_184;
    wire [31:0] signal_mux_72;
    wire signal_select_185;
    wire [31:0] signal_mux_73;
    wire [31:0] signal_and_43;
    wire [31:0] signal_not_14;
    wire [31:0] signal_and_44;
    wire [31:0] signal_or_17;
    wire [31:0] signal_mux_74;
    wire signal_eq_20;
    wire [31:0] signal_mux_75;
    reg [31:0] pin_out_next;
    wire signal_not_15;
    wire signal_not_16;
    wire [4:0] signal_const_68;
    wire [4:0] signal_const_71;
    wire [4:0] signal_const_72;
    wire [4:0] signal_and_45;
    wire [4:0] signal_and_46;
    wire [4:0] signal_const_74;
    wire [4:0] signal_and_47;
    reg [4:0] d$delay;
    wire [4:0] signal_sub_2;
    wire signal_eq_21;
    wire signal_not_17;
    wire [4:0] signal_mux_76;
    wire [4:0] signal_mux_77;
    wire [4:0] signal_mux_78;
    wire [4:0] stall_next;
    reg [4:0] stall_reg;
    wire [4:0] stall_0;
    wire signal_eq_22;
    wire [3:0] signal_const_77;
    wire signal_eq_23;
    wire signal_and_48;
    wire signal_and_49;
    wire signal_mux_79;
    wire [3:0] signal_const_78;
    wire [3:0] signal_select_186;
    wire signal_lt_2;
    wire [3:0] signal_select_187;
    wire signal_eq_24;
    wire signal_and_50;
    wire [2:0] signal_select_188;
    wire signal_lt_3;
    wire signal_select_189;
    wire signal_not_18;
    wire signal_or_18;
    wire [1:0] signal_select_190;
    wire signal_lt_4;
    wire signal_and_51;
    wire [2:0] signal_select_191;
    wire signal_lt_5;
    wire [1:0] signal_select_192;
    wire signal_lt_6;
    wire [4:0] signal_const_84;
    wire signal_lt_7;
    wire signal_not_19;
    wire [4:0] signal_select_193;
    wire signal_lt_8;
    wire signal_not_20;
    wire signal_and_52;
    wire signal_eq_25;
    wire signal_eq_26;
    wire [5:0] signal_const_88;
    wire [5:0] signal_cat_61;
    wire signal_lt_9;
    wire [5:0] signal_cat_62;
    wire signal_lt_10;
    wire [1:0] signal_select_194;
    reg signal_mux_80;
    wire [3:0] signal_const_90;
    wire [3:0] signal_select_195;
    wire signal_lt_11;
    wire [15:0] signal_wire_6;
    wire [8:0] signal_wire_7;
    wire [8:0] signal_wire_8;
    wire signal_eq_27;
    wire [8:0] signal_mux_81;
    wire [8:0] signal_add_1;
    wire signal_eq_28;
    wire [8:0] signal_mux_82;
    wire [8:0] signal_wire_9;
    wire [8:0] signal_add_2;
    wire [8:0] signal_wire_10;
    wire [8:0] d$jmp_target;
    wire signal_not_21;
    wire signal_not_22;
    wire signal_select_196;
    wire line_owed;
    wire signal_or_19;
    wire [4:0] signal_add_3;
    wire [4:0] stuff_run_max;
    wire signal_eq_29;
    wire [4:0] signal_mux_83;
    wire signal_wire_11;
    wire signal_eq_30;
    wire [4:0] signal_mux_84;
    wire [4:0] signal_mux_85;
    wire [3:0] signal_const_104;
    wire signal_eq_31;
    wire signal_and_53;
    wire [4:0] stuff_run_next;
    wire [4:0] signal_mux_86;
    wire [4:0] signal_mux_87;
    reg [4:0] stuff_run_reg;
    wire [4:0] stuff_run_0;
    wire signal_lt_12;
    wire signal_not_23;
    wire [4:0] signal_wire_12;
    wire signal_eq_32;
    wire signal_not_24;
    wire signal_and_54;
    wire signal_mux_88;
    wire signal_lt_13;
    wire signal_select_197;
    wire signal_select_198;
    wire signal_select_199;
    wire signal_select_200;
    wire signal_select_201;
    wire signal_select_202;
    wire signal_select_203;
    wire signal_select_204;
    wire signal_select_205;
    wire signal_select_206;
    wire signal_select_207;
    wire signal_select_208;
    wire signal_select_209;
    wire signal_select_210;
    wire signal_select_211;
    wire signal_select_212;
    wire signal_select_213;
    wire signal_select_214;
    wire signal_select_215;
    wire signal_select_216;
    wire signal_select_217;
    wire signal_select_218;
    wire signal_select_219;
    wire signal_select_220;
    wire signal_select_221;
    wire signal_select_222;
    wire signal_select_223;
    wire signal_select_224;
    wire signal_select_225;
    wire signal_select_226;
    wire signal_select_227;
    wire signal_select_228;
    reg signal_mux_89;
    wire signal_not_25;
    wire signal_select_229;
    wire signal_select_230;
    wire signal_select_231;
    wire signal_select_232;
    wire signal_select_233;
    wire signal_select_234;
    wire signal_select_235;
    wire signal_select_236;
    wire signal_select_237;
    wire signal_select_238;
    wire signal_select_239;
    wire signal_select_240;
    wire signal_select_241;
    wire signal_select_242;
    wire signal_select_243;
    wire signal_select_244;
    wire signal_select_245;
    wire signal_select_246;
    wire signal_select_247;
    wire signal_select_248;
    wire signal_select_249;
    wire signal_select_250;
    wire signal_select_251;
    wire signal_select_252;
    wire signal_select_253;
    wire signal_select_254;
    wire signal_select_255;
    wire signal_select_256;
    wire signal_select_257;
    wire signal_select_258;
    wire signal_select_259;
    wire signal_select_260;
    wire [4:0] signal_wire_13;
    reg signal_mux_90;
    wire signal_eq_33;
    wire signal_not_26;
    wire signal_eq_34;
    wire signal_not_27;
    wire signal_eq_35;
    wire signal_not_28;
    reg jmp_taken;
    wire [8:0] jmp_target_or_next;
    wire [8:0] signal_mux_91;
    wire [8:0] signal_mux_92;
    wire [8:0] pc_value_next;
    reg [8:0] pc_reg;
    wire [8:0] pc_0;
    wire signal_eq_36;
    wire [8:0] pc_next;
    wire [8:0] signal_mux_93;
    wire [8:0] pc_after_next;
    wire signal_or_20;
    reg refill;
    wire signal_not_29;
    wire signal_wire_14;
    wire signal_wire_15;
    wire [15:0] push_value;
    wire [15:0] signal_wire_16;
    wire signal_not_30;
    wire signal_not_31;
    wire [3:0] signal_const_109;
    wire signal_eq_37;
    wire signal_and_55;
    wire signal_and_56;
    wire pushes;
    wire signal_and_57;
    wire pushed;
    wire signal_and_58;
    wire signal_wire_17;
    wire [21:0] signal_inst;
    wire signal_select_261;
    wire signal_wire_18;
    wire rx_full;
    wire signal_not_32;
    wire signal_mux_94;
    wire [23:0] signal_xor;
    wire [23:0] signal_sub_3;
    wire [23:0] signal_cat_63;
    wire [23:0] signal_add_4;
    reg [23:0] signal_mux_95;
    wire signal_eq_38;
    wire [23:0] signal_mux_96;
    wire signal_select_262;
    wire signal_select_263;
    wire signal_select_264;
    wire signal_select_265;
    wire signal_select_266;
    wire signal_select_267;
    wire signal_select_268;
    wire signal_select_269;
    wire signal_select_270;
    wire signal_select_271;
    wire signal_select_272;
    wire signal_select_273;
    wire signal_select_274;
    wire signal_select_275;
    wire signal_select_276;
    wire signal_select_277;
    wire signal_select_278;
    wire signal_select_279;
    wire signal_select_280;
    wire signal_select_281;
    wire signal_select_282;
    wire signal_select_283;
    wire signal_select_284;
    wire signal_select_285;
    wire [23:0] signal_cat_64;
    wire [23:0] signal_not_33;
    reg [23:0] mov_value_t;
    wire [2:0] signal_const_113;
    wire signal_eq_39;
    wire [23:0] signal_mux_97;
    wire [23:0] signal_cat_65;
    wire signal_eq_40;
    wire [23:0] signal_mux_98;
    wire [15:0] signal_wire_19;
    wire [16:0] signal_cat_66;
    wire signal_eq_41;
    wire [15:0] signal_mux_99;
    wire signal_eq_42;
    wire [15:0] signal_mux_100;
    wire signal_eq_43;
    wire [15:0] signal_mux_101;
    wire [15:0] signal_select_286;
    wire [15:0] signal_mux_102;
    reg [15:0] t_fraction_next;
    reg [15:0] t_fraction_reg;
    wire [15:0] t_fraction_0;
    wire [16:0] signal_cat_67;
    wire [16:0] fraction_sum;
    wire signal_select_287;
    wire [22:0] signal_const_123;
    wire [23:0] signal_cat_68;
    wire [23:0] signal_cat_69;
    wire [23:0] signal_add_5;
    wire [23:0] t_advanced;
    wire signal_eq_44;
    wire signal_and_59;
    wire releases_deadline;
    wire advances_deadline;
    wire [23:0] signal_mux_103;
    reg [23:0] t_next;
    reg [23:0] t_reg;
    wire [23:0] t_0;
    wire [23:0] signal_sub_4;
    wire signal_select_288;
    wire deadline_ready;
    wire signal_eq_45;
    wire [31:0] signal_and_60;
    wire signal_eq_46;
    wire wait_pin_prev;
    wire signal_eq_47;
    wire signal_not_34;
    wire signal_and_61;
    wire d$wait_polarity;
    wire [31:0] signal_const_128;
    wire signal_and_62;
    wire signal_and_63;
    wire signal_and_64;
    wire signal_and_65;
    wire signal_and_66;
    wire signal_and_67;
    wire signal_and_68;
    wire signal_and_69;
    wire signal_and_70;
    wire signal_and_71;
    wire signal_and_72;
    wire signal_and_73;
    wire signal_and_74;
    wire signal_and_75;
    wire signal_and_76;
    wire signal_not_35;
    wire signal_and_77;
    wire signal_and_78;
    wire signal_and_79;
    wire signal_and_80;
    wire signal_and_81;
    wire signal_and_82;
    wire signal_and_83;
    wire signal_and_84;
    wire signal_and_85;
    wire signal_and_86;
    wire signal_and_87;
    wire signal_and_88;
    wire signal_and_89;
    wire signal_and_90;
    wire signal_and_91;
    wire signal_not_36;
    wire signal_and_92;
    wire signal_and_93;
    wire signal_and_94;
    wire signal_and_95;
    wire signal_and_96;
    wire signal_and_97;
    wire signal_and_98;
    wire signal_and_99;
    wire signal_and_100;
    wire signal_and_101;
    wire signal_and_102;
    wire signal_not_37;
    wire signal_and_103;
    wire signal_and_104;
    wire signal_and_105;
    wire signal_and_106;
    wire signal_and_107;
    wire signal_and_108;
    wire signal_and_109;
    wire signal_not_38;
    wire signal_and_110;
    wire signal_and_111;
    wire signal_and_112;
    wire signal_and_113;
    wire signal_not_39;
    wire signal_and_114;
    wire signal_and_115;
    wire signal_and_116;
    wire signal_and_117;
    wire signal_select_289;
    wire signal_select_290;
    wire signal_and_118;
    wire signal_select_291;
    wire signal_and_119;
    wire signal_select_292;
    wire signal_and_120;
    wire [4:0] signal_select_293;
    wire signal_select_294;
    wire signal_and_121;
    wire [31:0] signal_cat_70;
    reg [31:0] wait_select_0;
    wire signal_select_295;
    wire signal_select_296;
    wire signal_select_297;
    wire signal_select_298;
    wire signal_select_299;
    wire signal_select_300;
    wire signal_select_301;
    wire signal_select_302;
    wire signal_select_303;
    wire signal_select_304;
    wire signal_select_305;
    wire signal_select_306;
    wire signal_select_307;
    wire signal_select_308;
    wire signal_select_309;
    wire signal_mux_104;
    wire signal_select_310;
    wire signal_select_311;
    wire signal_select_312;
    wire signal_mux_105;
    wire signal_select_313;
    wire signal_select_314;
    wire signal_select_315;
    wire signal_mux_106;
    wire signal_select_316;
    wire signal_select_317;
    wire signal_select_318;
    wire signal_mux_107;
    wire signal_select_319;
    wire signal_select_320;
    wire signal_select_321;
    wire signal_mux_108;
    wire signal_select_322;
    wire signal_select_323;
    wire signal_select_324;
    wire signal_mux_109;
    wire signal_select_325;
    wire signal_select_326;
    wire signal_select_327;
    wire signal_mux_110;
    wire signal_select_328;
    wire signal_select_329;
    wire [15:0] signal_select_330;
    wire [15:0] signal_select_331;
    wire [31:0] signal_cat_71;
    wire [7:0] signal_select_332;
    wire [23:0] signal_select_333;
    wire [31:0] signal_cat_72;
    wire [3:0] signal_select_334;
    wire [27:0] signal_select_335;
    wire [31:0] signal_cat_73;
    wire [1:0] signal_select_336;
    wire [29:0] signal_select_337;
    wire [31:0] signal_cat_74;
    wire signal_select_338;
    wire [30:0] signal_select_339;
    wire [31:0] signal_cat_75;
    wire [15:0] signal_cat_76;
    wire [31:0] signal_cat_77;
    wire signal_select_340;
    wire [31:0] signal_mux_111;
    wire signal_select_341;
    wire [31:0] signal_mux_112;
    wire signal_select_342;
    wire [31:0] signal_mux_113;
    wire signal_select_343;
    wire [31:0] signal_mux_114;
    wire signal_select_344;
    wire [31:0] signal_mux_115;
    wire [31:0] signal_and_122;
    wire [31:0] signal_const_132;
    wire [15:0] signal_select_345;
    wire [15:0] signal_select_346;
    wire [31:0] signal_cat_78;
    wire [7:0] signal_select_347;
    wire [23:0] signal_select_348;
    wire [31:0] signal_cat_79;
    wire [3:0] signal_select_349;
    wire [27:0] signal_select_350;
    wire [31:0] signal_cat_80;
    wire [1:0] signal_select_351;
    wire [29:0] signal_select_352;
    wire [31:0] signal_cat_81;
    wire signal_select_353;
    wire [30:0] signal_select_354;
    wire [31:0] signal_cat_82;
    wire [7:0] signal_select_355;
    wire [15:0] signal_cat_83;
    wire [11:0] signal_select_356;
    wire [15:0] signal_cat_84;
    wire [13:0] signal_select_357;
    wire [15:0] signal_cat_85;
    wire signal_select_358;
    wire [15:0] signal_mux_116;
    wire signal_select_359;
    wire [15:0] signal_mux_117;
    wire signal_select_360;
    wire [15:0] signal_mux_118;
    wire signal_select_361;
    wire [15:0] signal_mux_119;
    wire [2:0] signal_wire_20;
    wire [4:0] signal_cat_86;
    wire signal_select_362;
    wire [15:0] signal_mux_120;
    wire [15:0] signal_not_40;
    wire [31:0] signal_cat_87;
    wire signal_select_363;
    wire [31:0] signal_mux_121;
    wire signal_select_364;
    wire [31:0] signal_mux_122;
    wire signal_select_365;
    wire [31:0] signal_mux_123;
    wire signal_select_366;
    wire [31:0] signal_mux_124;
    wire [4:0] signal_wire_21;
    wire signal_select_367;
    wire [31:0] signal_mux_125;
    wire [31:0] signal_and_123;
    wire [31:0] signal_not_41;
    wire [31:0] signal_and_124;
    wire [31:0] signal_or_21;
    wire [2:0] signal_const_141;
    wire signal_eq_48;
    wire [31:0] signal_mux_126;
    wire [15:0] signal_select_368;
    wire [15:0] signal_select_369;
    wire [31:0] signal_cat_88;
    wire [7:0] signal_select_370;
    wire [23:0] signal_select_371;
    wire [31:0] signal_cat_89;
    wire [3:0] signal_select_372;
    wire [27:0] signal_select_373;
    wire [31:0] signal_cat_90;
    wire [1:0] signal_select_374;
    wire [29:0] signal_select_375;
    wire [31:0] signal_cat_91;
    wire signal_select_376;
    wire [30:0] signal_select_377;
    wire [31:0] signal_cat_92;
    wire [31:0] signal_cat_93;
    wire signal_select_378;
    wire [31:0] signal_mux_127;
    wire signal_select_379;
    wire [31:0] signal_mux_128;
    wire signal_select_380;
    wire [31:0] signal_mux_129;
    wire signal_select_381;
    wire [31:0] signal_mux_130;
    wire signal_select_382;
    wire [31:0] signal_mux_131;
    wire [31:0] signal_and_125;
    wire [15:0] signal_select_383;
    wire [15:0] signal_select_384;
    wire [31:0] signal_cat_94;
    wire [7:0] signal_select_385;
    wire [23:0] signal_select_386;
    wire [31:0] signal_cat_95;
    wire [3:0] signal_select_387;
    wire [27:0] signal_select_388;
    wire [31:0] signal_cat_96;
    wire [1:0] signal_select_389;
    wire [29:0] signal_select_390;
    wire [31:0] signal_cat_97;
    wire signal_select_391;
    wire [30:0] signal_select_392;
    wire [31:0] signal_cat_98;
    wire [7:0] signal_select_393;
    wire [15:0] signal_cat_99;
    wire [11:0] signal_select_394;
    wire [15:0] signal_cat_100;
    wire [13:0] signal_select_395;
    wire [15:0] signal_cat_101;
    wire signal_select_396;
    wire [15:0] signal_mux_132;
    wire signal_select_397;
    wire [15:0] signal_mux_133;
    wire signal_select_398;
    wire [15:0] signal_mux_134;
    wire signal_select_399;
    wire [15:0] signal_mux_135;
    wire [4:0] signal_wire_22;
    wire signal_select_400;
    wire [15:0] signal_mux_136;
    wire [15:0] signal_not_42;
    wire [31:0] signal_cat_102;
    wire signal_select_401;
    wire [31:0] signal_mux_137;
    wire signal_select_402;
    wire [31:0] signal_mux_138;
    wire signal_select_403;
    wire [31:0] signal_mux_139;
    wire signal_select_404;
    wire [31:0] signal_mux_140;
    wire signal_select_405;
    wire [31:0] signal_mux_141;
    wire [31:0] signal_and_126;
    wire [31:0] signal_not_43;
    wire [31:0] signal_and_127;
    wire [31:0] signal_or_22;
    wire signal_eq_49;
    wire [31:0] signal_mux_142;
    wire [15:0] signal_select_406;
    wire [15:0] signal_select_407;
    wire [31:0] signal_cat_103;
    wire [7:0] signal_select_408;
    wire [23:0] signal_select_409;
    wire [31:0] signal_cat_104;
    wire [3:0] signal_select_410;
    wire [27:0] signal_select_411;
    wire [31:0] signal_cat_105;
    wire [1:0] signal_select_412;
    wire [29:0] signal_select_413;
    wire [31:0] signal_cat_106;
    wire signal_select_414;
    wire [30:0] signal_select_415;
    wire [31:0] signal_cat_107;
    wire signal_wire_23;
    wire signal_xor_1;
    wire [14:0] signal_const_152;
    wire [15:0] signal_cat_108;
    wire [15:0] signal_and_128;
    wire [7:0] signal_select_416;
    wire [15:0] signal_cat_109;
    wire [11:0] signal_select_417;
    wire [15:0] signal_cat_110;
    wire [13:0] signal_select_418;
    wire [15:0] signal_cat_111;
    wire [14:0] signal_select_419;
    wire [15:0] signal_cat_112;
    wire [15:0] signal_wire_24;
    wire [15:0] signal_select_420;
    wire signal_not_44;
    wire signal_and_129;
    wire [15:0] signal_mux_143;
    wire signal_select_421;
    wire signal_select_422;
    wire signal_select_423;
    wire signal_select_424;
    wire signal_select_425;
    wire signal_select_426;
    wire signal_select_427;
    wire signal_select_428;
    wire signal_select_429;
    wire signal_select_430;
    wire signal_select_431;
    wire signal_select_432;
    wire signal_select_433;
    wire signal_select_434;
    wire signal_select_435;
    wire signal_select_436;
    wire [15:0] signal_cat_113;
    wire [15:0] signal_not_45;
    wire [23:0] signal_cat_114;
    wire [23:0] signal_cat_115;
    wire [23:0] signal_cat_116;
    wire [15:0] signal_xor_2;
    wire [15:0] signal_sub_5;
    wire signal_eq_50;
    wire signal_and_130;
    wire [15:0] signal_mux_144;
    wire signal_eq_51;
    wire [15:0] signal_mux_145;
    wire signal_eq_52;
    wire [15:0] signal_mux_146;
    wire [7:0] signal_select_437;
    wire [15:0] signal_cat_117;
    wire [11:0] signal_select_438;
    wire [15:0] signal_cat_118;
    wire [13:0] signal_select_439;
    wire [15:0] signal_cat_119;
    wire [14:0] signal_select_440;
    wire [15:0] signal_cat_120;
    wire signal_select_441;
    wire [15:0] signal_mux_147;
    wire signal_select_442;
    wire [15:0] signal_mux_148;
    wire signal_select_443;
    wire [15:0] signal_mux_149;
    wire signal_select_444;
    wire [15:0] signal_mux_150;
    wire signal_select_445;
    wire [15:0] signal_mux_151;
    wire [7:0] signal_select_446;
    wire [15:0] signal_cat_121;
    wire [11:0] signal_select_447;
    wire [15:0] signal_cat_122;
    wire [13:0] signal_select_448;
    wire [15:0] signal_cat_123;
    wire [14:0] signal_select_449;
    wire [15:0] signal_cat_124;
    wire signal_select_450;
    wire [15:0] signal_mux_152;
    wire signal_select_451;
    wire [15:0] signal_mux_153;
    wire signal_select_452;
    wire [15:0] signal_mux_154;
    wire signal_select_453;
    wire [15:0] signal_mux_155;
    wire signal_select_454;
    wire [15:0] signal_mux_156;
    wire [15:0] signal_or_23;
    wire [7:0] signal_select_455;
    wire [15:0] signal_cat_125;
    wire [11:0] signal_select_456;
    wire [15:0] signal_cat_126;
    wire [13:0] signal_select_457;
    wire [15:0] signal_cat_127;
    wire signal_select_458;
    wire [15:0] signal_mux_157;
    wire signal_select_459;
    wire [15:0] signal_mux_158;
    wire signal_select_460;
    wire [15:0] signal_mux_159;
    wire signal_select_461;
    wire [15:0] signal_mux_160;
    wire signal_select_462;
    wire [15:0] signal_mux_161;
    wire [15:0] mask;
    wire signal_select_463;
    wire signal_and_131;
    wire signal_select_464;
    wire line_bit;
    wire [15:0] signal_cat_128;
    wire signal_wire_25;
    wire signal_select_465;
    wire signal_select_466;
    wire signal_select_467;
    wire signal_select_468;
    wire signal_select_469;
    wire signal_select_470;
    wire signal_select_471;
    wire signal_select_472;
    wire signal_select_473;
    wire signal_select_474;
    wire signal_select_475;
    wire signal_select_476;
    wire signal_select_477;
    wire signal_select_478;
    wire signal_select_479;
    wire signal_select_480;
    wire signal_select_481;
    wire signal_select_482;
    wire signal_select_483;
    wire signal_select_484;
    wire signal_select_485;
    wire signal_select_486;
    wire signal_select_487;
    wire signal_select_488;
    wire signal_select_489;
    wire signal_select_490;
    wire signal_select_491;
    wire signal_select_492;
    wire signal_select_493;
    wire signal_select_494;
    wire signal_select_495;
    wire signal_select_496;
    reg signal_mux_162;
    wire signal_eq_53;
    wire signal_select_497;
    wire signal_select_498;
    wire signal_select_499;
    wire signal_select_500;
    wire signal_select_501;
    wire signal_select_502;
    wire signal_select_503;
    wire signal_select_504;
    wire signal_select_505;
    wire signal_select_506;
    wire signal_select_507;
    wire signal_select_508;
    wire signal_select_509;
    wire signal_select_510;
    wire signal_select_511;
    wire signal_select_512;
    wire signal_select_513;
    wire signal_select_514;
    wire signal_select_515;
    wire signal_select_516;
    wire signal_select_517;
    wire signal_select_518;
    wire signal_select_519;
    wire signal_select_520;
    wire signal_select_521;
    wire signal_select_522;
    wire signal_select_523;
    wire signal_select_524;
    wire signal_select_525;
    wire signal_select_526;
    wire signal_select_527;
    reg [31:0] pins_sampled_reg;
    wire [31:0] pins_sampled;
    wire signal_select_528;
    reg signal_mux_163;
    wire signal_select_529;
    wire signal_select_530;
    wire signal_select_531;
    wire signal_select_532;
    wire signal_select_533;
    wire signal_select_534;
    wire signal_select_535;
    wire signal_select_536;
    wire signal_select_537;
    wire signal_select_538;
    wire signal_select_539;
    wire signal_select_540;
    wire signal_select_541;
    wire signal_select_542;
    wire signal_select_543;
    wire signal_select_544;
    wire signal_select_545;
    wire signal_select_546;
    wire signal_select_547;
    wire signal_select_548;
    wire signal_select_549;
    wire signal_select_550;
    wire signal_select_551;
    wire signal_select_552;
    wire signal_select_553;
    wire signal_select_554;
    wire signal_select_555;
    wire signal_select_556;
    wire signal_select_557;
    wire signal_select_558;
    wire signal_select_559;
    wire signal_select_560;
    wire [4:0] signal_wire_26;
    reg signal_mux_164;
    wire signal_eq_54;
    wire signal_not_46;
    wire signal_eq_55;
    wire signal_and_132;
    wire signal_and_133;
    wire signal_mux_165;
    wire signal_mux_166;
    reg capture_armed_reg;
    wire capture_armed_0;
    wire signal_and_134;
    wire captured;
    wire [23:0] signal_const_193;
    wire [23:0] signal_add_6;
    wire [23:0] signal_mux_167;
    reg [23:0] now_reg;
    wire [23:0] now_0;
    reg [23:0] capture_reg;
    wire [23:0] capture_0;
    wire [15:0] signal_select_561;
    wire [15:0] signal_wire_27;
    wire [15:0] signal_wire_28;
    wire [31:0] crc_init;
    wire [15:0] signal_select_562;
    wire [31:0] signal_cat_129;
    wire [23:0] signal_select_563;
    wire [31:0] signal_cat_130;
    wire [27:0] signal_select_564;
    wire [31:0] signal_cat_131;
    wire [29:0] signal_select_565;
    wire [31:0] signal_cat_132;
    wire [31:0] signal_const_200;
    wire [31:0] signal_const_201;
    wire signal_select_566;
    wire [31:0] signal_mux_168;
    wire signal_select_567;
    wire [31:0] signal_mux_169;
    wire signal_select_568;
    wire [31:0] signal_mux_170;
    wire signal_select_569;
    wire [31:0] signal_mux_171;
    wire signal_select_570;
    wire [31:0] signal_mux_172;
    wire signal_select_571;
    wire [31:0] signal_mux_173;
    wire [31:0] signal_not_47;
    wire [31:0] signal_xor_3;
    wire [30:0] signal_select_572;
    wire [31:0] signal_cat_133;
    wire signal_select_573;
    wire signal_xor_4;
    wire [31:0] signal_mux_174;
    wire [15:0] signal_wire_29;
    wire [15:0] signal_wire_30;
    wire [31:0] crc_poly;
    wire [31:0] signal_xor_5;
    wire [30:0] signal_select_574;
    wire [31:0] signal_cat_134;
    wire signal_select_575;
    wire signal_select_576;
    wire signal_select_577;
    wire signal_select_578;
    wire signal_select_579;
    wire signal_select_580;
    wire signal_select_581;
    wire signal_select_582;
    wire signal_select_583;
    wire signal_select_584;
    wire signal_select_585;
    wire signal_select_586;
    wire signal_select_587;
    wire signal_select_588;
    wire signal_select_589;
    wire signal_select_590;
    wire signal_select_591;
    wire signal_select_592;
    wire signal_select_593;
    wire signal_select_594;
    wire signal_select_595;
    wire signal_select_596;
    wire signal_select_597;
    wire signal_select_598;
    wire signal_select_599;
    wire signal_select_600;
    wire signal_select_601;
    wire signal_select_602;
    wire signal_select_603;
    wire signal_select_604;
    wire signal_select_605;
    wire signal_select_606;
    wire signal_select_607;
    wire [5:0] signal_const_204;
    wire [5:0] signal_sub_6;
    reg signal_mux_175;
    wire crc_out_bit;
    wire signal_select_608;
    wire signal_select_609;
    wire crossing_bit;
    wire signal_mux_176;
    wire signal_select_610;
    wire signal_select_611;
    wire signal_select_612;
    wire signal_select_613;
    wire signal_select_614;
    wire signal_select_615;
    wire signal_select_616;
    wire signal_select_617;
    wire signal_select_618;
    wire signal_select_619;
    wire signal_select_620;
    wire signal_select_621;
    wire signal_select_622;
    wire signal_select_623;
    wire signal_select_624;
    wire signal_select_625;
    wire signal_select_626;
    wire signal_select_627;
    wire signal_select_628;
    wire signal_select_629;
    wire signal_select_630;
    wire signal_select_631;
    wire signal_select_632;
    wire signal_select_633;
    wire signal_select_634;
    wire signal_select_635;
    wire signal_select_636;
    wire signal_select_637;
    wire signal_select_638;
    wire signal_select_639;
    wire signal_select_640;
    wire signal_select_641;
    wire [5:0] signal_wire_31;
    wire [5:0] signal_sub_7;
    reg signal_mux_177;
    wire signal_xor_6;
    wire [31:0] signal_mux_178;
    wire signal_wire_32;
    wire [31:0] signal_mux_179;
    wire [31:0] crc_stepped;
    wire signal_not_48;
    wire signal_or_24;
    wire signal_eq_56;
    wire bit_crosses;
    wire bit_counts;
    wire [31:0] signal_mux_180;
    wire [3:0] signal_const_207;
    wire signal_eq_57;
    wire signal_and_135;
    wire [31:0] crc_next;
    wire [31:0] signal_mux_181;
    wire [31:0] signal_mux_182;
    reg [31:0] crc_reg;
    wire [31:0] crc_0;
    wire [15:0] signal_select_642;
    wire [7:0] signal_select_643;
    wire [15:0] signal_cat_135;
    wire [11:0] signal_select_644;
    wire [15:0] signal_cat_136;
    wire [13:0] signal_select_645;
    wire [15:0] signal_cat_137;
    wire signal_select_646;
    wire [15:0] signal_mux_183;
    wire signal_select_647;
    wire [15:0] signal_mux_184;
    wire signal_select_648;
    wire [15:0] signal_mux_185;
    wire signal_select_649;
    wire [15:0] signal_mux_186;
    wire signal_select_650;
    wire [15:0] signal_mux_187;
    wire [15:0] signal_not_49;
    wire [15:0] signal_select_651;
    wire [15:0] signal_select_652;
    wire [31:0] signal_cat_138;
    wire [23:0] signal_select_653;
    wire [7:0] signal_select_654;
    wire [31:0] signal_cat_139;
    wire [27:0] signal_select_655;
    wire [3:0] signal_select_656;
    wire [31:0] signal_cat_140;
    wire [29:0] signal_select_657;
    wire [1:0] signal_select_658;
    wire [31:0] signal_cat_141;
    wire [30:0] signal_select_659;
    wire signal_select_660;
    wire [31:0] signal_cat_142;
    wire signal_select_661;
    wire [31:0] signal_mux_188;
    wire signal_select_662;
    wire [31:0] signal_mux_189;
    wire signal_select_663;
    wire [31:0] signal_mux_190;
    wire signal_select_664;
    wire [31:0] signal_mux_191;
    wire signal_select_665;
    wire [31:0] signal_mux_192;
    wire [15:0] signal_select_666;
    wire [15:0] signal_and_136;
    reg [15:0] in_source_value;
    wire [15:0] signal_mux_193;
    wire [15:0] in_value;
    wire [7:0] signal_select_667;
    wire [15:0] signal_cat_143;
    wire [11:0] signal_select_668;
    wire [15:0] signal_cat_144;
    wire [13:0] signal_select_669;
    wire [15:0] signal_cat_145;
    wire [14:0] signal_select_670;
    wire [15:0] signal_cat_146;
    wire signal_select_671;
    wire [15:0] signal_mux_194;
    wire signal_select_672;
    wire [15:0] signal_mux_195;
    wire signal_select_673;
    wire [15:0] signal_mux_196;
    wire signal_select_674;
    wire [15:0] signal_mux_197;
    wire signal_select_675;
    wire [15:0] signal_mux_198;
    wire [15:0] signal_or_25;
    wire signal_wire_33;
    wire [15:0] isr_shifted;
    wire signal_not_50;
    wire [4:0] signal_wire_34;
    wire [4:0] signal_select_676;
    wire [5:0] signal_cat_147;
    wire signal_eq_58;
    wire signal_and_137;
    wire [4:0] signal_mux_199;
    wire signal_eq_59;
    wire [4:0] signal_mux_200;
    wire signal_eq_60;
    wire [4:0] signal_mux_201;
    wire [4:0] signal_mux_202;
    wire [4:0] signal_mux_203;
    reg [4:0] isr_count_next_value;
    reg [4:0] isr_count_reg;
    wire [4:0] isr_count_0;
    wire [5:0] signal_cat_148;
    wire [5:0] signal_add_7;
    wire [5:0] signal_const_225;
    wire signal_lt_14;
    wire [4:0] isr_count_next;
    wire signal_lt_15;
    wire signal_not_51;
    wire signal_wire_35;
    wire signal_and_138;
    wire autopush_now;
    wire [15:0] signal_mux_204;
    wire [5:0] signal_select_677;
    wire signal_eq_61;
    wire signal_and_139;
    wire [11:0] signal_const_227;
    wire [5:0] signal_select_678;
    wire [5:0] signal_select_679;
    wire [11:0] signal_cat_149;
    reg [11:0] line_table$15;
    wire [4:0] signal_const_228;
    wire signal_eq_62;
    wire signal_and_140;
    wire [5:0] signal_select_680;
    wire [5:0] signal_select_681;
    wire [11:0] signal_cat_150;
    reg [11:0] line_table$14;
    wire [4:0] signal_const_230;
    wire signal_eq_63;
    wire signal_and_141;
    wire [5:0] signal_select_682;
    wire [5:0] signal_select_683;
    wire [11:0] signal_cat_151;
    reg [11:0] line_table$13;
    wire [4:0] signal_const_232;
    wire signal_eq_64;
    wire signal_and_142;
    wire [5:0] signal_select_684;
    wire [5:0] signal_select_685;
    wire [11:0] signal_cat_152;
    reg [11:0] line_table$12;
    wire [4:0] signal_const_234;
    wire signal_eq_65;
    wire signal_and_143;
    wire [5:0] signal_select_686;
    wire [5:0] signal_select_687;
    wire [11:0] signal_cat_153;
    reg [11:0] line_table$11;
    wire [4:0] signal_const_236;
    wire signal_eq_66;
    wire signal_and_144;
    wire [5:0] signal_select_688;
    wire [5:0] signal_select_689;
    wire [11:0] signal_cat_154;
    reg [11:0] line_table$10;
    wire [4:0] signal_const_238;
    wire signal_eq_67;
    wire signal_and_145;
    wire [5:0] signal_select_690;
    wire [5:0] signal_select_691;
    wire [11:0] signal_cat_155;
    reg [11:0] line_table$9;
    wire [4:0] signal_const_240;
    wire signal_eq_68;
    wire signal_and_146;
    wire [5:0] signal_select_692;
    wire [5:0] signal_select_693;
    wire [11:0] signal_cat_156;
    reg [11:0] line_table$8;
    wire signal_eq_69;
    wire signal_and_147;
    wire [5:0] signal_select_694;
    wire [5:0] signal_select_695;
    wire [11:0] signal_cat_157;
    reg [11:0] line_table$7;
    wire [4:0] signal_const_244;
    wire signal_eq_70;
    wire signal_and_148;
    wire [5:0] signal_select_696;
    wire [5:0] signal_select_697;
    wire [11:0] signal_cat_158;
    reg [11:0] line_table$6;
    wire [4:0] signal_const_246;
    wire signal_eq_71;
    wire signal_and_149;
    wire [5:0] signal_select_698;
    wire [5:0] signal_select_699;
    wire [11:0] signal_cat_159;
    reg [11:0] line_table$5;
    wire [4:0] signal_const_248;
    wire signal_eq_72;
    wire signal_and_150;
    wire [5:0] signal_select_700;
    wire [5:0] signal_select_701;
    wire [11:0] signal_cat_160;
    reg [11:0] line_table$4;
    wire [4:0] signal_const_250;
    wire signal_eq_73;
    wire signal_and_151;
    wire [5:0] signal_select_702;
    wire [5:0] signal_select_703;
    wire [11:0] signal_cat_161;
    reg [11:0] line_table$3;
    wire signal_eq_74;
    wire signal_and_152;
    wire [5:0] signal_select_704;
    wire [5:0] signal_select_705;
    wire [11:0] signal_cat_162;
    reg [11:0] line_table$2;
    wire signal_eq_75;
    wire signal_and_153;
    wire [5:0] signal_select_706;
    wire [5:0] signal_select_707;
    wire [11:0] signal_cat_163;
    reg [11:0] line_table$1;
    wire signal_eq_76;
    wire signal_and_154;
    wire [5:0] signal_select_708;
    wire [5:0] signal_select_709;
    wire [11:0] signal_cat_164;
    reg [11:0] line_table$0;
    wire [3:0] line_rx_start;
    wire [3:0] signal_select_710;
    wire [3:0] signal_mux_205;
    wire [3:0] signal_mux_206;
    reg [3:0] line_rx_reg;
    wire [3:0] line_rx_0;
    wire [5:0] signal_select_711;
    wire [5:0] signal_select_712;
    wire signal_select_713;
    wire signal_select_714;
    wire signal_select_715;
    wire signal_select_716;
    wire signal_select_717;
    wire signal_select_718;
    wire signal_select_719;
    wire signal_select_720;
    wire signal_select_721;
    wire signal_select_722;
    wire signal_select_723;
    wire signal_select_724;
    wire signal_select_725;
    wire signal_select_726;
    wire signal_select_727;
    wire signal_select_728;
    wire signal_select_729;
    wire signal_select_730;
    wire signal_select_731;
    wire signal_select_732;
    wire signal_select_733;
    wire signal_select_734;
    wire signal_select_735;
    wire signal_select_736;
    wire signal_select_737;
    wire signal_select_738;
    wire signal_select_739;
    wire signal_select_740;
    wire signal_select_741;
    wire signal_select_742;
    wire signal_select_743;
    wire [15:0] signal_select_744;
    wire [15:0] signal_select_745;
    wire [31:0] signal_cat_165;
    wire [7:0] signal_select_746;
    wire [23:0] signal_select_747;
    wire [31:0] signal_cat_166;
    wire [3:0] signal_select_748;
    wire [27:0] signal_select_749;
    wire [31:0] signal_cat_167;
    wire [1:0] signal_select_750;
    wire [29:0] signal_select_751;
    wire [31:0] signal_cat_168;
    wire signal_select_752;
    wire [30:0] signal_select_753;
    wire [31:0] signal_cat_169;
    wire [15:0] signal_cat_170;
    wire [31:0] signal_cat_171;
    wire signal_select_754;
    wire [31:0] signal_mux_207;
    wire signal_select_755;
    wire [31:0] signal_mux_208;
    wire signal_select_756;
    wire [31:0] signal_mux_209;
    wire signal_select_757;
    wire [31:0] signal_mux_210;
    wire signal_select_758;
    wire [31:0] signal_mux_211;
    wire [31:0] signal_and_155;
    wire [15:0] signal_select_759;
    wire [15:0] signal_select_760;
    wire [31:0] signal_cat_172;
    wire [7:0] signal_select_761;
    wire [23:0] signal_select_762;
    wire [31:0] signal_cat_173;
    wire [3:0] signal_select_763;
    wire [27:0] signal_select_764;
    wire [31:0] signal_cat_174;
    wire [1:0] signal_select_765;
    wire [29:0] signal_select_766;
    wire [31:0] signal_cat_175;
    wire signal_select_767;
    wire [30:0] signal_select_768;
    wire [31:0] signal_cat_176;
    wire [7:0] signal_select_769;
    wire [15:0] signal_cat_177;
    wire [11:0] signal_select_770;
    wire [15:0] signal_cat_178;
    wire [13:0] signal_select_771;
    wire [15:0] signal_cat_179;
    wire signal_select_772;
    wire [15:0] signal_mux_212;
    wire signal_select_773;
    wire [15:0] signal_mux_213;
    wire signal_select_774;
    wire [15:0] signal_mux_214;
    wire signal_select_775;
    wire [15:0] signal_mux_215;
    wire signal_select_776;
    wire [15:0] signal_mux_216;
    wire [15:0] signal_not_52;
    wire [31:0] signal_cat_180;
    wire signal_select_777;
    wire [31:0] signal_mux_217;
    wire signal_select_778;
    wire [31:0] signal_mux_218;
    wire signal_select_779;
    wire [31:0] signal_mux_219;
    wire signal_select_780;
    wire [31:0] signal_mux_220;
    wire signal_select_781;
    wire [31:0] signal_mux_221;
    wire [31:0] signal_and_156;
    wire [31:0] signal_not_53;
    wire [15:0] signal_select_782;
    wire [15:0] signal_select_783;
    wire [31:0] signal_cat_181;
    wire [7:0] signal_select_784;
    wire [23:0] signal_select_785;
    wire [31:0] signal_cat_182;
    wire [3:0] signal_select_786;
    wire [27:0] signal_select_787;
    wire [31:0] signal_cat_183;
    wire [1:0] signal_select_788;
    wire [29:0] signal_select_789;
    wire [31:0] signal_cat_184;
    wire signal_select_790;
    wire [30:0] signal_select_791;
    wire [31:0] signal_cat_185;
    wire signal_not_54;
    wire signal_select_792;
    reg flip_bit_reg;
    wire flip_bit_0;
    wire signal_not_55;
    wire [1:0] signal_cat_186;
    wire [15:0] signal_cat_187;
    wire [31:0] signal_cat_188;
    wire signal_select_793;
    wire [31:0] signal_mux_222;
    wire signal_select_794;
    wire [31:0] signal_mux_223;
    wire signal_select_795;
    wire [31:0] signal_mux_224;
    wire signal_select_796;
    wire [31:0] signal_mux_225;
    wire signal_select_797;
    wire [31:0] signal_mux_226;
    wire [31:0] signal_and_157;
    wire [15:0] signal_select_798;
    wire [15:0] signal_select_799;
    wire [31:0] signal_cat_189;
    wire [7:0] signal_select_800;
    wire [23:0] signal_select_801;
    wire [31:0] signal_cat_190;
    wire [3:0] signal_select_802;
    wire [27:0] signal_select_803;
    wire [31:0] signal_cat_191;
    wire [1:0] signal_select_804;
    wire [29:0] signal_select_805;
    wire [31:0] signal_cat_192;
    wire signal_select_806;
    wire [31:0] signal_mux_227;
    wire signal_select_807;
    wire [31:0] signal_mux_228;
    wire signal_select_808;
    wire [31:0] signal_mux_229;
    wire signal_select_809;
    wire [31:0] signal_mux_230;
    wire signal_select_810;
    wire [31:0] signal_mux_231;
    wire [31:0] signal_and_158;
    wire [31:0] signal_not_56;
    wire [31:0] signal_and_159;
    wire [31:0] signal_or_26;
    wire signal_mux_232;
    wire signal_eq_77;
    wire manchester_out;
    wire signal_eq_78;
    wire signal_and_160;
    wire signal_and_161;
    wire starts_manchester_bit;
    wire signal_mux_233;
    wire signal_mux_234;
    reg flip_pending_reg;
    wire flip_pending_0;
    wire [31:0] pin_out_flipped;
    wire [31:0] signal_and_162;
    wire [31:0] pin_out_side;
    wire [31:0] pin_out_base;
    wire signal_select_811;
    reg out_pin;
    wire signal_select_812;
    wire signal_and_163;
    wire signal_eq_79;
    wire signal_and_164;
    wire signal_and_165;
    wire signal_select_813;
    wire signal_select_814;
    wire signal_select_815;
    wire signal_mux_235;
    wire signal_mux_236;
    wire signal_not_57;
    wire signal_eq_80;
    wire signal_and_166;
    wire signal_and_167;
    wire signal_and_168;
    wire signal_mux_237;
    wire signal_mux_238;
    reg line_flag_reg;
    wire line_flag_0;
    wire line_stuffs;
    wire [21:0] signal_inst_1;
    wire signal_select_816;
    wire signal_xor_7;
    wire [5:0] line_tx_entry;
    wire [3:0] signal_select_817;
    wire signal_eq_81;
    wire signal_wire_36;
    wire signal_not_58;
    wire signal_and_169;
    wire line_out;
    wire signal_eq_82;
    wire signal_and_170;
    wire signal_and_171;
    wire line_steps_out;
    wire [3:0] signal_mux_239;
    wire [3:0] signal_mux_240;
    reg [3:0] line_tx_reg;
    wire [3:0] line_tx_0;
    wire [3:0] signal_mux_241;
    reg [11:0] line_pair;
    wire [5:0] signal_select_818;
    wire line_steps_in;
    wire signal_mux_242;
    wire signal_mux_243;
    reg line_last_reg;
    wire line_last_0;
    wire [4:0] signal_wire_37;
    wire signal_eq_83;
    wire signal_wire_38;
    wire line_write;
    wire signal_and_172;
    wire [15:0] signal_wire_39;
    wire [8:0] signal_select_819;
    reg [8:0] line_modes;
    wire signal_select_820;
    wire signal_and_173;
    wire signal_select_821;
    wire signal_select_822;
    wire signal_select_823;
    wire signal_select_824;
    wire signal_select_825;
    wire signal_select_826;
    wire signal_select_827;
    wire signal_select_828;
    wire signal_select_829;
    wire signal_select_830;
    wire signal_select_831;
    wire signal_select_832;
    wire signal_select_833;
    wire signal_select_834;
    wire signal_select_835;
    wire signal_select_836;
    wire signal_select_837;
    wire signal_select_838;
    wire signal_select_839;
    wire signal_select_840;
    wire signal_select_841;
    wire signal_select_842;
    wire signal_select_843;
    wire signal_select_844;
    wire signal_select_845;
    wire signal_select_846;
    wire signal_select_847;
    wire signal_select_848;
    wire signal_select_849;
    wire signal_select_850;
    wire signal_select_851;
    wire signal_select_852;
    reg line_pin;
    wire signal_xor_8;
    wire [5:0] line_rx_entry;
    wire signal_select_853;
    wire signal_eq_84;
    wire signal_eq_85;
    wire signal_eq_86;
    reg is_opcode$2;
    wire signal_wire_40;
    wire signal_and_174;
    wire signal_and_175;
    wire line_in;
    wire line_drop;
    wire [15:0] signal_mux_244;
    reg [15:0] isr_next;
    reg [15:0] isr_reg;
    wire [15:0] isr_0;
    wire [15:0] signal_xor_9;
    wire [15:0] signal_sub_8;
    wire [15:0] signal_add_8;
    reg [15:0] signal_mux_245;
    wire signal_eq_87;
    wire [15:0] signal_mux_246;
    wire [15:0] signal_cat_193;
    wire signal_eq_88;
    wire [15:0] signal_mux_247;
    wire signal_eq_89;
    wire [15:0] signal_mux_248;
    wire signal_eq_90;
    wire [15:0] signal_mux_249;
    reg [15:0] p_next;
    reg [15:0] p_reg;
    wire [15:0] p_0;
    wire [15:0] signal_xor_10;
    wire [15:0] signal_sub_9;
    wire [15:0] signal_add_9;
    reg [15:0] signal_mux_250;
    wire signal_eq_91;
    wire [15:0] signal_mux_251;
    wire [15:0] signal_cat_194;
    wire signal_eq_92;
    wire [15:0] signal_mux_252;
    wire signal_eq_93;
    wire [15:0] signal_mux_253;
    wire signal_eq_94;
    wire [15:0] signal_mux_254;
    wire [15:0] signal_const_303;
    wire [15:0] signal_sub_10;
    wire signal_eq_95;
    wire [15:0] signal_mux_255;
    reg [15:0] y_next;
    reg [15:0] y_reg;
    wire [15:0] y_0;
    reg [15:0] signal_mux_256;
    wire [2:0] d$alu_reg$binary_variant;
    wire [2:0] d$alu_imm;
    wire [12:0] signal_const_305;
    wire [15:0] signal_cat_195;
    wire d$alu_is_reg;
    wire [15:0] alu_operand;
    wire [15:0] signal_add_10;
    wire [1:0] d$alu_op$binary_variant;
    reg [15:0] signal_mux_257;
    wire [1:0] d$alu_dest$binary_variant;
    wire signal_eq_96;
    wire [15:0] signal_mux_258;
    wire [4:0] d$set_value;
    wire [15:0] signal_cat_196;
    wire [2:0] signal_const_308;
    wire [2:0] d$set_dest$binary_variant;
    wire signal_eq_97;
    wire [15:0] signal_mux_259;
    wire signal_eq_98;
    wire [15:0] signal_mux_260;
    wire signal_eq_99;
    wire [15:0] signal_mux_261;
    wire [15:0] signal_sub_11;
    wire [3:0] d$jmp_cond$binary_variant;
    wire signal_eq_100;
    wire [15:0] signal_mux_262;
    reg [15:0] x_next;
    reg [15:0] x_reg;
    wire [15:0] x_0;
    wire [23:0] signal_cat_197;
    wire [7:0] signal_select_854;
    wire [15:0] signal_cat_198;
    wire [11:0] signal_select_855;
    wire [15:0] signal_cat_199;
    wire [13:0] signal_select_856;
    wire [15:0] signal_cat_200;
    wire signal_select_857;
    wire [15:0] signal_mux_263;
    wire signal_select_858;
    wire [15:0] signal_mux_264;
    wire signal_select_859;
    wire [15:0] signal_mux_265;
    wire signal_select_860;
    wire [15:0] signal_mux_266;
    wire [4:0] signal_wire_41;
    wire signal_select_861;
    wire [15:0] signal_mux_267;
    wire [15:0] signal_not_59;
    wire [15:0] signal_select_862;
    wire [15:0] signal_select_863;
    wire [31:0] signal_cat_201;
    wire [23:0] signal_select_864;
    wire [7:0] signal_select_865;
    wire [31:0] signal_cat_202;
    wire [27:0] signal_select_866;
    wire [3:0] signal_select_867;
    wire [31:0] signal_cat_203;
    wire [29:0] signal_select_868;
    wire [1:0] signal_select_869;
    wire [31:0] signal_cat_204;
    wire [30:0] signal_select_870;
    wire signal_select_871;
    wire [31:0] signal_cat_205;
    wire signal_select_872;
    wire [31:0] signal_mux_268;
    wire signal_select_873;
    wire [31:0] signal_mux_269;
    wire signal_select_874;
    wire [31:0] signal_mux_270;
    wire signal_select_875;
    wire [31:0] signal_mux_271;
    wire [4:0] signal_wire_42;
    wire signal_select_876;
    wire [31:0] signal_mux_272;
    wire [15:0] signal_select_877;
    wire [15:0] signal_and_176;
    wire [23:0] signal_cat_206;
    wire [2:0] d$mov_source$binary_variant;
    reg [23:0] mov_value24;
    wire [15:0] signal_select_878;
    wire [1:0] d$mov_op$binary_variant;
    reg [15:0] mov_value;
    wire signal_eq_101;
    wire [15:0] signal_mux_273;
    wire [7:0] signal_select_879;
    wire [15:0] signal_cat_207;
    wire [11:0] signal_select_880;
    wire [15:0] signal_cat_208;
    wire [13:0] signal_select_881;
    wire [15:0] signal_cat_209;
    wire [14:0] signal_select_882;
    wire [15:0] signal_cat_210;
    wire signal_select_883;
    wire [15:0] signal_mux_274;
    wire signal_select_884;
    wire [15:0] signal_mux_275;
    wire signal_select_885;
    wire [15:0] signal_mux_276;
    wire signal_select_886;
    wire [15:0] signal_mux_277;
    wire signal_select_887;
    wire [15:0] signal_mux_278;
    wire [7:0] signal_select_888;
    wire [15:0] signal_cat_211;
    wire [11:0] signal_select_889;
    wire [15:0] signal_cat_212;
    wire [13:0] signal_select_890;
    wire [15:0] signal_cat_213;
    wire [14:0] signal_select_891;
    wire [15:0] signal_cat_214;
    wire signal_select_892;
    wire [15:0] signal_mux_279;
    wire signal_select_893;
    wire [15:0] signal_mux_280;
    wire signal_select_894;
    wire [15:0] signal_mux_281;
    wire signal_select_895;
    wire [15:0] signal_mux_282;
    wire signal_select_896;
    wire [15:0] signal_mux_283;
    wire [15:0] osr_shifted;
    reg [15:0] osr_next;
    reg [15:0] osr_reg;
    wire [15:0] osr_0;
    wire signal_wire_43;
    wire flush_0;
    wire signal_not_60;
    wire signal_and_177;
    wire signal_and_178;
    wire signal_or_27;
    wire signal_and_179;
    wire tx_pop;
    wire [15:0] signal_wire_44;
    wire signal_wire_45;
    wire [21:0] signal_inst_2;
    wire signal_select_897;
    wire signal_not_61;
    wire signal_not_62;
    wire pull_fifo;
    wire pull_ok;
    wire [15:0] signal_mux_284;
    wire signal_eq_102;
    reg is_opcode$3;
    wire signal_and_180;
    wire pulls_data;
    wire [3:0] signal_const_334;
    wire signal_eq_103;
    wire signal_and_181;
    wire seeks;
    wire signal_or_28;
    wire signal_mux_285;
    reg data_moved_reg;
    wire data_moved;
    wire signal_not_63;
    wire signal_wire_46;
    wire [4:0] signal_wire_47;
    wire [3:0] signal_const_336;
    wire signal_eq_104;
    wire pulls;
    wire [4:0] signal_mux_286;
    wire [4:0] osr_count_zero;
    wire [2:0] d$mov_dest$binary_variant;
    wire signal_eq_105;
    wire [4:0] signal_mux_287;
    wire [4:0] signal_select_898;
    wire [5:0] signal_cat_215;
    wire [4:0] osr_count_before;
    wire [5:0] signal_cat_216;
    wire [5:0] signal_add_11;
    wire signal_lt_16;
    wire [4:0] osr_count_next;
    reg [4:0] osr_count_next_value;
    reg [4:0] osr_count_reg;
    wire [4:0] osr_count_0;
    wire signal_lt_17;
    wire signal_not_64;
    wire signal_wire_48;
    wire pull_now;
    wire pull_data;
    wire pull_data_ok;
    wire [15:0] osr_before;
    wire signal_select_899;
    wire [15:0] signal_mux_288;
    wire signal_select_900;
    wire [15:0] signal_mux_289;
    wire signal_select_901;
    wire [15:0] signal_mux_290;
    wire signal_select_902;
    wire [15:0] signal_mux_291;
    wire [4:0] shift_back;
    wire signal_select_903;
    wire [15:0] signal_mux_292;
    wire [15:0] signal_and_182;
    wire signal_wire_49;
    wire [15:0] osr_out_value;
    wire signal_eq_106;
    wire [3:0] signal_const_344;
    wire signal_eq_107;
    wire signal_and_183;
    wire signal_and_184;
    wire signal_mux_293;
    wire [3:0] d$sys_op$binary_variant;
    wire signal_eq_108;
    wire signal_eq_109;
    reg is_opcode$7;
    wire signal_and_185;
    wire signal_and_186;
    wire signal_mux_294;
    wire signal_mux_295;
    reg crc_sending_reg;
    wire crc_sending_0;
    wire signal_and_187;
    wire [15:0] out_value;
    wire [31:0] signal_cat_217;
    wire signal_select_904;
    wire [31:0] signal_mux_296;
    wire signal_select_905;
    wire [31:0] signal_mux_297;
    wire signal_select_906;
    wire [31:0] signal_mux_298;
    wire signal_select_907;
    wire [31:0] signal_mux_299;
    wire signal_select_908;
    wire [31:0] signal_mux_300;
    wire [31:0] signal_and_188;
    wire [15:0] signal_select_909;
    wire [15:0] signal_select_910;
    wire [31:0] signal_cat_218;
    wire [7:0] signal_select_911;
    wire [23:0] signal_select_912;
    wire [31:0] signal_cat_219;
    wire [3:0] signal_select_913;
    wire [27:0] signal_select_914;
    wire [31:0] signal_cat_220;
    wire [1:0] signal_select_915;
    wire [29:0] signal_select_916;
    wire [31:0] signal_cat_221;
    wire signal_select_917;
    wire [30:0] signal_select_918;
    wire [31:0] signal_cat_222;
    wire [7:0] signal_select_919;
    wire [15:0] signal_cat_223;
    wire [11:0] signal_select_920;
    wire [15:0] signal_cat_224;
    wire [13:0] signal_select_921;
    wire [15:0] signal_cat_225;
    wire signal_select_922;
    wire [15:0] signal_mux_301;
    wire signal_select_923;
    wire [15:0] signal_mux_302;
    wire signal_select_924;
    wire [15:0] signal_mux_303;
    wire signal_select_925;
    wire [15:0] signal_mux_304;
    wire [4:0] d$shift_count;
    wire signal_select_926;
    wire [15:0] signal_mux_305;
    wire [15:0] signal_not_65;
    wire [31:0] signal_cat_226;
    wire signal_select_927;
    wire [31:0] signal_mux_306;
    wire signal_select_928;
    wire [31:0] signal_mux_307;
    wire signal_select_929;
    wire [31:0] signal_mux_308;
    wire signal_select_930;
    wire [31:0] signal_mux_309;
    wire [4:0] signal_wire_50;
    wire signal_select_931;
    wire [31:0] signal_mux_310;
    wire [31:0] signal_and_189;
    wire [31:0] signal_not_66;
    wire [31:0] signal_and_190;
    wire [31:0] signal_or_29;
    wire [2:0] d$out_dest$binary_variant;
    wire [2:0] d$in_source$binary_variant;
    wire signal_eq_110;
    wire [31:0] signal_mux_311;
    wire [15:0] signal_select_932;
    wire [15:0] signal_select_933;
    wire [31:0] signal_cat_227;
    wire [7:0] signal_select_934;
    wire [23:0] signal_select_935;
    wire [31:0] signal_cat_228;
    wire [3:0] signal_select_936;
    wire [27:0] signal_select_937;
    wire [31:0] signal_cat_229;
    wire [1:0] signal_select_938;
    wire [29:0] signal_select_939;
    wire [31:0] signal_cat_230;
    wire signal_select_940;
    wire [30:0] signal_select_941;
    wire [31:0] signal_cat_231;
    wire [1:0] signal_select_942;
    wire [1:0] signal_select_943;
    wire [4:0] signal_select_944;
    wire signal_select_945;
    wire [1:0] signal_cat_232;
    reg [1:0] d$side_set;
    wire [15:0] signal_cat_233;
    wire [31:0] signal_cat_234;
    wire signal_select_946;
    wire [31:0] signal_mux_312;
    wire signal_select_947;
    wire [31:0] signal_mux_313;
    wire signal_select_948;
    wire [31:0] signal_mux_314;
    wire signal_select_949;
    wire [31:0] signal_mux_315;
    wire signal_select_950;
    wire [31:0] signal_mux_316;
    wire [31:0] signal_and_191;
    wire [15:0] signal_select_951;
    wire [15:0] signal_select_952;
    wire [31:0] signal_cat_235;
    wire [7:0] signal_select_953;
    wire [23:0] signal_select_954;
    wire [31:0] signal_cat_236;
    wire [3:0] signal_select_955;
    wire [27:0] signal_select_956;
    wire [31:0] signal_cat_237;
    wire [1:0] signal_select_957;
    wire [29:0] signal_select_958;
    wire [31:0] signal_cat_238;
    wire signal_select_959;
    wire [30:0] signal_select_960;
    wire [31:0] signal_cat_239;
    wire [7:0] signal_select_961;
    wire [15:0] signal_cat_240;
    wire [11:0] signal_select_962;
    wire [15:0] signal_cat_241;
    wire [13:0] signal_select_963;
    wire [15:0] signal_cat_242;
    wire signal_select_964;
    wire [15:0] signal_mux_317;
    wire signal_select_965;
    wire [15:0] signal_mux_318;
    wire signal_select_966;
    wire [15:0] signal_mux_319;
    wire signal_select_967;
    wire [15:0] signal_mux_320;
    wire [1:0] signal_wire_51;
    wire [4:0] signal_cat_243;
    wire signal_select_968;
    wire [15:0] signal_mux_321;
    wire [15:0] signal_not_67;
    wire [31:0] signal_cat_244;
    wire signal_select_969;
    wire [31:0] signal_mux_322;
    wire signal_select_970;
    wire [31:0] signal_mux_323;
    wire signal_select_971;
    wire [31:0] signal_mux_324;
    wire signal_select_972;
    wire [31:0] signal_mux_325;
    wire [4:0] signal_wire_52;
    wire signal_select_973;
    wire [31:0] signal_mux_326;
    wire [31:0] signal_and_192;
    wire [31:0] signal_not_68;
    wire [31:0] signal_and_193;
    wire [31:0] pin_dir_side;
    wire signal_wire_53;
    wire [31:0] pin_dir_base;
    wire [2:0] d$opcode$binary_variant;
    reg [31:0] pin_dir_next;
    reg [31:0] pin_dir_reg;
    wire [31:0] pin_dir_0;
    wire signal_select_974;
    wire signal_mux_327;
    wire signal_select_975;
    wire signal_select_976;
    wire signal_or_30;
    wire signal_select_977;
    wire signal_select_978;
    wire signal_or_31;
    wire signal_select_979;
    wire signal_select_980;
    wire signal_or_32;
    wire signal_select_981;
    wire signal_select_982;
    wire signal_or_33;
    wire signal_select_983;
    wire signal_select_984;
    wire signal_or_34;
    wire signal_select_985;
    wire signal_select_986;
    wire signal_or_35;
    wire signal_select_987;
    wire signal_select_988;
    wire signal_or_36;
    wire signal_select_989;
    wire signal_select_990;
    wire signal_or_37;
    wire signal_select_991;
    wire signal_select_992;
    wire signal_select_993;
    wire [31:0] signal_wire_54;
    wire signal_select_994;
    wire [31:0] sample;
    wire [31:0] signal_and_194;
    wire signal_eq_111;
    wire wait_pin_cur;
    wire signal_eq_112;
    reg [15:0] word;
    wire [1:0] d$wait_source$binary_variant;
    reg wait_ready;
    wire signal_not_69;
    wire gnd;
    wire signal_eq_113;
    reg is_opcode$1;
    wire wait_holds;
    wire signal_not_70;
    wire advance;
    wire signal_or_38;
    wire ir_load;
    wire signal_eq_114;
    reg is_opcode$0;
    wire jmp_go;
    wire [8:0] signal_mux_328;
    wire [8:0] signal_mux_329;
    wire [8:0] fetch_addr;
    wire signal_or_39;
    wire signal_not_71;
    wire free_0;
    wire signal_wire_55;
    wire program_read;
    wire [8:0] signal_mux_330;
    wire [8:0] signal_mux_331;
    wire signal_wire_56;
    wire program_write;
    wire vdd;
    wire [15:0] signal_inst_3;
    wire [15:0] signal_wire_57;
    wire [2:0] signal_select_995;
    reg signal_mux_332;
    reg decode_ok_0;
    wire signal_not_72;
    wire signal_and_195;
    wire signal_mux_333;
    wire signal_wire_58;
    wire signal_mux_334;
    wire signal_wire_59;
    wire signal_wire_60;
    wire signal_wire_61;
    wire starting;
    reg start_0;
    wire halted_next;
    reg halted_reg;
    wire halted_0;
    wire signal_not_73;
    wire signal_and_196;
    wire issue;
    wire go;
    wire op_go;
    wire [31:0] signal_mux_335;
    reg [31:0] pin_out_reg;
    wire [31:0] pin_out_0;
    assign signal_select = signal_inst_1[21:21];
    assign signal_select_1 = signal_inst_1[20:17];
    assign signal_select_2 = signal_inst_1[16:2];
    assign signal_and = pushed & signal_wire_18;
    assign signal_cat = { is_opcode$7,
                          is_opcode$6,
                          is_opcode$5,
                          is_opcode$4,
                          is_opcode$3,
                          is_opcode$2,
                          is_opcode$1,
                          is_opcode$0 };
    assign signal_const = 16'b0000000000000000;
    assign signal_select_3 = signal_inst[15:0];
    assign signal_select_4 = signal_inst[20:20];
    assign rx_head_0 = signal_select_4 ? signal_const : signal_select_3;
    assign signal_select_5 = signal_inst[19:16];
    assign signal_select_6 = signal_inst_2[19:16];
    assign signal_or = signal_and_28 | signal_and_23;
    assign signal_or_1 = signal_or | signal_and_21;
    assign signal_or_2 = signal_or_1 | signal_and_19;
    assign signal_or_3 = signal_or_2 | signal_or_9;
    assign signal_const_1 = 1'b0;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            faulted_0 <= signal_const_1;
        else
            if (signal_or_3)
                faulted_0 <= vdd;
    end
    assign signal_not = ~ capture_level;
    assign signal_and_1 = holding & capture_level;
    assign signal_or_4 = seen | signal_and_1;
    assign signal_mux = releases ? seen : signal_or_4;
    assign signal_mux_1 = arms ? gnd : signal_mux;
    assign signal_mux_2 = halted_0 ? gnd : signal_mux_1;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            signal_reg <= signal_const_1;
        else
            signal_reg <= signal_mux_2;
    end
    assign seen = signal_reg;
    assign signal_eq = d$wait_polarity == signal_wire_25;
    assign d$wait_index = word[4:0];
    assign signal_eq_1 = d$wait_index == signal_wire_26;
    assign signal_const_4 = 2'b01;
    assign signal_eq_2 = d$wait_source$binary_variant == signal_const_4;
    assign signal_const_5 = 2'b00;
    assign signal_eq_3 = d$wait_source$binary_variant == signal_const_5;
    assign signal_or_5 = signal_eq_3 | signal_eq_2;
    assign signal_and_2 = advance & signal_wire;
    assign signal_and_3 = signal_and_2 & is_opcode$1;
    assign signal_and_4 = signal_and_3 & signal_or_5;
    assign signal_and_5 = signal_and_4 & signal_eq_1;
    assign releases = signal_and_5 & signal_eq;
    assign signal_mux_3 = releases ? gnd : holding;
    assign signal_mux_4 = arms ? vdd : signal_mux_3;
    assign signal_mux_5 = halted_0 ? gnd : signal_mux_4;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            signal_reg_1 <= signal_const_1;
        else
            signal_reg_1 <= signal_mux_5;
    end
    assign holding = signal_reg_1;
    assign signal_and_6 = holding & seen;
    assign second_edge = signal_and_6 & signal_not;
    assign signal_select_7 = sample[31:31];
    assign signal_select_8 = sample[30:30];
    assign signal_select_9 = sample[29:29];
    assign signal_select_10 = sample[28:28];
    assign signal_select_11 = sample[27:27];
    assign signal_select_12 = sample[26:26];
    assign signal_select_13 = sample[25:25];
    assign signal_select_14 = sample[24:24];
    assign signal_select_15 = sample[23:23];
    assign signal_select_16 = sample[22:22];
    assign signal_select_17 = sample[21:21];
    assign signal_select_18 = sample[20:20];
    assign signal_select_19 = sample[19:19];
    assign signal_select_20 = sample[18:18];
    assign signal_select_21 = sample[17:17];
    assign signal_select_22 = sample[16:16];
    assign signal_select_23 = sample[15:15];
    assign signal_select_24 = sample[14:14];
    assign signal_select_25 = sample[13:13];
    assign signal_select_26 = sample[12:12];
    assign signal_select_27 = sample[11:11];
    assign signal_select_28 = sample[10:10];
    assign signal_select_29 = sample[9:9];
    assign signal_select_30 = sample[8:8];
    assign signal_select_31 = sample[7:7];
    assign signal_select_32 = sample[6:6];
    assign signal_select_33 = sample[5:5];
    assign signal_select_34 = sample[4:4];
    assign signal_select_35 = sample[3:3];
    assign signal_select_36 = sample[2:2];
    assign signal_select_37 = sample[1:1];
    assign signal_select_38 = sample[0:0];
    always @* begin
        case (signal_wire_26)
        0:
            signal_mux_6 <= signal_select_38;
        1:
            signal_mux_6 <= signal_select_37;
        2:
            signal_mux_6 <= signal_select_36;
        3:
            signal_mux_6 <= signal_select_35;
        4:
            signal_mux_6 <= signal_select_34;
        5:
            signal_mux_6 <= signal_select_33;
        6:
            signal_mux_6 <= signal_select_32;
        7:
            signal_mux_6 <= signal_select_31;
        8:
            signal_mux_6 <= signal_select_30;
        9:
            signal_mux_6 <= signal_select_29;
        10:
            signal_mux_6 <= signal_select_28;
        11:
            signal_mux_6 <= signal_select_27;
        12:
            signal_mux_6 <= signal_select_26;
        13:
            signal_mux_6 <= signal_select_25;
        14:
            signal_mux_6 <= signal_select_24;
        15:
            signal_mux_6 <= signal_select_23;
        16:
            signal_mux_6 <= signal_select_22;
        17:
            signal_mux_6 <= signal_select_21;
        18:
            signal_mux_6 <= signal_select_20;
        19:
            signal_mux_6 <= signal_select_19;
        20:
            signal_mux_6 <= signal_select_18;
        21:
            signal_mux_6 <= signal_select_17;
        22:
            signal_mux_6 <= signal_select_16;
        23:
            signal_mux_6 <= signal_select_15;
        24:
            signal_mux_6 <= signal_select_14;
        25:
            signal_mux_6 <= signal_select_13;
        26:
            signal_mux_6 <= signal_select_12;
        27:
            signal_mux_6 <= signal_select_11;
        28:
            signal_mux_6 <= signal_select_10;
        29:
            signal_mux_6 <= signal_select_9;
        30:
            signal_mux_6 <= signal_select_8;
        default:
            signal_mux_6 <= signal_select_7;
        endcase
    end
    assign capture_level = signal_mux_6 == signal_wire_25;
    assign signal_const_6 = 4'b0111;
    assign signal_eq_4 = d$sys_op$binary_variant == signal_const_6;
    assign signal_and_7 = is_opcode$7 & signal_eq_4;
    assign arms = advance & signal_and_7;
    assign armed_at_level = arms & capture_level;
    assign signal_or_6 = armed_at_level | second_edge;
    assign signal_wire = premises$single_edge;
    assign edge_off = signal_wire & signal_or_6;
    assign signal_lt = p_0 < signal_wire_1;
    assign signal_wire_1 = premises$period$value;
    assign signal_eq_5 = p_0 == signal_wire_1;
    assign signal_not_1 = ~ signal_eq_5;
    assign signal_wire_2 = premises$floor;
    assign signal_mux_7 = signal_wire_2 ? signal_lt : signal_not_1;
    assign signal_wire_3 = premises$period$valid;
    assign signal_const_8 = 2'b10;
    assign signal_eq_6 = d$alu_dest$binary_variant == signal_const_8;
    assign signal_and_8 = is_opcode$6 & signal_eq_6;
    assign signal_const_9 = 3'b110;
    assign signal_eq_7 = d$out_dest$binary_variant == signal_const_9;
    assign signal_and_9 = is_opcode$3 & signal_eq_7;
    assign signal_eq_8 = d$mov_dest$binary_variant == signal_const_9;
    assign signal_const_11 = 3'b100;
    assign signal_eq_9 = signal_select_995 == signal_const_11;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            is_opcode$4 <= gnd;
        else
            if (ir_load)
                is_opcode$4 <= signal_eq_9;
    end
    assign signal_and_10 = is_opcode$4 & signal_eq_8;
    assign signal_or_7 = signal_and_10 | signal_and_9;
    assign writes_p = signal_or_7 | signal_and_8;
    assign signal_and_11 = advance & writes_p;
    assign signal_mux_8 = signal_and_11 ? vdd : p_loaded;
    assign signal_eq_10 = d$set_dest$binary_variant == signal_const_11;
    assign signal_const_13 = 3'b101;
    assign signal_eq_11 = signal_select_995 == signal_const_13;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            is_opcode$5 <= gnd;
        else
            if (ir_load)
                is_opcode$5 <= signal_eq_11;
    end
    assign sets_p = is_opcode$5 & signal_eq_10;
    assign signal_and_12 = advance & sets_p;
    assign signal_mux_9 = signal_and_12 ? gnd : signal_mux_8;
    assign signal_mux_10 = start_0 ? gnd : signal_mux_9;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            signal_reg_2 <= signal_const_1;
        else
            signal_reg_2 <= signal_mux_10;
    end
    assign p_loaded = signal_reg_2;
    assign signal_const_14 = 3'b010;
    assign signal_eq_12 = d$alu_reg$binary_variant == signal_const_14;
    assign signal_eq_13 = d$alu_op$binary_variant == signal_const_5;
    assign signal_const_16 = 2'b11;
    assign signal_eq_14 = d$alu_dest$binary_variant == signal_const_16;
    assign signal_eq_15 = signal_select_995 == signal_const_9;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            is_opcode$6 <= gnd;
        else
            if (ir_load)
                is_opcode$6 <= signal_eq_15;
    end
    assign signal_and_13 = is_opcode$6 & signal_eq_14;
    assign signal_and_14 = signal_and_13 & signal_eq_13;
    assign signal_and_15 = signal_and_14 & d$alu_is_reg;
    assign signal_and_16 = signal_and_15 & signal_eq_12;
    assign signal_or_8 = advances_deadline | signal_and_16;
    assign uses_p = advance & signal_or_8;
    assign signal_and_17 = uses_p & p_loaded;
    assign signal_and_18 = signal_and_17 & signal_wire_3;
    assign period_off = signal_and_18 & signal_mux_7;
    assign signal_or_9 = period_off | edge_off;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            fault$assumption_0 <= signal_const_1;
        else
            if (signal_or_9)
                fault$assumption_0 <= vdd;
    end
    assign signal_not_2 = ~ decode_ok_0;
    assign signal_and_19 = issue & signal_not_2;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            fault$decode_0 <= signal_const_1;
        else
            if (signal_and_19)
                fault$decode_0 <= vdd;
    end
    assign signal_const_20 = 24'b000000000000000000000000;
    assign signal_sub = now_0 - t_0;
    assign signal_eq_16 = signal_sub == signal_const_20;
    assign signal_not_3 = ~ signal_eq_16;
    assign signal_sub_1 = now_0 - t_0;
    assign signal_select_39 = signal_sub_1[23:23];
    assign signal_not_4 = ~ signal_select_39;
    assign deadline_late = signal_not_4 & signal_not_3;
    assign signal_and_20 = op_go & releases_deadline;
    assign signal_and_21 = signal_and_20 & deadline_late;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            fault$missed_deadline_0 <= signal_const_1;
        else
            if (signal_and_21)
                fault$missed_deadline_0 <= vdd;
    end
    assign signal_and_22 = op_go & pushes;
    assign signal_and_23 = signal_and_22 & rx_full;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            fault$overflow_0 <= signal_const_1;
        else
            if (signal_and_23)
                fault$overflow_0 <= vdd;
    end
    assign signal_and_24 = pulls & signal_select_897;
    assign signal_and_25 = pull_data & data_moved;
    assign signal_and_26 = pull_fifo & signal_select_897;
    assign signal_or_10 = signal_and_26 | signal_and_25;
    assign signal_and_27 = is_opcode$3 & signal_or_10;
    assign signal_or_11 = signal_and_27 | signal_and_24;
    assign signal_and_28 = op_go & signal_or_11;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            fault$underflow_0 <= signal_const_1;
        else
            if (signal_and_28)
                fault$underflow_0 <= vdd;
    end
    assign signal_wire_4 = clear_irq;
    assign signal_mux_11 = signal_wire_4 ? gnd : irq_0;
    assign signal_const_25 = 4'b0010;
    assign signal_eq_17 = d$sys_op$binary_variant == signal_const_25;
    assign signal_and_29 = is_opcode$7 & signal_eq_17;
    assign signal_and_30 = op_go & signal_and_29;
    assign signal_mux_12 = signal_and_30 ? vdd : signal_mux_11;
    assign signal_wire_5 = signal_mux_12;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            irq_0 <= signal_const_1;
        else
            irq_0 <= signal_wire_5;
    end
    assign signal_const_26 = 9'b000000000;
    assign signal_select_40 = x_0[8:0];
    assign signal_const_28 = 9'b000000001;
    assign signal_add = data_ptr_0 + signal_const_28;
    assign signal_mux_13 = pulls_data ? signal_add : data_ptr_0;
    assign signal_mux_14 = seeks ? signal_select_40 : signal_mux_13;
    assign signal_or_12 = starting | start_0;
    assign signal_mux_15 = signal_or_12 ? signal_const_26 : signal_mux_14;
    assign data_ptr_next = signal_mux_15;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            data_ptr_reg <= signal_const_26;
        else
            data_ptr_reg <= data_ptr_next;
    end
    assign data_ptr_0 = data_ptr_reg;
    assign signal_and_31 = issue & flip_pending_0;
    assign signal_or_13 = op_go | signal_and_31;
    assign signal_const_29 = 32'b00000000000000000000000000000000;
    assign signal_select_41 = signal_mux_19[31:16];
    assign signal_select_42 = signal_mux_19[15:0];
    assign signal_cat_1 = { signal_select_42,
                            signal_select_41 };
    assign signal_select_43 = signal_mux_18[31:24];
    assign signal_select_44 = signal_mux_18[23:0];
    assign signal_cat_2 = { signal_select_44,
                            signal_select_43 };
    assign signal_select_45 = signal_mux_17[31:28];
    assign signal_select_46 = signal_mux_17[27:0];
    assign signal_cat_3 = { signal_select_46,
                            signal_select_45 };
    assign signal_select_47 = signal_mux_16[31:30];
    assign signal_select_48 = signal_mux_16[29:0];
    assign signal_cat_4 = { signal_select_48,
                            signal_select_47 };
    assign signal_select_49 = signal_cat_7[31:31];
    assign signal_select_50 = signal_cat_7[30:0];
    assign signal_cat_5 = { signal_select_50,
                            signal_select_49 };
    assign signal_const_30 = 11'b00000000000;
    assign signal_cat_6 = { signal_const_30,
                            d$set_value };
    assign signal_cat_7 = { signal_const,
                            signal_cat_6 };
    assign signal_select_51 = signal_wire_21[0:0];
    assign signal_mux_16 = signal_select_51 ? signal_cat_5 : signal_cat_7;
    assign signal_select_52 = signal_wire_21[1:1];
    assign signal_mux_17 = signal_select_52 ? signal_cat_4 : signal_mux_16;
    assign signal_select_53 = signal_wire_21[2:2];
    assign signal_mux_18 = signal_select_53 ? signal_cat_3 : signal_mux_17;
    assign signal_select_54 = signal_wire_21[3:3];
    assign signal_mux_19 = signal_select_54 ? signal_cat_2 : signal_mux_18;
    assign signal_select_55 = signal_wire_21[4:4];
    assign signal_mux_20 = signal_select_55 ? signal_cat_1 : signal_mux_19;
    assign signal_and_32 = signal_mux_20 & signal_and_33;
    assign signal_const_32 = 32'b00001111111111111111111111100000;
    assign signal_select_56 = signal_mux_29[31:16];
    assign signal_select_57 = signal_mux_29[15:0];
    assign signal_cat_8 = { signal_select_57,
                            signal_select_56 };
    assign signal_select_58 = signal_mux_28[31:24];
    assign signal_select_59 = signal_mux_28[23:0];
    assign signal_cat_9 = { signal_select_59,
                            signal_select_58 };
    assign signal_select_60 = signal_mux_27[31:28];
    assign signal_select_61 = signal_mux_27[27:0];
    assign signal_cat_10 = { signal_select_61,
                             signal_select_60 };
    assign signal_select_62 = signal_mux_26[31:30];
    assign signal_select_63 = signal_mux_26[29:0];
    assign signal_cat_11 = { signal_select_63,
                             signal_select_62 };
    assign signal_select_64 = signal_cat_16[31:31];
    assign signal_select_65 = signal_cat_16[30:0];
    assign signal_cat_12 = { signal_select_65,
                             signal_select_64 };
    assign signal_const_34 = 8'b00000000;
    assign signal_select_66 = signal_mux_23[7:0];
    assign signal_cat_13 = { signal_select_66,
                             signal_const_34 };
    assign signal_const_35 = 4'b0000;
    assign signal_select_67 = signal_mux_22[11:0];
    assign signal_cat_14 = { signal_select_67,
                             signal_const_35 };
    assign signal_select_68 = signal_mux_21[13:0];
    assign signal_cat_15 = { signal_select_68,
                             signal_const_5 };
    assign signal_const_37 = 16'b1111111111111110;
    assign signal_const_38 = 16'b1111111111111111;
    assign signal_select_69 = signal_cat_86[0:0];
    assign signal_mux_21 = signal_select_69 ? signal_const_37 : signal_const_38;
    assign signal_select_70 = signal_cat_86[1:1];
    assign signal_mux_22 = signal_select_70 ? signal_cat_15 : signal_mux_21;
    assign signal_select_71 = signal_cat_86[2:2];
    assign signal_mux_23 = signal_select_71 ? signal_cat_14 : signal_mux_22;
    assign signal_select_72 = signal_cat_86[3:3];
    assign signal_mux_24 = signal_select_72 ? signal_cat_13 : signal_mux_23;
    assign signal_select_73 = signal_cat_86[4:4];
    assign signal_mux_25 = signal_select_73 ? signal_const : signal_mux_24;
    assign signal_not_5 = ~ signal_mux_25;
    assign signal_cat_16 = { signal_const,
                             signal_not_5 };
    assign signal_select_74 = signal_wire_21[0:0];
    assign signal_mux_26 = signal_select_74 ? signal_cat_12 : signal_cat_16;
    assign signal_select_75 = signal_wire_21[1:1];
    assign signal_mux_27 = signal_select_75 ? signal_cat_11 : signal_mux_26;
    assign signal_select_76 = signal_wire_21[2:2];
    assign signal_mux_28 = signal_select_76 ? signal_cat_10 : signal_mux_27;
    assign signal_select_77 = signal_wire_21[3:3];
    assign signal_mux_29 = signal_select_77 ? signal_cat_9 : signal_mux_28;
    assign signal_select_78 = signal_wire_21[4:4];
    assign signal_mux_30 = signal_select_78 ? signal_cat_8 : signal_mux_29;
    assign signal_and_33 = signal_mux_30 & signal_const_32;
    assign signal_not_6 = ~ signal_and_33;
    assign signal_and_34 = pin_out_base & signal_not_6;
    assign signal_or_14 = signal_and_34 | signal_and_32;
    assign signal_const_40 = 3'b000;
    assign signal_eq_18 = d$set_dest$binary_variant == signal_const_40;
    assign signal_mux_31 = signal_eq_18 ? signal_or_14 : pin_out_base;
    assign signal_select_79 = signal_mux_35[31:16];
    assign signal_select_80 = signal_mux_35[15:0];
    assign signal_cat_17 = { signal_select_80,
                             signal_select_79 };
    assign signal_select_81 = signal_mux_34[31:24];
    assign signal_select_82 = signal_mux_34[23:0];
    assign signal_cat_18 = { signal_select_82,
                             signal_select_81 };
    assign signal_select_83 = signal_mux_33[31:28];
    assign signal_select_84 = signal_mux_33[27:0];
    assign signal_cat_19 = { signal_select_84,
                             signal_select_83 };
    assign signal_select_85 = signal_mux_32[31:30];
    assign signal_select_86 = signal_mux_32[29:0];
    assign signal_cat_20 = { signal_select_86,
                             signal_select_85 };
    assign signal_select_87 = signal_cat_22[31:31];
    assign signal_select_88 = signal_cat_22[30:0];
    assign signal_cat_21 = { signal_select_88,
                             signal_select_87 };
    assign signal_cat_22 = { signal_const,
                             mov_value };
    assign signal_select_89 = signal_wire_50[0:0];
    assign signal_mux_32 = signal_select_89 ? signal_cat_21 : signal_cat_22;
    assign signal_select_90 = signal_wire_50[1:1];
    assign signal_mux_33 = signal_select_90 ? signal_cat_20 : signal_mux_32;
    assign signal_select_91 = signal_wire_50[2:2];
    assign signal_mux_34 = signal_select_91 ? signal_cat_19 : signal_mux_33;
    assign signal_select_92 = signal_wire_50[3:3];
    assign signal_mux_35 = signal_select_92 ? signal_cat_18 : signal_mux_34;
    assign signal_select_93 = signal_wire_50[4:4];
    assign signal_mux_36 = signal_select_93 ? signal_cat_17 : signal_mux_35;
    assign signal_and_35 = signal_mux_36 & signal_and_36;
    assign signal_select_94 = signal_mux_45[31:16];
    assign signal_select_95 = signal_mux_45[15:0];
    assign signal_cat_23 = { signal_select_95,
                             signal_select_94 };
    assign signal_select_96 = signal_mux_44[31:24];
    assign signal_select_97 = signal_mux_44[23:0];
    assign signal_cat_24 = { signal_select_97,
                             signal_select_96 };
    assign signal_select_98 = signal_mux_43[31:28];
    assign signal_select_99 = signal_mux_43[27:0];
    assign signal_cat_25 = { signal_select_99,
                             signal_select_98 };
    assign signal_select_100 = signal_mux_42[31:30];
    assign signal_select_101 = signal_mux_42[29:0];
    assign signal_cat_26 = { signal_select_101,
                             signal_select_100 };
    assign signal_select_102 = signal_cat_31[31:31];
    assign signal_select_103 = signal_cat_31[30:0];
    assign signal_cat_27 = { signal_select_103,
                             signal_select_102 };
    assign signal_select_104 = signal_mux_39[7:0];
    assign signal_cat_28 = { signal_select_104,
                             signal_const_34 };
    assign signal_select_105 = signal_mux_38[11:0];
    assign signal_cat_29 = { signal_select_105,
                             signal_const_35 };
    assign signal_select_106 = signal_mux_37[13:0];
    assign signal_cat_30 = { signal_select_106,
                             signal_const_5 };
    assign signal_select_107 = signal_wire_22[0:0];
    assign signal_mux_37 = signal_select_107 ? signal_const_37 : signal_const_38;
    assign signal_select_108 = signal_wire_22[1:1];
    assign signal_mux_38 = signal_select_108 ? signal_cat_30 : signal_mux_37;
    assign signal_select_109 = signal_wire_22[2:2];
    assign signal_mux_39 = signal_select_109 ? signal_cat_29 : signal_mux_38;
    assign signal_select_110 = signal_wire_22[3:3];
    assign signal_mux_40 = signal_select_110 ? signal_cat_28 : signal_mux_39;
    assign signal_select_111 = signal_wire_22[4:4];
    assign signal_mux_41 = signal_select_111 ? signal_const : signal_mux_40;
    assign signal_not_7 = ~ signal_mux_41;
    assign signal_cat_31 = { signal_const,
                             signal_not_7 };
    assign signal_select_112 = signal_wire_50[0:0];
    assign signal_mux_42 = signal_select_112 ? signal_cat_27 : signal_cat_31;
    assign signal_select_113 = signal_wire_50[1:1];
    assign signal_mux_43 = signal_select_113 ? signal_cat_26 : signal_mux_42;
    assign signal_select_114 = signal_wire_50[2:2];
    assign signal_mux_44 = signal_select_114 ? signal_cat_25 : signal_mux_43;
    assign signal_select_115 = signal_wire_50[3:3];
    assign signal_mux_45 = signal_select_115 ? signal_cat_24 : signal_mux_44;
    assign signal_select_116 = signal_wire_50[4:4];
    assign signal_mux_46 = signal_select_116 ? signal_cat_23 : signal_mux_45;
    assign signal_and_36 = signal_mux_46 & signal_const_32;
    assign signal_not_8 = ~ signal_and_36;
    assign signal_and_37 = pin_out_base & signal_not_8;
    assign signal_or_15 = signal_and_37 | signal_and_35;
    assign signal_eq_19 = d$mov_dest$binary_variant == signal_const_40;
    assign signal_mux_47 = signal_eq_19 ? signal_or_15 : pin_out_base;
    assign signal_select_117 = signal_mux_51[31:16];
    assign signal_select_118 = signal_mux_51[15:0];
    assign signal_cat_32 = { signal_select_118,
                             signal_select_117 };
    assign signal_select_119 = signal_mux_50[31:24];
    assign signal_select_120 = signal_mux_50[23:0];
    assign signal_cat_33 = { signal_select_120,
                             signal_select_119 };
    assign signal_select_121 = signal_mux_49[31:28];
    assign signal_select_122 = signal_mux_49[27:0];
    assign signal_cat_34 = { signal_select_122,
                             signal_select_121 };
    assign signal_select_123 = signal_mux_48[31:30];
    assign signal_select_124 = signal_mux_48[29:0];
    assign signal_cat_35 = { signal_select_124,
                             signal_select_123 };
    assign signal_select_125 = signal_cat_39[31:31];
    assign signal_select_126 = signal_cat_39[30:0];
    assign signal_cat_36 = { signal_select_126,
                             signal_select_125 };
    assign signal_not_9 = ~ signal_select_127;
    assign signal_select_127 = out_value[0:0];
    assign signal_cat_37 = { signal_select_127,
                             signal_not_9 };
    assign signal_const_51 = 14'b00000000000000;
    assign signal_cat_38 = { signal_const_51,
                             signal_cat_37 };
    assign signal_cat_39 = { signal_const,
                             signal_cat_38 };
    assign signal_select_128 = signal_wire_50[0:0];
    assign signal_mux_48 = signal_select_128 ? signal_cat_36 : signal_cat_39;
    assign signal_select_129 = signal_wire_50[1:1];
    assign signal_mux_49 = signal_select_129 ? signal_cat_35 : signal_mux_48;
    assign signal_select_130 = signal_wire_50[2:2];
    assign signal_mux_50 = signal_select_130 ? signal_cat_34 : signal_mux_49;
    assign signal_select_131 = signal_wire_50[3:3];
    assign signal_mux_51 = signal_select_131 ? signal_cat_33 : signal_mux_50;
    assign signal_select_132 = signal_wire_50[4:4];
    assign signal_mux_52 = signal_select_132 ? signal_cat_32 : signal_mux_51;
    assign signal_and_38 = signal_mux_52 & signal_and_39;
    assign signal_select_133 = signal_mux_56[31:16];
    assign signal_select_134 = signal_mux_56[15:0];
    assign signal_cat_40 = { signal_select_134,
                             signal_select_133 };
    assign signal_select_135 = signal_mux_55[31:24];
    assign signal_select_136 = signal_mux_55[23:0];
    assign signal_cat_41 = { signal_select_136,
                             signal_select_135 };
    assign signal_select_137 = signal_mux_54[31:28];
    assign signal_select_138 = signal_mux_54[27:0];
    assign signal_cat_42 = { signal_select_138,
                             signal_select_137 };
    assign signal_select_139 = signal_mux_53[31:30];
    assign signal_select_140 = signal_mux_53[29:0];
    assign signal_cat_43 = { signal_select_140,
                             signal_select_139 };
    assign signal_const_54 = 32'b00000000000000000000000000000110;
    assign signal_const_55 = 32'b00000000000000000000000000000011;
    assign signal_select_141 = signal_wire_50[0:0];
    assign signal_mux_53 = signal_select_141 ? signal_const_54 : signal_const_55;
    assign signal_select_142 = signal_wire_50[1:1];
    assign signal_mux_54 = signal_select_142 ? signal_cat_43 : signal_mux_53;
    assign signal_select_143 = signal_wire_50[2:2];
    assign signal_mux_55 = signal_select_143 ? signal_cat_42 : signal_mux_54;
    assign signal_select_144 = signal_wire_50[3:3];
    assign signal_mux_56 = signal_select_144 ? signal_cat_41 : signal_mux_55;
    assign signal_select_145 = signal_wire_50[4:4];
    assign signal_mux_57 = signal_select_145 ? signal_cat_40 : signal_mux_56;
    assign signal_and_39 = signal_mux_57 & signal_const_32;
    assign signal_not_10 = ~ signal_and_39;
    assign signal_and_40 = pin_out_base & signal_not_10;
    assign signal_or_16 = signal_and_40 | signal_and_38;
    assign signal_select_146 = signal_mux_61[31:16];
    assign signal_select_147 = signal_mux_61[15:0];
    assign signal_cat_44 = { signal_select_147,
                             signal_select_146 };
    assign signal_select_148 = signal_mux_60[31:24];
    assign signal_select_149 = signal_mux_60[23:0];
    assign signal_cat_45 = { signal_select_149,
                             signal_select_148 };
    assign signal_select_150 = signal_mux_59[31:28];
    assign signal_select_151 = signal_mux_59[27:0];
    assign signal_cat_46 = { signal_select_151,
                             signal_select_150 };
    assign signal_select_152 = signal_mux_58[31:30];
    assign signal_select_153 = signal_mux_58[29:0];
    assign signal_cat_47 = { signal_select_153,
                             signal_select_152 };
    assign signal_select_154 = signal_cat_51[31:31];
    assign signal_select_155 = signal_cat_51[30:0];
    assign signal_cat_48 = { signal_select_155,
                             signal_select_154 };
    assign signal_select_156 = line_modes[2:2];
    assign signal_and_41 = signal_select_156 & out_pin;
    assign signal_select_157 = line_tx_entry[4:4];
    assign line_level = signal_select_157 ^ signal_and_41;
    assign signal_not_11 = ~ line_level;
    assign signal_cat_49 = { signal_not_11,
                             line_level };
    assign signal_cat_50 = { signal_const_51,
                             signal_cat_49 };
    assign out_pins_value = line_out ? signal_cat_50 : out_value;
    assign signal_cat_51 = { signal_const,
                             out_pins_value };
    assign signal_select_158 = signal_wire_50[0:0];
    assign signal_mux_58 = signal_select_158 ? signal_cat_48 : signal_cat_51;
    assign signal_select_159 = signal_wire_50[1:1];
    assign signal_mux_59 = signal_select_159 ? signal_cat_47 : signal_mux_58;
    assign signal_select_160 = signal_wire_50[2:2];
    assign signal_mux_60 = signal_select_160 ? signal_cat_46 : signal_mux_59;
    assign signal_select_161 = signal_wire_50[3:3];
    assign signal_mux_61 = signal_select_161 ? signal_cat_45 : signal_mux_60;
    assign signal_select_162 = signal_wire_50[4:4];
    assign signal_mux_62 = signal_select_162 ? signal_cat_44 : signal_mux_61;
    assign signal_and_42 = signal_mux_62 & signal_and_43;
    assign signal_select_163 = signal_mux_72[31:16];
    assign signal_select_164 = signal_mux_72[15:0];
    assign signal_cat_52 = { signal_select_164,
                             signal_select_163 };
    assign signal_select_165 = signal_mux_71[31:24];
    assign signal_select_166 = signal_mux_71[23:0];
    assign signal_cat_53 = { signal_select_166,
                             signal_select_165 };
    assign signal_select_167 = signal_mux_70[31:28];
    assign signal_select_168 = signal_mux_70[27:0];
    assign signal_cat_54 = { signal_select_168,
                             signal_select_167 };
    assign signal_select_169 = signal_mux_69[31:30];
    assign signal_select_170 = signal_mux_69[29:0];
    assign signal_cat_55 = { signal_select_170,
                             signal_select_169 };
    assign signal_select_171 = signal_cat_60[31:31];
    assign signal_select_172 = signal_cat_60[30:0];
    assign signal_cat_56 = { signal_select_172,
                             signal_select_171 };
    assign signal_select_173 = signal_mux_65[7:0];
    assign signal_cat_57 = { signal_select_173,
                             signal_const_34 };
    assign signal_select_174 = signal_mux_64[11:0];
    assign signal_cat_58 = { signal_select_174,
                             signal_const_35 };
    assign signal_select_175 = signal_mux_63[13:0];
    assign signal_cat_59 = { signal_select_175,
                             signal_const_5 };
    assign signal_select_176 = out_pins_count[0:0];
    assign signal_mux_63 = signal_select_176 ? signal_const_37 : signal_const_38;
    assign signal_select_177 = out_pins_count[1:1];
    assign signal_mux_64 = signal_select_177 ? signal_cat_59 : signal_mux_63;
    assign signal_select_178 = out_pins_count[2:2];
    assign signal_mux_65 = signal_select_178 ? signal_cat_58 : signal_mux_64;
    assign signal_select_179 = out_pins_count[3:3];
    assign signal_mux_66 = signal_select_179 ? signal_cat_57 : signal_mux_65;
    assign signal_const_65 = 5'b00010;
    assign signal_lt_1 = signal_wire_22 < signal_const_65;
    assign signal_not_12 = ~ signal_lt_1;
    assign signal_mux_67 = signal_not_12 ? signal_const_65 : signal_wire_22;
    assign out_pins_count = line_out ? signal_mux_67 : d$shift_count;
    assign signal_select_180 = out_pins_count[4:4];
    assign signal_mux_68 = signal_select_180 ? signal_const : signal_mux_66;
    assign signal_not_13 = ~ signal_mux_68;
    assign signal_cat_60 = { signal_const,
                             signal_not_13 };
    assign signal_select_181 = signal_wire_50[0:0];
    assign signal_mux_69 = signal_select_181 ? signal_cat_56 : signal_cat_60;
    assign signal_select_182 = signal_wire_50[1:1];
    assign signal_mux_70 = signal_select_182 ? signal_cat_55 : signal_mux_69;
    assign signal_select_183 = signal_wire_50[2:2];
    assign signal_mux_71 = signal_select_183 ? signal_cat_54 : signal_mux_70;
    assign signal_select_184 = signal_wire_50[3:3];
    assign signal_mux_72 = signal_select_184 ? signal_cat_53 : signal_mux_71;
    assign signal_select_185 = signal_wire_50[4:4];
    assign signal_mux_73 = signal_select_185 ? signal_cat_52 : signal_mux_72;
    assign signal_and_43 = signal_mux_73 & signal_const_32;
    assign signal_not_14 = ~ signal_and_43;
    assign signal_and_44 = pin_out_base & signal_not_14;
    assign signal_or_17 = signal_and_44 | signal_and_42;
    assign signal_mux_74 = manchester_out ? signal_or_16 : signal_or_17;
    assign signal_eq_20 = d$out_dest$binary_variant == signal_const_40;
    assign signal_mux_75 = signal_eq_20 ? signal_mux_74 : pin_out_base;
    always @* begin
        case (d$opcode$binary_variant)
        0:
            pin_out_next <= pin_out_base;
        1:
            pin_out_next <= pin_out_base;
        2:
            pin_out_next <= pin_out_base;
        3:
            pin_out_next <= signal_mux_75;
        4:
            pin_out_next <= signal_mux_47;
        5:
            pin_out_next <= signal_mux_31;
        6:
            pin_out_next <= pin_out_base;
        default:
            pin_out_next <= pin_out_base;
        endcase
    end
    assign signal_not_15 = ~ is_opcode$0;
    assign signal_not_16 = ~ start_0;
    assign signal_const_68 = 5'b00000;
    assign signal_const_71 = 5'b00001;
    assign signal_const_72 = 5'b00111;
    assign signal_and_45 = signal_select_944 & signal_const_72;
    assign signal_and_46 = signal_select_944 & signal_const_72;
    assign signal_const_74 = 5'b01111;
    assign signal_and_47 = signal_select_944 & signal_const_74;
    always @* begin
        case (signal_wire_51)
        0:
            d$delay <= signal_select_944;
        1:
            d$delay <= signal_and_47;
        2:
            d$delay <= signal_and_46;
        default:
            d$delay <= signal_and_45;
        endcase
    end
    assign signal_sub_2 = stall_0 - signal_const_71;
    assign signal_eq_21 = stall_0 == signal_const_68;
    assign signal_not_17 = ~ signal_eq_21;
    assign signal_mux_76 = signal_not_17 ? signal_sub_2 : stall_0;
    assign signal_mux_77 = advance ? d$delay : signal_mux_76;
    assign signal_mux_78 = jmp_go ? signal_const_71 : signal_mux_77;
    assign stall_next = start_0 ? signal_const_68 : signal_mux_78;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            stall_reg <= signal_const_68;
        else
            stall_reg <= stall_next;
    end
    assign stall_0 = stall_reg;
    assign signal_eq_22 = stall_0 == signal_const_68;
    assign signal_const_77 = 4'b0001;
    assign signal_eq_23 = d$sys_op$binary_variant == signal_const_77;
    assign signal_and_48 = is_opcode$7 & signal_eq_23;
    assign signal_and_49 = op_go & signal_and_48;
    assign signal_mux_79 = signal_and_49 ? vdd : halted_0;
    assign signal_const_78 = 4'b1010;
    assign signal_select_186 = signal_wire_57[3:0];
    assign signal_lt_2 = signal_select_186 < signal_const_78;
    assign signal_select_187 = signal_wire_57[7:4];
    assign signal_eq_24 = signal_select_187 == signal_const_35;
    assign signal_and_50 = signal_eq_24 & signal_lt_2;
    assign signal_select_188 = signal_wire_57[2:0];
    assign signal_lt_3 = signal_select_188 < signal_const_13;
    assign signal_select_189 = signal_wire_57[3:3];
    assign signal_not_18 = ~ signal_select_189;
    assign signal_or_18 = signal_not_18 | signal_lt_3;
    assign signal_select_190 = signal_wire_57[5:4];
    assign signal_lt_4 = signal_select_190 < signal_const_16;
    assign signal_and_51 = signal_lt_4 & signal_or_18;
    assign signal_select_191 = signal_wire_57[7:5];
    assign signal_lt_5 = signal_select_191 < signal_const_13;
    assign signal_select_192 = signal_wire_57[4:3];
    assign signal_lt_6 = signal_select_192 < signal_const_16;
    assign signal_const_84 = 5'b10000;
    assign signal_lt_7 = signal_const_84 < signal_select_193;
    assign signal_not_19 = ~ signal_lt_7;
    assign signal_select_193 = signal_wire_57[4:0];
    assign signal_lt_8 = signal_select_193 < signal_const_71;
    assign signal_not_20 = ~ signal_lt_8;
    assign signal_and_52 = signal_not_20 & signal_not_19;
    assign signal_eq_25 = signal_select_293 == signal_const_68;
    assign signal_eq_26 = signal_select_293 == signal_const_68;
    assign signal_const_88 = 6'b100000;
    assign signal_cat_61 = { gnd,
                             signal_select_293 };
    assign signal_lt_9 = signal_cat_61 < signal_const_88;
    assign signal_cat_62 = { gnd,
                             signal_select_293 };
    assign signal_lt_10 = signal_cat_62 < signal_const_88;
    assign signal_select_194 = signal_wire_57[6:5];
    always @* begin
        case (signal_select_194)
        0:
            signal_mux_80 <= signal_lt_10;
        1:
            signal_mux_80 <= signal_lt_9;
        2:
            signal_mux_80 <= signal_eq_26;
        default:
            signal_mux_80 <= signal_eq_25;
        endcase
    end
    assign signal_const_90 = 4'b1100;
    assign signal_select_195 = signal_wire_57[12:9];
    assign signal_lt_11 = signal_select_195 < signal_const_90;
    assign signal_wire_6 = program_write$data;
    assign signal_wire_7 = program_write$addr;
    assign signal_wire_8 = program_read$value;
    assign signal_eq_27 = signal_const_26 == signal_wire_10;
    assign signal_mux_81 = signal_eq_27 ? signal_wire_9 : signal_const_28;
    assign signal_add_1 = pc_next + signal_const_28;
    assign signal_eq_28 = pc_next == signal_wire_10;
    assign signal_mux_82 = signal_eq_28 ? signal_wire_9 : signal_add_1;
    assign signal_wire_9 = config$wrap_bottom;
    assign signal_add_2 = pc_0 + signal_const_28;
    assign signal_wire_10 = config$wrap_top;
    assign d$jmp_target = word[8:0];
    assign signal_not_21 = ~ rx_full;
    assign signal_not_22 = ~ signal_select_897;
    assign signal_select_196 = signal_inst_1[1:1];
    assign line_owed = signal_select_196;
    assign signal_or_19 = line_flag_0 | line_owed;
    assign signal_add_3 = stuff_run_0 + signal_const_71;
    assign stuff_run_max = 5'b11111;
    assign signal_eq_29 = stuff_run_0 == stuff_run_max;
    assign signal_mux_83 = signal_eq_29 ? stuff_run_0 : signal_add_3;
    assign signal_wire_11 = config$stuff_level;
    assign signal_eq_30 = crossing_bit == signal_wire_11;
    assign signal_mux_84 = signal_eq_30 ? signal_mux_83 : signal_const_68;
    assign signal_mux_85 = bit_counts ? signal_mux_84 : stuff_run_0;
    assign signal_const_104 = 4'b0110;
    assign signal_eq_31 = d$sys_op$binary_variant == signal_const_104;
    assign signal_and_53 = is_opcode$7 & signal_eq_31;
    assign stuff_run_next = signal_and_53 ? signal_const_68 : signal_mux_85;
    assign signal_mux_86 = go ? stuff_run_next : stuff_run_0;
    assign signal_mux_87 = start_0 ? signal_const_68 : signal_mux_86;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            stuff_run_reg <= signal_const_68;
        else
            stuff_run_reg <= signal_mux_87;
    end
    assign stuff_run_0 = stuff_run_reg;
    assign signal_lt_12 = stuff_run_0 < signal_wire_12;
    assign signal_not_23 = ~ signal_lt_12;
    assign signal_wire_12 = config$stuff_threshold;
    assign signal_eq_32 = signal_wire_12 == signal_const_68;
    assign signal_not_24 = ~ signal_eq_32;
    assign signal_and_54 = signal_not_24 & signal_not_23;
    assign signal_mux_88 = signal_wire_40 ? signal_or_19 : signal_and_54;
    assign signal_lt_13 = osr_count_0 < signal_wire_47;
    assign signal_select_197 = sample[31:31];
    assign signal_select_198 = sample[30:30];
    assign signal_select_199 = sample[29:29];
    assign signal_select_200 = sample[28:28];
    assign signal_select_201 = sample[27:27];
    assign signal_select_202 = sample[26:26];
    assign signal_select_203 = sample[25:25];
    assign signal_select_204 = sample[24:24];
    assign signal_select_205 = sample[23:23];
    assign signal_select_206 = sample[22:22];
    assign signal_select_207 = sample[21:21];
    assign signal_select_208 = sample[20:20];
    assign signal_select_209 = sample[19:19];
    assign signal_select_210 = sample[18:18];
    assign signal_select_211 = sample[17:17];
    assign signal_select_212 = sample[16:16];
    assign signal_select_213 = sample[15:15];
    assign signal_select_214 = sample[14:14];
    assign signal_select_215 = sample[13:13];
    assign signal_select_216 = sample[12:12];
    assign signal_select_217 = sample[11:11];
    assign signal_select_218 = sample[10:10];
    assign signal_select_219 = sample[9:9];
    assign signal_select_220 = sample[8:8];
    assign signal_select_221 = sample[7:7];
    assign signal_select_222 = sample[6:6];
    assign signal_select_223 = sample[5:5];
    assign signal_select_224 = sample[4:4];
    assign signal_select_225 = sample[3:3];
    assign signal_select_226 = sample[2:2];
    assign signal_select_227 = sample[1:1];
    assign signal_select_228 = sample[0:0];
    always @* begin
        case (signal_wire_13)
        0:
            signal_mux_89 <= signal_select_228;
        1:
            signal_mux_89 <= signal_select_227;
        2:
            signal_mux_89 <= signal_select_226;
        3:
            signal_mux_89 <= signal_select_225;
        4:
            signal_mux_89 <= signal_select_224;
        5:
            signal_mux_89 <= signal_select_223;
        6:
            signal_mux_89 <= signal_select_222;
        7:
            signal_mux_89 <= signal_select_221;
        8:
            signal_mux_89 <= signal_select_220;
        9:
            signal_mux_89 <= signal_select_219;
        10:
            signal_mux_89 <= signal_select_218;
        11:
            signal_mux_89 <= signal_select_217;
        12:
            signal_mux_89 <= signal_select_216;
        13:
            signal_mux_89 <= signal_select_215;
        14:
            signal_mux_89 <= signal_select_214;
        15:
            signal_mux_89 <= signal_select_213;
        16:
            signal_mux_89 <= signal_select_212;
        17:
            signal_mux_89 <= signal_select_211;
        18:
            signal_mux_89 <= signal_select_210;
        19:
            signal_mux_89 <= signal_select_209;
        20:
            signal_mux_89 <= signal_select_208;
        21:
            signal_mux_89 <= signal_select_207;
        22:
            signal_mux_89 <= signal_select_206;
        23:
            signal_mux_89 <= signal_select_205;
        24:
            signal_mux_89 <= signal_select_204;
        25:
            signal_mux_89 <= signal_select_203;
        26:
            signal_mux_89 <= signal_select_202;
        27:
            signal_mux_89 <= signal_select_201;
        28:
            signal_mux_89 <= signal_select_200;
        29:
            signal_mux_89 <= signal_select_199;
        30:
            signal_mux_89 <= signal_select_198;
        default:
            signal_mux_89 <= signal_select_197;
        endcase
    end
    assign signal_not_25 = ~ signal_mux_89;
    assign signal_select_229 = sample[31:31];
    assign signal_select_230 = sample[30:30];
    assign signal_select_231 = sample[29:29];
    assign signal_select_232 = sample[28:28];
    assign signal_select_233 = sample[27:27];
    assign signal_select_234 = sample[26:26];
    assign signal_select_235 = sample[25:25];
    assign signal_select_236 = sample[24:24];
    assign signal_select_237 = sample[23:23];
    assign signal_select_238 = sample[22:22];
    assign signal_select_239 = sample[21:21];
    assign signal_select_240 = sample[20:20];
    assign signal_select_241 = sample[19:19];
    assign signal_select_242 = sample[18:18];
    assign signal_select_243 = sample[17:17];
    assign signal_select_244 = sample[16:16];
    assign signal_select_245 = sample[15:15];
    assign signal_select_246 = sample[14:14];
    assign signal_select_247 = sample[13:13];
    assign signal_select_248 = sample[12:12];
    assign signal_select_249 = sample[11:11];
    assign signal_select_250 = sample[10:10];
    assign signal_select_251 = sample[9:9];
    assign signal_select_252 = sample[8:8];
    assign signal_select_253 = sample[7:7];
    assign signal_select_254 = sample[6:6];
    assign signal_select_255 = sample[5:5];
    assign signal_select_256 = sample[4:4];
    assign signal_select_257 = sample[3:3];
    assign signal_select_258 = sample[2:2];
    assign signal_select_259 = sample[1:1];
    assign signal_select_260 = sample[0:0];
    assign signal_wire_13 = config$jmp_pin;
    always @* begin
        case (signal_wire_13)
        0:
            signal_mux_90 <= signal_select_260;
        1:
            signal_mux_90 <= signal_select_259;
        2:
            signal_mux_90 <= signal_select_258;
        3:
            signal_mux_90 <= signal_select_257;
        4:
            signal_mux_90 <= signal_select_256;
        5:
            signal_mux_90 <= signal_select_255;
        6:
            signal_mux_90 <= signal_select_254;
        7:
            signal_mux_90 <= signal_select_253;
        8:
            signal_mux_90 <= signal_select_252;
        9:
            signal_mux_90 <= signal_select_251;
        10:
            signal_mux_90 <= signal_select_250;
        11:
            signal_mux_90 <= signal_select_249;
        12:
            signal_mux_90 <= signal_select_248;
        13:
            signal_mux_90 <= signal_select_247;
        14:
            signal_mux_90 <= signal_select_246;
        15:
            signal_mux_90 <= signal_select_245;
        16:
            signal_mux_90 <= signal_select_244;
        17:
            signal_mux_90 <= signal_select_243;
        18:
            signal_mux_90 <= signal_select_242;
        19:
            signal_mux_90 <= signal_select_241;
        20:
            signal_mux_90 <= signal_select_240;
        21:
            signal_mux_90 <= signal_select_239;
        22:
            signal_mux_90 <= signal_select_238;
        23:
            signal_mux_90 <= signal_select_237;
        24:
            signal_mux_90 <= signal_select_236;
        25:
            signal_mux_90 <= signal_select_235;
        26:
            signal_mux_90 <= signal_select_234;
        27:
            signal_mux_90 <= signal_select_233;
        28:
            signal_mux_90 <= signal_select_232;
        29:
            signal_mux_90 <= signal_select_231;
        30:
            signal_mux_90 <= signal_select_230;
        default:
            signal_mux_90 <= signal_select_229;
        endcase
    end
    assign signal_eq_33 = x_0 == y_0;
    assign signal_not_26 = ~ signal_eq_33;
    assign signal_eq_34 = y_0 == signal_const;
    assign signal_not_27 = ~ signal_eq_34;
    assign signal_eq_35 = x_0 == signal_const;
    assign signal_not_28 = ~ signal_eq_35;
    always @* begin
        case (d$jmp_cond$binary_variant)
        0:
            jmp_taken <= vdd;
        1:
            jmp_taken <= signal_not_28;
        2:
            jmp_taken <= signal_not_27;
        3:
            jmp_taken <= signal_not_26;
        4:
            jmp_taken <= signal_mux_90;
        5:
            jmp_taken <= signal_not_25;
        6:
            jmp_taken <= signal_lt_13;
        7:
            jmp_taken <= signal_mux_88;
        8:
            jmp_taken <= signal_not_22;
        9:
            jmp_taken <= signal_select_897;
        10:
            jmp_taken <= signal_not_21;
        default:
            jmp_taken <= rx_full;
        endcase
    end
    assign jmp_target_or_next = jmp_taken ? d$jmp_target : pc_next;
    assign signal_mux_91 = advance ? pc_next : pc_0;
    assign signal_mux_92 = jmp_go ? jmp_target_or_next : signal_mux_91;
    assign pc_value_next = start_0 ? signal_const_26 : signal_mux_92;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            pc_reg <= signal_const_26;
        else
            pc_reg <= pc_value_next;
    end
    assign pc_0 = pc_reg;
    assign signal_eq_36 = pc_0 == signal_wire_10;
    assign pc_next = signal_eq_36 ? signal_wire_9 : signal_add_2;
    assign signal_mux_93 = advance ? signal_mux_82 : pc_next;
    assign pc_after_next = start_0 ? signal_mux_81 : signal_mux_93;
    assign signal_or_20 = jmp_go | starting;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            refill <= signal_const_1;
        else
            refill <= signal_or_20;
    end
    assign signal_not_29 = ~ signal_select_897;
    assign signal_wire_14 = route_full;
    assign signal_wire_15 = rx_pop;
    assign push_value = is_opcode$2 ? isr_shifted : isr_0;
    assign signal_wire_16 = push_value;
    assign signal_not_30 = ~ signal_wire_18;
    assign signal_not_31 = ~ rx_full;
    assign signal_const_109 = 4'b0011;
    assign signal_eq_37 = d$sys_op$binary_variant == signal_const_109;
    assign signal_and_55 = is_opcode$7 & signal_eq_37;
    assign signal_and_56 = is_opcode$2 & autopush_now;
    assign pushes = signal_and_56 | signal_and_55;
    assign signal_and_57 = op_go & pushes;
    assign pushed = signal_and_57 & signal_not_31;
    assign signal_and_58 = pushed & signal_not_30;
    assign signal_wire_17 = signal_and_58;
    host_fifo
        rx
        ( .clock(signal_wire_60),
          .clear(signal_wire_59),
          .push$valid(signal_wire_17),
          .push$value(signal_wire_16),
          .pop(signal_wire_15),
          .flush(flush_0),
          .head(signal_inst[15:0]),
          .level(signal_inst[19:16]),
          .empty(signal_inst[20:20]),
          .full(signal_inst[21:21]) );
    assign signal_select_261 = signal_inst[21:21];
    assign signal_wire_18 = config$route;
    assign rx_full = signal_wire_18 ? signal_wire_14 : signal_select_261;
    assign signal_not_32 = ~ rx_full;
    assign signal_mux_94 = d$wait_polarity ? signal_not_29 : signal_not_32;
    assign signal_xor = t_0 ^ signal_cat_63;
    assign signal_sub_3 = t_0 - signal_cat_63;
    assign signal_cat_63 = { signal_const_34,
                             alu_operand };
    assign signal_add_4 = t_0 + signal_cat_63;
    always @* begin
        case (d$alu_op$binary_variant)
        0:
            signal_mux_95 <= signal_add_4;
        1:
            signal_mux_95 <= signal_sub_3;
        default:
            signal_mux_95 <= signal_xor;
        endcase
    end
    assign signal_eq_38 = d$alu_dest$binary_variant == signal_const_16;
    assign signal_mux_96 = signal_eq_38 ? signal_mux_95 : t_0;
    assign signal_select_262 = mov_value24[23:23];
    assign signal_select_263 = mov_value24[22:22];
    assign signal_select_264 = mov_value24[21:21];
    assign signal_select_265 = mov_value24[20:20];
    assign signal_select_266 = mov_value24[19:19];
    assign signal_select_267 = mov_value24[18:18];
    assign signal_select_268 = mov_value24[17:17];
    assign signal_select_269 = mov_value24[16:16];
    assign signal_select_270 = mov_value24[15:15];
    assign signal_select_271 = mov_value24[14:14];
    assign signal_select_272 = mov_value24[13:13];
    assign signal_select_273 = mov_value24[12:12];
    assign signal_select_274 = mov_value24[11:11];
    assign signal_select_275 = mov_value24[10:10];
    assign signal_select_276 = mov_value24[9:9];
    assign signal_select_277 = mov_value24[8:8];
    assign signal_select_278 = mov_value24[7:7];
    assign signal_select_279 = mov_value24[6:6];
    assign signal_select_280 = mov_value24[5:5];
    assign signal_select_281 = mov_value24[4:4];
    assign signal_select_282 = mov_value24[3:3];
    assign signal_select_283 = mov_value24[2:2];
    assign signal_select_284 = mov_value24[1:1];
    assign signal_select_285 = mov_value24[0:0];
    assign signal_cat_64 = { signal_select_285,
                             signal_select_284,
                             signal_select_283,
                             signal_select_282,
                             signal_select_281,
                             signal_select_280,
                             signal_select_279,
                             signal_select_278,
                             signal_select_277,
                             signal_select_276,
                             signal_select_275,
                             signal_select_274,
                             signal_select_273,
                             signal_select_272,
                             signal_select_271,
                             signal_select_270,
                             signal_select_269,
                             signal_select_268,
                             signal_select_267,
                             signal_select_266,
                             signal_select_265,
                             signal_select_264,
                             signal_select_263,
                             signal_select_262 };
    assign signal_not_33 = ~ mov_value24;
    always @* begin
        case (d$mov_op$binary_variant)
        0:
            mov_value_t <= mov_value24;
        1:
            mov_value_t <= signal_not_33;
        default:
            mov_value_t <= signal_cat_64;
        endcase
    end
    assign signal_const_113 = 3'b111;
    assign signal_eq_39 = d$mov_dest$binary_variant == signal_const_113;
    assign signal_mux_97 = signal_eq_39 ? mov_value_t : t_0;
    assign signal_cat_65 = { signal_const_34,
                             out_value };
    assign signal_eq_40 = d$out_dest$binary_variant == signal_const_113;
    assign signal_mux_98 = signal_eq_40 ? signal_cat_65 : t_0;
    assign signal_wire_19 = config$period_fraction;
    assign signal_cat_66 = { gnd,
                             signal_wire_19 };
    assign signal_eq_41 = d$alu_dest$binary_variant == signal_const_16;
    assign signal_mux_99 = signal_eq_41 ? signal_const : t_fraction_0;
    assign signal_eq_42 = d$mov_dest$binary_variant == signal_const_113;
    assign signal_mux_100 = signal_eq_42 ? signal_const : t_fraction_0;
    assign signal_eq_43 = d$out_dest$binary_variant == signal_const_113;
    assign signal_mux_101 = signal_eq_43 ? signal_const : t_fraction_0;
    assign signal_select_286 = fraction_sum[15:0];
    assign signal_mux_102 = advances_deadline ? signal_select_286 : t_fraction_0;
    always @* begin
        case (d$opcode$binary_variant)
        0:
            t_fraction_next <= t_fraction_0;
        1:
            t_fraction_next <= signal_mux_102;
        2:
            t_fraction_next <= t_fraction_0;
        3:
            t_fraction_next <= signal_mux_101;
        4:
            t_fraction_next <= signal_mux_100;
        5:
            t_fraction_next <= t_fraction_0;
        6:
            t_fraction_next <= signal_mux_99;
        default:
            t_fraction_next <= t_fraction_0;
        endcase
    end
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            t_fraction_reg <= signal_const;
        else
            if (go)
                t_fraction_reg <= t_fraction_next;
    end
    assign t_fraction_0 = t_fraction_reg;
    assign signal_cat_67 = { gnd,
                             t_fraction_0 };
    assign fraction_sum = signal_cat_67 + signal_cat_66;
    assign signal_select_287 = fraction_sum[16:16];
    assign signal_const_123 = 23'b00000000000000000000000;
    assign signal_cat_68 = { signal_const_123,
                             signal_select_287 };
    assign signal_cat_69 = { signal_const_34,
                             p_0 };
    assign signal_add_5 = t_0 + signal_cat_69;
    assign t_advanced = signal_add_5 + signal_cat_68;
    assign signal_eq_44 = d$wait_source$binary_variant == signal_const_8;
    assign signal_and_59 = is_opcode$1 & signal_eq_44;
    assign releases_deadline = signal_and_59 & wait_ready;
    assign advances_deadline = releases_deadline & d$wait_polarity;
    assign signal_mux_103 = advances_deadline ? t_advanced : t_0;
    always @* begin
        case (d$opcode$binary_variant)
        0:
            t_next <= t_0;
        1:
            t_next <= signal_mux_103;
        2:
            t_next <= t_0;
        3:
            t_next <= signal_mux_98;
        4:
            t_next <= signal_mux_97;
        5:
            t_next <= t_0;
        6:
            t_next <= signal_mux_96;
        default:
            t_next <= t_0;
        endcase
    end
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            t_reg <= signal_const_20;
        else
            if (go)
                t_reg <= t_next;
    end
    assign t_0 = t_reg;
    assign signal_sub_4 = now_0 - t_0;
    assign signal_select_288 = signal_sub_4[23:23];
    assign deadline_ready = ~ signal_select_288;
    assign signal_eq_45 = wait_pin_cur == d$wait_polarity;
    assign signal_and_60 = pins_sampled & wait_select_0;
    assign signal_eq_46 = signal_and_60 == signal_const_29;
    assign wait_pin_prev = ~ signal_eq_46;
    assign signal_eq_47 = wait_pin_cur == wait_pin_prev;
    assign signal_not_34 = ~ signal_eq_47;
    assign signal_and_61 = signal_not_34 & signal_eq_45;
    assign d$wait_polarity = word[7:7];
    assign signal_const_128 = 32'b00000000000000000000000000000001;
    assign signal_and_62 = signal_not_35 & signal_and_78;
    assign signal_and_63 = signal_not_35 & signal_and_80;
    assign signal_and_64 = signal_not_35 & signal_and_82;
    assign signal_and_65 = signal_not_35 & signal_and_84;
    assign signal_and_66 = signal_not_35 & signal_and_86;
    assign signal_and_67 = signal_not_35 & signal_and_88;
    assign signal_and_68 = signal_not_35 & signal_and_90;
    assign signal_and_69 = signal_not_35 & signal_and_92;
    assign signal_and_70 = signal_not_35 & signal_and_95;
    assign signal_and_71 = signal_not_35 & signal_and_98;
    assign signal_and_72 = signal_not_35 & signal_and_101;
    assign signal_and_73 = signal_not_35 & signal_and_104;
    assign signal_and_74 = signal_not_35 & signal_and_108;
    assign signal_and_75 = signal_not_35 & signal_and_112;
    assign signal_and_76 = signal_not_35 & signal_and_116;
    assign signal_not_35 = ~ signal_select_294;
    assign signal_and_77 = signal_not_35 & signal_and_120;
    assign signal_and_78 = signal_not_36 & signal_and_94;
    assign signal_and_79 = signal_select_294 & signal_and_78;
    assign signal_and_80 = signal_not_36 & signal_and_97;
    assign signal_and_81 = signal_select_294 & signal_and_80;
    assign signal_and_82 = signal_not_36 & signal_and_100;
    assign signal_and_83 = signal_select_294 & signal_and_82;
    assign signal_and_84 = signal_not_36 & signal_and_103;
    assign signal_and_85 = signal_select_294 & signal_and_84;
    assign signal_and_86 = signal_not_36 & signal_and_107;
    assign signal_and_87 = signal_select_294 & signal_and_86;
    assign signal_and_88 = signal_not_36 & signal_and_111;
    assign signal_and_89 = signal_select_294 & signal_and_88;
    assign signal_and_90 = signal_not_36 & signal_and_115;
    assign signal_and_91 = signal_select_294 & signal_and_90;
    assign signal_not_36 = ~ signal_select_292;
    assign signal_and_92 = signal_not_36 & signal_and_119;
    assign signal_and_93 = signal_select_294 & signal_and_92;
    assign signal_and_94 = signal_not_37 & signal_and_106;
    assign signal_and_95 = signal_select_292 & signal_and_94;
    assign signal_and_96 = signal_select_294 & signal_and_95;
    assign signal_and_97 = signal_not_37 & signal_and_110;
    assign signal_and_98 = signal_select_292 & signal_and_97;
    assign signal_and_99 = signal_select_294 & signal_and_98;
    assign signal_and_100 = signal_not_37 & signal_and_114;
    assign signal_and_101 = signal_select_292 & signal_and_100;
    assign signal_and_102 = signal_select_294 & signal_and_101;
    assign signal_not_37 = ~ signal_select_291;
    assign signal_and_103 = signal_not_37 & signal_and_118;
    assign signal_and_104 = signal_select_292 & signal_and_103;
    assign signal_and_105 = signal_select_294 & signal_and_104;
    assign signal_and_106 = signal_not_38 & signal_not_39;
    assign signal_and_107 = signal_select_291 & signal_and_106;
    assign signal_and_108 = signal_select_292 & signal_and_107;
    assign signal_and_109 = signal_select_294 & signal_and_108;
    assign signal_not_38 = ~ signal_select_290;
    assign signal_and_110 = signal_not_38 & signal_select_289;
    assign signal_and_111 = signal_select_291 & signal_and_110;
    assign signal_and_112 = signal_select_292 & signal_and_111;
    assign signal_and_113 = signal_select_294 & signal_and_112;
    assign signal_not_39 = ~ signal_select_289;
    assign signal_and_114 = signal_select_290 & signal_not_39;
    assign signal_and_115 = signal_select_291 & signal_and_114;
    assign signal_and_116 = signal_select_292 & signal_and_115;
    assign signal_and_117 = signal_select_294 & signal_and_116;
    assign signal_select_289 = signal_select_293[0:0];
    assign signal_select_290 = signal_select_293[1:1];
    assign signal_and_118 = signal_select_290 & signal_select_289;
    assign signal_select_291 = signal_select_293[2:2];
    assign signal_and_119 = signal_select_291 & signal_and_118;
    assign signal_select_292 = signal_select_293[3:3];
    assign signal_and_120 = signal_select_292 & signal_and_119;
    assign signal_select_293 = signal_wire_57[4:0];
    assign signal_select_294 = signal_select_293[4:4];
    assign signal_and_121 = signal_select_294 & signal_and_120;
    assign signal_cat_70 = { signal_and_121,
                             signal_and_117,
                             signal_and_113,
                             signal_and_109,
                             signal_and_105,
                             signal_and_102,
                             signal_and_99,
                             signal_and_96,
                             signal_and_93,
                             signal_and_91,
                             signal_and_89,
                             signal_and_87,
                             signal_and_85,
                             signal_and_83,
                             signal_and_81,
                             signal_and_79,
                             signal_and_77,
                             signal_and_76,
                             signal_and_75,
                             signal_and_74,
                             signal_and_73,
                             signal_and_72,
                             signal_and_71,
                             signal_and_70,
                             signal_and_69,
                             signal_and_68,
                             signal_and_67,
                             signal_and_66,
                             signal_and_65,
                             signal_and_64,
                             signal_and_63,
                             signal_and_62 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            wait_select_0 <= signal_const_128;
        else
            if (ir_load)
                wait_select_0 <= signal_cat_70;
    end
    assign signal_select_295 = signal_wire_54[0:0];
    assign signal_select_296 = signal_wire_54[1:1];
    assign signal_select_297 = signal_wire_54[2:2];
    assign signal_select_298 = signal_wire_54[3:3];
    assign signal_select_299 = signal_wire_54[4:4];
    assign signal_select_300 = pin_out_0[5:5];
    assign signal_select_301 = pin_out_0[6:6];
    assign signal_select_302 = pin_out_0[7:7];
    assign signal_select_303 = pin_out_0[8:8];
    assign signal_select_304 = pin_out_0[9:9];
    assign signal_select_305 = pin_out_0[10:10];
    assign signal_select_306 = pin_out_0[11:11];
    assign signal_select_307 = pin_out_0[12:12];
    assign signal_select_308 = signal_wire_54[12:12];
    assign signal_select_309 = pin_dir_0[12:12];
    assign signal_mux_104 = signal_select_309 ? signal_select_307 : signal_select_308;
    assign signal_select_310 = pin_out_0[13:13];
    assign signal_select_311 = signal_wire_54[13:13];
    assign signal_select_312 = pin_dir_0[13:13];
    assign signal_mux_105 = signal_select_312 ? signal_select_310 : signal_select_311;
    assign signal_select_313 = pin_out_0[14:14];
    assign signal_select_314 = signal_wire_54[14:14];
    assign signal_select_315 = pin_dir_0[14:14];
    assign signal_mux_106 = signal_select_315 ? signal_select_313 : signal_select_314;
    assign signal_select_316 = pin_out_0[15:15];
    assign signal_select_317 = signal_wire_54[15:15];
    assign signal_select_318 = pin_dir_0[15:15];
    assign signal_mux_107 = signal_select_318 ? signal_select_316 : signal_select_317;
    assign signal_select_319 = pin_out_0[16:16];
    assign signal_select_320 = signal_wire_54[16:16];
    assign signal_select_321 = pin_dir_0[16:16];
    assign signal_mux_108 = signal_select_321 ? signal_select_319 : signal_select_320;
    assign signal_select_322 = pin_out_0[17:17];
    assign signal_select_323 = signal_wire_54[17:17];
    assign signal_select_324 = pin_dir_0[17:17];
    assign signal_mux_109 = signal_select_324 ? signal_select_322 : signal_select_323;
    assign signal_select_325 = pin_out_0[18:18];
    assign signal_select_326 = signal_wire_54[18:18];
    assign signal_select_327 = pin_dir_0[18:18];
    assign signal_mux_110 = signal_select_327 ? signal_select_325 : signal_select_326;
    assign signal_select_328 = pin_out_0[19:19];
    assign signal_select_329 = signal_wire_54[19:19];
    assign signal_select_330 = signal_mux_114[31:16];
    assign signal_select_331 = signal_mux_114[15:0];
    assign signal_cat_71 = { signal_select_331,
                             signal_select_330 };
    assign signal_select_332 = signal_mux_113[31:24];
    assign signal_select_333 = signal_mux_113[23:0];
    assign signal_cat_72 = { signal_select_333,
                             signal_select_332 };
    assign signal_select_334 = signal_mux_112[31:28];
    assign signal_select_335 = signal_mux_112[27:0];
    assign signal_cat_73 = { signal_select_335,
                             signal_select_334 };
    assign signal_select_336 = signal_mux_111[31:30];
    assign signal_select_337 = signal_mux_111[29:0];
    assign signal_cat_74 = { signal_select_337,
                             signal_select_336 };
    assign signal_select_338 = signal_cat_77[31:31];
    assign signal_select_339 = signal_cat_77[30:0];
    assign signal_cat_75 = { signal_select_339,
                             signal_select_338 };
    assign signal_cat_76 = { signal_const_30,
                             d$set_value };
    assign signal_cat_77 = { signal_const,
                             signal_cat_76 };
    assign signal_select_340 = signal_wire_21[0:0];
    assign signal_mux_111 = signal_select_340 ? signal_cat_75 : signal_cat_77;
    assign signal_select_341 = signal_wire_21[1:1];
    assign signal_mux_112 = signal_select_341 ? signal_cat_74 : signal_mux_111;
    assign signal_select_342 = signal_wire_21[2:2];
    assign signal_mux_113 = signal_select_342 ? signal_cat_73 : signal_mux_112;
    assign signal_select_343 = signal_wire_21[3:3];
    assign signal_mux_114 = signal_select_343 ? signal_cat_72 : signal_mux_113;
    assign signal_select_344 = signal_wire_21[4:4];
    assign signal_mux_115 = signal_select_344 ? signal_cat_71 : signal_mux_114;
    assign signal_and_122 = signal_mux_115 & signal_and_123;
    assign signal_const_132 = 32'b00000000000011111111000000000000;
    assign signal_select_345 = signal_mux_124[31:16];
    assign signal_select_346 = signal_mux_124[15:0];
    assign signal_cat_78 = { signal_select_346,
                             signal_select_345 };
    assign signal_select_347 = signal_mux_123[31:24];
    assign signal_select_348 = signal_mux_123[23:0];
    assign signal_cat_79 = { signal_select_348,
                             signal_select_347 };
    assign signal_select_349 = signal_mux_122[31:28];
    assign signal_select_350 = signal_mux_122[27:0];
    assign signal_cat_80 = { signal_select_350,
                             signal_select_349 };
    assign signal_select_351 = signal_mux_121[31:30];
    assign signal_select_352 = signal_mux_121[29:0];
    assign signal_cat_81 = { signal_select_352,
                             signal_select_351 };
    assign signal_select_353 = signal_cat_87[31:31];
    assign signal_select_354 = signal_cat_87[30:0];
    assign signal_cat_82 = { signal_select_354,
                             signal_select_353 };
    assign signal_select_355 = signal_mux_118[7:0];
    assign signal_cat_83 = { signal_select_355,
                             signal_const_34 };
    assign signal_select_356 = signal_mux_117[11:0];
    assign signal_cat_84 = { signal_select_356,
                             signal_const_35 };
    assign signal_select_357 = signal_mux_116[13:0];
    assign signal_cat_85 = { signal_select_357,
                             signal_const_5 };
    assign signal_select_358 = signal_cat_86[0:0];
    assign signal_mux_116 = signal_select_358 ? signal_const_37 : signal_const_38;
    assign signal_select_359 = signal_cat_86[1:1];
    assign signal_mux_117 = signal_select_359 ? signal_cat_85 : signal_mux_116;
    assign signal_select_360 = signal_cat_86[2:2];
    assign signal_mux_118 = signal_select_360 ? signal_cat_84 : signal_mux_117;
    assign signal_select_361 = signal_cat_86[3:3];
    assign signal_mux_119 = signal_select_361 ? signal_cat_83 : signal_mux_118;
    assign signal_wire_20 = config$set_count;
    assign signal_cat_86 = { signal_const_5,
                             signal_wire_20 };
    assign signal_select_362 = signal_cat_86[4:4];
    assign signal_mux_120 = signal_select_362 ? signal_const : signal_mux_119;
    assign signal_not_40 = ~ signal_mux_120;
    assign signal_cat_87 = { signal_const,
                             signal_not_40 };
    assign signal_select_363 = signal_wire_21[0:0];
    assign signal_mux_121 = signal_select_363 ? signal_cat_82 : signal_cat_87;
    assign signal_select_364 = signal_wire_21[1:1];
    assign signal_mux_122 = signal_select_364 ? signal_cat_81 : signal_mux_121;
    assign signal_select_365 = signal_wire_21[2:2];
    assign signal_mux_123 = signal_select_365 ? signal_cat_80 : signal_mux_122;
    assign signal_select_366 = signal_wire_21[3:3];
    assign signal_mux_124 = signal_select_366 ? signal_cat_79 : signal_mux_123;
    assign signal_wire_21 = config$set_base;
    assign signal_select_367 = signal_wire_21[4:4];
    assign signal_mux_125 = signal_select_367 ? signal_cat_78 : signal_mux_124;
    assign signal_and_123 = signal_mux_125 & signal_const_132;
    assign signal_not_41 = ~ signal_and_123;
    assign signal_and_124 = pin_dir_base & signal_not_41;
    assign signal_or_21 = signal_and_124 | signal_and_122;
    assign signal_const_141 = 3'b011;
    assign signal_eq_48 = d$set_dest$binary_variant == signal_const_141;
    assign signal_mux_126 = signal_eq_48 ? signal_or_21 : pin_dir_base;
    assign signal_select_368 = signal_mux_130[31:16];
    assign signal_select_369 = signal_mux_130[15:0];
    assign signal_cat_88 = { signal_select_369,
                             signal_select_368 };
    assign signal_select_370 = signal_mux_129[31:24];
    assign signal_select_371 = signal_mux_129[23:0];
    assign signal_cat_89 = { signal_select_371,
                             signal_select_370 };
    assign signal_select_372 = signal_mux_128[31:28];
    assign signal_select_373 = signal_mux_128[27:0];
    assign signal_cat_90 = { signal_select_373,
                             signal_select_372 };
    assign signal_select_374 = signal_mux_127[31:30];
    assign signal_select_375 = signal_mux_127[29:0];
    assign signal_cat_91 = { signal_select_375,
                             signal_select_374 };
    assign signal_select_376 = signal_cat_93[31:31];
    assign signal_select_377 = signal_cat_93[30:0];
    assign signal_cat_92 = { signal_select_377,
                             signal_select_376 };
    assign signal_cat_93 = { signal_const,
                             mov_value };
    assign signal_select_378 = signal_wire_50[0:0];
    assign signal_mux_127 = signal_select_378 ? signal_cat_92 : signal_cat_93;
    assign signal_select_379 = signal_wire_50[1:1];
    assign signal_mux_128 = signal_select_379 ? signal_cat_91 : signal_mux_127;
    assign signal_select_380 = signal_wire_50[2:2];
    assign signal_mux_129 = signal_select_380 ? signal_cat_90 : signal_mux_128;
    assign signal_select_381 = signal_wire_50[3:3];
    assign signal_mux_130 = signal_select_381 ? signal_cat_89 : signal_mux_129;
    assign signal_select_382 = signal_wire_50[4:4];
    assign signal_mux_131 = signal_select_382 ? signal_cat_88 : signal_mux_130;
    assign signal_and_125 = signal_mux_131 & signal_and_126;
    assign signal_select_383 = signal_mux_140[31:16];
    assign signal_select_384 = signal_mux_140[15:0];
    assign signal_cat_94 = { signal_select_384,
                             signal_select_383 };
    assign signal_select_385 = signal_mux_139[31:24];
    assign signal_select_386 = signal_mux_139[23:0];
    assign signal_cat_95 = { signal_select_386,
                             signal_select_385 };
    assign signal_select_387 = signal_mux_138[31:28];
    assign signal_select_388 = signal_mux_138[27:0];
    assign signal_cat_96 = { signal_select_388,
                             signal_select_387 };
    assign signal_select_389 = signal_mux_137[31:30];
    assign signal_select_390 = signal_mux_137[29:0];
    assign signal_cat_97 = { signal_select_390,
                             signal_select_389 };
    assign signal_select_391 = signal_cat_102[31:31];
    assign signal_select_392 = signal_cat_102[30:0];
    assign signal_cat_98 = { signal_select_392,
                             signal_select_391 };
    assign signal_select_393 = signal_mux_134[7:0];
    assign signal_cat_99 = { signal_select_393,
                             signal_const_34 };
    assign signal_select_394 = signal_mux_133[11:0];
    assign signal_cat_100 = { signal_select_394,
                              signal_const_35 };
    assign signal_select_395 = signal_mux_132[13:0];
    assign signal_cat_101 = { signal_select_395,
                              signal_const_5 };
    assign signal_select_396 = signal_wire_22[0:0];
    assign signal_mux_132 = signal_select_396 ? signal_const_37 : signal_const_38;
    assign signal_select_397 = signal_wire_22[1:1];
    assign signal_mux_133 = signal_select_397 ? signal_cat_101 : signal_mux_132;
    assign signal_select_398 = signal_wire_22[2:2];
    assign signal_mux_134 = signal_select_398 ? signal_cat_100 : signal_mux_133;
    assign signal_select_399 = signal_wire_22[3:3];
    assign signal_mux_135 = signal_select_399 ? signal_cat_99 : signal_mux_134;
    assign signal_wire_22 = config$out_count;
    assign signal_select_400 = signal_wire_22[4:4];
    assign signal_mux_136 = signal_select_400 ? signal_const : signal_mux_135;
    assign signal_not_42 = ~ signal_mux_136;
    assign signal_cat_102 = { signal_const,
                              signal_not_42 };
    assign signal_select_401 = signal_wire_50[0:0];
    assign signal_mux_137 = signal_select_401 ? signal_cat_98 : signal_cat_102;
    assign signal_select_402 = signal_wire_50[1:1];
    assign signal_mux_138 = signal_select_402 ? signal_cat_97 : signal_mux_137;
    assign signal_select_403 = signal_wire_50[2:2];
    assign signal_mux_139 = signal_select_403 ? signal_cat_96 : signal_mux_138;
    assign signal_select_404 = signal_wire_50[3:3];
    assign signal_mux_140 = signal_select_404 ? signal_cat_95 : signal_mux_139;
    assign signal_select_405 = signal_wire_50[4:4];
    assign signal_mux_141 = signal_select_405 ? signal_cat_94 : signal_mux_140;
    assign signal_and_126 = signal_mux_141 & signal_const_132;
    assign signal_not_43 = ~ signal_and_126;
    assign signal_and_127 = pin_dir_base & signal_not_43;
    assign signal_or_22 = signal_and_127 | signal_and_125;
    assign signal_eq_49 = d$mov_dest$binary_variant == signal_const_141;
    assign signal_mux_142 = signal_eq_49 ? signal_or_22 : pin_dir_base;
    assign signal_select_406 = signal_mux_299[31:16];
    assign signal_select_407 = signal_mux_299[15:0];
    assign signal_cat_103 = { signal_select_407,
                              signal_select_406 };
    assign signal_select_408 = signal_mux_298[31:24];
    assign signal_select_409 = signal_mux_298[23:0];
    assign signal_cat_104 = { signal_select_409,
                              signal_select_408 };
    assign signal_select_410 = signal_mux_297[31:28];
    assign signal_select_411 = signal_mux_297[27:0];
    assign signal_cat_105 = { signal_select_411,
                              signal_select_410 };
    assign signal_select_412 = signal_mux_296[31:30];
    assign signal_select_413 = signal_mux_296[29:0];
    assign signal_cat_106 = { signal_select_413,
                              signal_select_412 };
    assign signal_select_414 = signal_cat_217[31:31];
    assign signal_select_415 = signal_cat_217[30:0];
    assign signal_cat_107 = { signal_select_415,
                              signal_select_414 };
    assign signal_wire_23 = config$crc_complement;
    assign signal_xor_1 = crc_out_bit ^ signal_wire_23;
    assign signal_const_152 = 15'b000000000000000;
    assign signal_cat_108 = { signal_const_152,
                              signal_xor_1 };
    assign signal_and_128 = osr_before & mask;
    assign signal_select_416 = signal_mux_290[15:8];
    assign signal_cat_109 = { signal_const_34,
                              signal_select_416 };
    assign signal_select_417 = signal_mux_289[15:4];
    assign signal_cat_110 = { signal_const_35,
                              signal_select_417 };
    assign signal_select_418 = signal_mux_288[15:2];
    assign signal_cat_111 = { signal_const_5,
                              signal_select_418 };
    assign signal_select_419 = osr_before[15:1];
    assign signal_cat_112 = { signal_const_1,
                              signal_select_419 };
    assign signal_wire_24 = data_word;
    assign signal_select_420 = signal_inst_2[15:0];
    assign signal_not_44 = ~ signal_select_897;
    assign signal_and_129 = pulls & signal_not_44;
    assign signal_mux_143 = signal_and_129 ? signal_select_420 : osr_0;
    assign signal_select_421 = signal_select_878[15:15];
    assign signal_select_422 = signal_select_878[14:14];
    assign signal_select_423 = signal_select_878[13:13];
    assign signal_select_424 = signal_select_878[12:12];
    assign signal_select_425 = signal_select_878[11:11];
    assign signal_select_426 = signal_select_878[10:10];
    assign signal_select_427 = signal_select_878[9:9];
    assign signal_select_428 = signal_select_878[8:8];
    assign signal_select_429 = signal_select_878[7:7];
    assign signal_select_430 = signal_select_878[6:6];
    assign signal_select_431 = signal_select_878[5:5];
    assign signal_select_432 = signal_select_878[4:4];
    assign signal_select_433 = signal_select_878[3:3];
    assign signal_select_434 = signal_select_878[2:2];
    assign signal_select_435 = signal_select_878[1:1];
    assign signal_select_436 = signal_select_878[0:0];
    assign signal_cat_113 = { signal_select_436,
                              signal_select_435,
                              signal_select_434,
                              signal_select_433,
                              signal_select_432,
                              signal_select_431,
                              signal_select_430,
                              signal_select_429,
                              signal_select_428,
                              signal_select_427,
                              signal_select_426,
                              signal_select_425,
                              signal_select_424,
                              signal_select_423,
                              signal_select_422,
                              signal_select_421 };
    assign signal_not_45 = ~ signal_select_878;
    assign signal_cat_114 = { signal_const_34,
                              osr_0 };
    assign signal_cat_115 = { signal_const_34,
                              isr_0 };
    assign signal_cat_116 = { signal_const_34,
                              y_0 };
    assign signal_xor_2 = x_0 ^ alu_operand;
    assign signal_sub_5 = x_0 - alu_operand;
    assign signal_eq_50 = d$sys_op$binary_variant == signal_const_109;
    assign signal_and_130 = is_opcode$7 & signal_eq_50;
    assign signal_mux_144 = signal_and_130 ? signal_const : isr_0;
    assign signal_eq_51 = d$mov_dest$binary_variant == signal_const_11;
    assign signal_mux_145 = signal_eq_51 ? mov_value : isr_0;
    assign signal_eq_52 = d$out_dest$binary_variant == signal_const_13;
    assign signal_mux_146 = signal_eq_52 ? out_value : isr_0;
    assign signal_select_437 = signal_mux_149[7:0];
    assign signal_cat_117 = { signal_select_437,
                              signal_const_34 };
    assign signal_select_438 = signal_mux_148[11:0];
    assign signal_cat_118 = { signal_select_438,
                              signal_const_35 };
    assign signal_select_439 = signal_mux_147[13:0];
    assign signal_cat_119 = { signal_select_439,
                              signal_const_5 };
    assign signal_select_440 = in_value[14:0];
    assign signal_cat_120 = { signal_select_440,
                              signal_const_1 };
    assign signal_select_441 = shift_back[0:0];
    assign signal_mux_147 = signal_select_441 ? signal_cat_120 : in_value;
    assign signal_select_442 = shift_back[1:1];
    assign signal_mux_148 = signal_select_442 ? signal_cat_119 : signal_mux_147;
    assign signal_select_443 = shift_back[2:2];
    assign signal_mux_149 = signal_select_443 ? signal_cat_118 : signal_mux_148;
    assign signal_select_444 = shift_back[3:3];
    assign signal_mux_150 = signal_select_444 ? signal_cat_117 : signal_mux_149;
    assign signal_select_445 = shift_back[4:4];
    assign signal_mux_151 = signal_select_445 ? signal_const : signal_mux_150;
    assign signal_select_446 = signal_mux_154[15:8];
    assign signal_cat_121 = { signal_const_34,
                              signal_select_446 };
    assign signal_select_447 = signal_mux_153[15:4];
    assign signal_cat_122 = { signal_const_35,
                              signal_select_447 };
    assign signal_select_448 = signal_mux_152[15:2];
    assign signal_cat_123 = { signal_const_5,
                              signal_select_448 };
    assign signal_select_449 = isr_0[15:1];
    assign signal_cat_124 = { signal_const_1,
                              signal_select_449 };
    assign signal_select_450 = d$shift_count[0:0];
    assign signal_mux_152 = signal_select_450 ? signal_cat_124 : isr_0;
    assign signal_select_451 = d$shift_count[1:1];
    assign signal_mux_153 = signal_select_451 ? signal_cat_123 : signal_mux_152;
    assign signal_select_452 = d$shift_count[2:2];
    assign signal_mux_154 = signal_select_452 ? signal_cat_122 : signal_mux_153;
    assign signal_select_453 = d$shift_count[3:3];
    assign signal_mux_155 = signal_select_453 ? signal_cat_121 : signal_mux_154;
    assign signal_select_454 = d$shift_count[4:4];
    assign signal_mux_156 = signal_select_454 ? signal_const : signal_mux_155;
    assign signal_or_23 = signal_mux_156 | signal_mux_151;
    assign signal_select_455 = signal_mux_159[7:0];
    assign signal_cat_125 = { signal_select_455,
                              signal_const_34 };
    assign signal_select_456 = signal_mux_158[11:0];
    assign signal_cat_126 = { signal_select_456,
                              signal_const_35 };
    assign signal_select_457 = signal_mux_157[13:0];
    assign signal_cat_127 = { signal_select_457,
                              signal_const_5 };
    assign signal_select_458 = d$shift_count[0:0];
    assign signal_mux_157 = signal_select_458 ? signal_const_37 : signal_const_38;
    assign signal_select_459 = d$shift_count[1:1];
    assign signal_mux_158 = signal_select_459 ? signal_cat_127 : signal_mux_157;
    assign signal_select_460 = d$shift_count[2:2];
    assign signal_mux_159 = signal_select_460 ? signal_cat_126 : signal_mux_158;
    assign signal_select_461 = d$shift_count[3:3];
    assign signal_mux_160 = signal_select_461 ? signal_cat_125 : signal_mux_159;
    assign signal_select_462 = d$shift_count[4:4];
    assign signal_mux_161 = signal_select_462 ? signal_const : signal_mux_160;
    assign mask = ~ signal_mux_161;
    assign signal_select_463 = line_modes[3:3];
    assign signal_and_131 = signal_select_463 & line_last_0;
    assign signal_select_464 = line_rx_entry[4:4];
    assign line_bit = signal_select_464 ^ signal_and_131;
    assign signal_cat_128 = { signal_const_152,
                              line_bit };
    assign signal_wire_25 = config$capture_rising;
    assign signal_select_465 = sample[31:31];
    assign signal_select_466 = sample[30:30];
    assign signal_select_467 = sample[29:29];
    assign signal_select_468 = sample[28:28];
    assign signal_select_469 = sample[27:27];
    assign signal_select_470 = sample[26:26];
    assign signal_select_471 = sample[25:25];
    assign signal_select_472 = sample[24:24];
    assign signal_select_473 = sample[23:23];
    assign signal_select_474 = sample[22:22];
    assign signal_select_475 = sample[21:21];
    assign signal_select_476 = sample[20:20];
    assign signal_select_477 = sample[19:19];
    assign signal_select_478 = sample[18:18];
    assign signal_select_479 = sample[17:17];
    assign signal_select_480 = sample[16:16];
    assign signal_select_481 = sample[15:15];
    assign signal_select_482 = sample[14:14];
    assign signal_select_483 = sample[13:13];
    assign signal_select_484 = sample[12:12];
    assign signal_select_485 = sample[11:11];
    assign signal_select_486 = sample[10:10];
    assign signal_select_487 = sample[9:9];
    assign signal_select_488 = sample[8:8];
    assign signal_select_489 = sample[7:7];
    assign signal_select_490 = sample[6:6];
    assign signal_select_491 = sample[5:5];
    assign signal_select_492 = sample[4:4];
    assign signal_select_493 = sample[3:3];
    assign signal_select_494 = sample[2:2];
    assign signal_select_495 = sample[1:1];
    assign signal_select_496 = sample[0:0];
    always @* begin
        case (signal_wire_26)
        0:
            signal_mux_162 <= signal_select_496;
        1:
            signal_mux_162 <= signal_select_495;
        2:
            signal_mux_162 <= signal_select_494;
        3:
            signal_mux_162 <= signal_select_493;
        4:
            signal_mux_162 <= signal_select_492;
        5:
            signal_mux_162 <= signal_select_491;
        6:
            signal_mux_162 <= signal_select_490;
        7:
            signal_mux_162 <= signal_select_489;
        8:
            signal_mux_162 <= signal_select_488;
        9:
            signal_mux_162 <= signal_select_487;
        10:
            signal_mux_162 <= signal_select_486;
        11:
            signal_mux_162 <= signal_select_485;
        12:
            signal_mux_162 <= signal_select_484;
        13:
            signal_mux_162 <= signal_select_483;
        14:
            signal_mux_162 <= signal_select_482;
        15:
            signal_mux_162 <= signal_select_481;
        16:
            signal_mux_162 <= signal_select_480;
        17:
            signal_mux_162 <= signal_select_479;
        18:
            signal_mux_162 <= signal_select_478;
        19:
            signal_mux_162 <= signal_select_477;
        20:
            signal_mux_162 <= signal_select_476;
        21:
            signal_mux_162 <= signal_select_475;
        22:
            signal_mux_162 <= signal_select_474;
        23:
            signal_mux_162 <= signal_select_473;
        24:
            signal_mux_162 <= signal_select_472;
        25:
            signal_mux_162 <= signal_select_471;
        26:
            signal_mux_162 <= signal_select_470;
        27:
            signal_mux_162 <= signal_select_469;
        28:
            signal_mux_162 <= signal_select_468;
        29:
            signal_mux_162 <= signal_select_467;
        30:
            signal_mux_162 <= signal_select_466;
        default:
            signal_mux_162 <= signal_select_465;
        endcase
    end
    assign signal_eq_53 = signal_mux_162 == signal_wire_25;
    assign signal_select_497 = pins_sampled[31:31];
    assign signal_select_498 = pins_sampled[30:30];
    assign signal_select_499 = pins_sampled[29:29];
    assign signal_select_500 = pins_sampled[28:28];
    assign signal_select_501 = pins_sampled[27:27];
    assign signal_select_502 = pins_sampled[26:26];
    assign signal_select_503 = pins_sampled[25:25];
    assign signal_select_504 = pins_sampled[24:24];
    assign signal_select_505 = pins_sampled[23:23];
    assign signal_select_506 = pins_sampled[22:22];
    assign signal_select_507 = pins_sampled[21:21];
    assign signal_select_508 = pins_sampled[20:20];
    assign signal_select_509 = pins_sampled[19:19];
    assign signal_select_510 = pins_sampled[18:18];
    assign signal_select_511 = pins_sampled[17:17];
    assign signal_select_512 = pins_sampled[16:16];
    assign signal_select_513 = pins_sampled[15:15];
    assign signal_select_514 = pins_sampled[14:14];
    assign signal_select_515 = pins_sampled[13:13];
    assign signal_select_516 = pins_sampled[12:12];
    assign signal_select_517 = pins_sampled[11:11];
    assign signal_select_518 = pins_sampled[10:10];
    assign signal_select_519 = pins_sampled[9:9];
    assign signal_select_520 = pins_sampled[8:8];
    assign signal_select_521 = pins_sampled[7:7];
    assign signal_select_522 = pins_sampled[6:6];
    assign signal_select_523 = pins_sampled[5:5];
    assign signal_select_524 = pins_sampled[4:4];
    assign signal_select_525 = pins_sampled[3:3];
    assign signal_select_526 = pins_sampled[2:2];
    assign signal_select_527 = pins_sampled[1:1];
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            pins_sampled_reg <= signal_const_29;
        else
            pins_sampled_reg <= sample;
    end
    assign pins_sampled = pins_sampled_reg;
    assign signal_select_528 = pins_sampled[0:0];
    always @* begin
        case (signal_wire_26)
        0:
            signal_mux_163 <= signal_select_528;
        1:
            signal_mux_163 <= signal_select_527;
        2:
            signal_mux_163 <= signal_select_526;
        3:
            signal_mux_163 <= signal_select_525;
        4:
            signal_mux_163 <= signal_select_524;
        5:
            signal_mux_163 <= signal_select_523;
        6:
            signal_mux_163 <= signal_select_522;
        7:
            signal_mux_163 <= signal_select_521;
        8:
            signal_mux_163 <= signal_select_520;
        9:
            signal_mux_163 <= signal_select_519;
        10:
            signal_mux_163 <= signal_select_518;
        11:
            signal_mux_163 <= signal_select_517;
        12:
            signal_mux_163 <= signal_select_516;
        13:
            signal_mux_163 <= signal_select_515;
        14:
            signal_mux_163 <= signal_select_514;
        15:
            signal_mux_163 <= signal_select_513;
        16:
            signal_mux_163 <= signal_select_512;
        17:
            signal_mux_163 <= signal_select_511;
        18:
            signal_mux_163 <= signal_select_510;
        19:
            signal_mux_163 <= signal_select_509;
        20:
            signal_mux_163 <= signal_select_508;
        21:
            signal_mux_163 <= signal_select_507;
        22:
            signal_mux_163 <= signal_select_506;
        23:
            signal_mux_163 <= signal_select_505;
        24:
            signal_mux_163 <= signal_select_504;
        25:
            signal_mux_163 <= signal_select_503;
        26:
            signal_mux_163 <= signal_select_502;
        27:
            signal_mux_163 <= signal_select_501;
        28:
            signal_mux_163 <= signal_select_500;
        29:
            signal_mux_163 <= signal_select_499;
        30:
            signal_mux_163 <= signal_select_498;
        default:
            signal_mux_163 <= signal_select_497;
        endcase
    end
    assign signal_select_529 = sample[31:31];
    assign signal_select_530 = sample[30:30];
    assign signal_select_531 = sample[29:29];
    assign signal_select_532 = sample[28:28];
    assign signal_select_533 = sample[27:27];
    assign signal_select_534 = sample[26:26];
    assign signal_select_535 = sample[25:25];
    assign signal_select_536 = sample[24:24];
    assign signal_select_537 = sample[23:23];
    assign signal_select_538 = sample[22:22];
    assign signal_select_539 = sample[21:21];
    assign signal_select_540 = sample[20:20];
    assign signal_select_541 = sample[19:19];
    assign signal_select_542 = sample[18:18];
    assign signal_select_543 = sample[17:17];
    assign signal_select_544 = sample[16:16];
    assign signal_select_545 = sample[15:15];
    assign signal_select_546 = sample[14:14];
    assign signal_select_547 = sample[13:13];
    assign signal_select_548 = sample[12:12];
    assign signal_select_549 = sample[11:11];
    assign signal_select_550 = sample[10:10];
    assign signal_select_551 = sample[9:9];
    assign signal_select_552 = sample[8:8];
    assign signal_select_553 = sample[7:7];
    assign signal_select_554 = sample[6:6];
    assign signal_select_555 = sample[5:5];
    assign signal_select_556 = sample[4:4];
    assign signal_select_557 = sample[3:3];
    assign signal_select_558 = sample[2:2];
    assign signal_select_559 = sample[1:1];
    assign signal_select_560 = sample[0:0];
    assign signal_wire_26 = config$capture_pin;
    always @* begin
        case (signal_wire_26)
        0:
            signal_mux_164 <= signal_select_560;
        1:
            signal_mux_164 <= signal_select_559;
        2:
            signal_mux_164 <= signal_select_558;
        3:
            signal_mux_164 <= signal_select_557;
        4:
            signal_mux_164 <= signal_select_556;
        5:
            signal_mux_164 <= signal_select_555;
        6:
            signal_mux_164 <= signal_select_554;
        7:
            signal_mux_164 <= signal_select_553;
        8:
            signal_mux_164 <= signal_select_552;
        9:
            signal_mux_164 <= signal_select_551;
        10:
            signal_mux_164 <= signal_select_550;
        11:
            signal_mux_164 <= signal_select_549;
        12:
            signal_mux_164 <= signal_select_548;
        13:
            signal_mux_164 <= signal_select_547;
        14:
            signal_mux_164 <= signal_select_546;
        15:
            signal_mux_164 <= signal_select_545;
        16:
            signal_mux_164 <= signal_select_544;
        17:
            signal_mux_164 <= signal_select_543;
        18:
            signal_mux_164 <= signal_select_542;
        19:
            signal_mux_164 <= signal_select_541;
        20:
            signal_mux_164 <= signal_select_540;
        21:
            signal_mux_164 <= signal_select_539;
        22:
            signal_mux_164 <= signal_select_538;
        23:
            signal_mux_164 <= signal_select_537;
        24:
            signal_mux_164 <= signal_select_536;
        25:
            signal_mux_164 <= signal_select_535;
        26:
            signal_mux_164 <= signal_select_534;
        27:
            signal_mux_164 <= signal_select_533;
        28:
            signal_mux_164 <= signal_select_532;
        29:
            signal_mux_164 <= signal_select_531;
        30:
            signal_mux_164 <= signal_select_530;
        default:
            signal_mux_164 <= signal_select_529;
        endcase
    end
    assign signal_eq_54 = signal_mux_164 == signal_mux_163;
    assign signal_not_46 = ~ signal_eq_54;
    assign signal_eq_55 = d$sys_op$binary_variant == signal_const_6;
    assign signal_and_132 = is_opcode$7 & signal_eq_55;
    assign signal_and_133 = op_go & signal_and_132;
    assign signal_mux_165 = signal_and_133 ? vdd : capture_armed_0;
    assign signal_mux_166 = captured ? gnd : signal_mux_165;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            capture_armed_reg <= signal_const_1;
        else
            capture_armed_reg <= signal_mux_166;
    end
    assign capture_armed_0 = capture_armed_reg;
    assign signal_and_134 = capture_armed_0 & signal_not_46;
    assign captured = signal_and_134 & signal_eq_53;
    assign signal_const_193 = 24'b000000000000000000000001;
    assign signal_add_6 = now_0 + signal_const_193;
    assign signal_mux_167 = start_0 ? signal_const_20 : signal_add_6;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            now_reg <= signal_const_20;
        else
            now_reg <= signal_mux_167;
    end
    assign now_0 = now_reg;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            capture_reg <= signal_const_20;
        else
            if (captured)
                capture_reg <= now_0;
    end
    assign capture_0 = capture_reg;
    assign signal_select_561 = capture_0[15:0];
    assign signal_wire_27 = config$crc_init;
    assign signal_wire_28 = config$crc_init_high;
    assign crc_init = { signal_wire_28,
                        signal_wire_27 };
    assign signal_select_562 = signal_mux_171[15:0];
    assign signal_cat_129 = { signal_select_562,
                              signal_const };
    assign signal_select_563 = signal_mux_170[23:0];
    assign signal_cat_130 = { signal_select_563,
                              signal_const_34 };
    assign signal_select_564 = signal_mux_169[27:0];
    assign signal_cat_131 = { signal_select_564,
                              signal_const_35 };
    assign signal_select_565 = signal_mux_168[29:0];
    assign signal_cat_132 = { signal_select_565,
                              signal_const_5 };
    assign signal_const_200 = 32'b11111111111111111111111111111110;
    assign signal_const_201 = 32'b11111111111111111111111111111111;
    assign signal_select_566 = signal_wire_31[0:0];
    assign signal_mux_168 = signal_select_566 ? signal_const_200 : signal_const_201;
    assign signal_select_567 = signal_wire_31[1:1];
    assign signal_mux_169 = signal_select_567 ? signal_cat_132 : signal_mux_168;
    assign signal_select_568 = signal_wire_31[2:2];
    assign signal_mux_170 = signal_select_568 ? signal_cat_131 : signal_mux_169;
    assign signal_select_569 = signal_wire_31[3:3];
    assign signal_mux_171 = signal_select_569 ? signal_cat_130 : signal_mux_170;
    assign signal_select_570 = signal_wire_31[4:4];
    assign signal_mux_172 = signal_select_570 ? signal_cat_129 : signal_mux_171;
    assign signal_select_571 = signal_wire_31[5:5];
    assign signal_mux_173 = signal_select_571 ? signal_const_29 : signal_mux_172;
    assign signal_not_47 = ~ signal_mux_173;
    assign signal_xor_3 = signal_cat_133 ^ crc_poly;
    assign signal_select_572 = crc_0[31:1];
    assign signal_cat_133 = { signal_const_1,
                              signal_select_572 };
    assign signal_select_573 = crc_0[0:0];
    assign signal_xor_4 = signal_select_573 ^ signal_mux_176;
    assign signal_mux_174 = signal_xor_4 ? signal_xor_3 : signal_cat_133;
    assign signal_wire_29 = config$crc_poly;
    assign signal_wire_30 = config$crc_poly_high;
    assign crc_poly = { signal_wire_30,
                        signal_wire_29 };
    assign signal_xor_5 = signal_cat_134 ^ crc_poly;
    assign signal_select_574 = crc_0[30:0];
    assign signal_cat_134 = { signal_select_574,
                              signal_const_1 };
    assign signal_select_575 = crc_0[0:0];
    assign signal_select_576 = crc_0[31:31];
    assign signal_select_577 = crc_0[30:30];
    assign signal_select_578 = crc_0[29:29];
    assign signal_select_579 = crc_0[28:28];
    assign signal_select_580 = crc_0[27:27];
    assign signal_select_581 = crc_0[26:26];
    assign signal_select_582 = crc_0[25:25];
    assign signal_select_583 = crc_0[24:24];
    assign signal_select_584 = crc_0[23:23];
    assign signal_select_585 = crc_0[22:22];
    assign signal_select_586 = crc_0[21:21];
    assign signal_select_587 = crc_0[20:20];
    assign signal_select_588 = crc_0[19:19];
    assign signal_select_589 = crc_0[18:18];
    assign signal_select_590 = crc_0[17:17];
    assign signal_select_591 = crc_0[16:16];
    assign signal_select_592 = crc_0[15:15];
    assign signal_select_593 = crc_0[14:14];
    assign signal_select_594 = crc_0[13:13];
    assign signal_select_595 = crc_0[12:12];
    assign signal_select_596 = crc_0[11:11];
    assign signal_select_597 = crc_0[10:10];
    assign signal_select_598 = crc_0[9:9];
    assign signal_select_599 = crc_0[8:8];
    assign signal_select_600 = crc_0[7:7];
    assign signal_select_601 = crc_0[6:6];
    assign signal_select_602 = crc_0[5:5];
    assign signal_select_603 = crc_0[4:4];
    assign signal_select_604 = crc_0[3:3];
    assign signal_select_605 = crc_0[2:2];
    assign signal_select_606 = crc_0[1:1];
    assign signal_select_607 = crc_0[0:0];
    assign signal_const_204 = 6'b000001;
    assign signal_sub_6 = signal_wire_31 - signal_const_204;
    always @* begin
        case (signal_sub_6)
        0:
            signal_mux_175 <= signal_select_607;
        1:
            signal_mux_175 <= signal_select_606;
        2:
            signal_mux_175 <= signal_select_605;
        3:
            signal_mux_175 <= signal_select_604;
        4:
            signal_mux_175 <= signal_select_603;
        5:
            signal_mux_175 <= signal_select_602;
        6:
            signal_mux_175 <= signal_select_601;
        7:
            signal_mux_175 <= signal_select_600;
        8:
            signal_mux_175 <= signal_select_599;
        9:
            signal_mux_175 <= signal_select_598;
        10:
            signal_mux_175 <= signal_select_597;
        11:
            signal_mux_175 <= signal_select_596;
        12:
            signal_mux_175 <= signal_select_595;
        13:
            signal_mux_175 <= signal_select_594;
        14:
            signal_mux_175 <= signal_select_593;
        15:
            signal_mux_175 <= signal_select_592;
        16:
            signal_mux_175 <= signal_select_591;
        17:
            signal_mux_175 <= signal_select_590;
        18:
            signal_mux_175 <= signal_select_589;
        19:
            signal_mux_175 <= signal_select_588;
        20:
            signal_mux_175 <= signal_select_587;
        21:
            signal_mux_175 <= signal_select_586;
        22:
            signal_mux_175 <= signal_select_585;
        23:
            signal_mux_175 <= signal_select_584;
        24:
            signal_mux_175 <= signal_select_583;
        25:
            signal_mux_175 <= signal_select_582;
        26:
            signal_mux_175 <= signal_select_581;
        27:
            signal_mux_175 <= signal_select_580;
        28:
            signal_mux_175 <= signal_select_579;
        29:
            signal_mux_175 <= signal_select_578;
        30:
            signal_mux_175 <= signal_select_577;
        default:
            signal_mux_175 <= signal_select_576;
        endcase
    end
    assign crc_out_bit = signal_wire_32 ? signal_select_575 : signal_mux_175;
    assign signal_select_608 = in_value[0:0];
    assign signal_select_609 = out_value[0:0];
    assign crossing_bit = is_opcode$2 ? signal_select_608 : signal_select_609;
    assign signal_mux_176 = crc_sending_0 ? crc_out_bit : crossing_bit;
    assign signal_select_610 = crc_0[31:31];
    assign signal_select_611 = crc_0[30:30];
    assign signal_select_612 = crc_0[29:29];
    assign signal_select_613 = crc_0[28:28];
    assign signal_select_614 = crc_0[27:27];
    assign signal_select_615 = crc_0[26:26];
    assign signal_select_616 = crc_0[25:25];
    assign signal_select_617 = crc_0[24:24];
    assign signal_select_618 = crc_0[23:23];
    assign signal_select_619 = crc_0[22:22];
    assign signal_select_620 = crc_0[21:21];
    assign signal_select_621 = crc_0[20:20];
    assign signal_select_622 = crc_0[19:19];
    assign signal_select_623 = crc_0[18:18];
    assign signal_select_624 = crc_0[17:17];
    assign signal_select_625 = crc_0[16:16];
    assign signal_select_626 = crc_0[15:15];
    assign signal_select_627 = crc_0[14:14];
    assign signal_select_628 = crc_0[13:13];
    assign signal_select_629 = crc_0[12:12];
    assign signal_select_630 = crc_0[11:11];
    assign signal_select_631 = crc_0[10:10];
    assign signal_select_632 = crc_0[9:9];
    assign signal_select_633 = crc_0[8:8];
    assign signal_select_634 = crc_0[7:7];
    assign signal_select_635 = crc_0[6:6];
    assign signal_select_636 = crc_0[5:5];
    assign signal_select_637 = crc_0[4:4];
    assign signal_select_638 = crc_0[3:3];
    assign signal_select_639 = crc_0[2:2];
    assign signal_select_640 = crc_0[1:1];
    assign signal_select_641 = crc_0[0:0];
    assign signal_wire_31 = config$crc_width;
    assign signal_sub_7 = signal_wire_31 - signal_const_204;
    always @* begin
        case (signal_sub_7)
        0:
            signal_mux_177 <= signal_select_641;
        1:
            signal_mux_177 <= signal_select_640;
        2:
            signal_mux_177 <= signal_select_639;
        3:
            signal_mux_177 <= signal_select_638;
        4:
            signal_mux_177 <= signal_select_637;
        5:
            signal_mux_177 <= signal_select_636;
        6:
            signal_mux_177 <= signal_select_635;
        7:
            signal_mux_177 <= signal_select_634;
        8:
            signal_mux_177 <= signal_select_633;
        9:
            signal_mux_177 <= signal_select_632;
        10:
            signal_mux_177 <= signal_select_631;
        11:
            signal_mux_177 <= signal_select_630;
        12:
            signal_mux_177 <= signal_select_629;
        13:
            signal_mux_177 <= signal_select_628;
        14:
            signal_mux_177 <= signal_select_627;
        15:
            signal_mux_177 <= signal_select_626;
        16:
            signal_mux_177 <= signal_select_625;
        17:
            signal_mux_177 <= signal_select_624;
        18:
            signal_mux_177 <= signal_select_623;
        19:
            signal_mux_177 <= signal_select_622;
        20:
            signal_mux_177 <= signal_select_621;
        21:
            signal_mux_177 <= signal_select_620;
        22:
            signal_mux_177 <= signal_select_619;
        23:
            signal_mux_177 <= signal_select_618;
        24:
            signal_mux_177 <= signal_select_617;
        25:
            signal_mux_177 <= signal_select_616;
        26:
            signal_mux_177 <= signal_select_615;
        27:
            signal_mux_177 <= signal_select_614;
        28:
            signal_mux_177 <= signal_select_613;
        29:
            signal_mux_177 <= signal_select_612;
        30:
            signal_mux_177 <= signal_select_611;
        default:
            signal_mux_177 <= signal_select_610;
        endcase
    end
    assign signal_xor_6 = signal_mux_177 ^ signal_mux_176;
    assign signal_mux_178 = signal_xor_6 ? signal_xor_5 : signal_cat_134;
    assign signal_wire_32 = config$crc_reflect;
    assign signal_mux_179 = signal_wire_32 ? signal_mux_174 : signal_mux_178;
    assign crc_stepped = signal_mux_179 & signal_not_47;
    assign signal_not_48 = ~ line_drop;
    assign signal_or_24 = is_opcode$2 | is_opcode$3;
    assign signal_eq_56 = d$shift_count == signal_const_71;
    assign bit_crosses = signal_eq_56 & signal_or_24;
    assign bit_counts = bit_crosses & signal_not_48;
    assign signal_mux_180 = bit_counts ? crc_stepped : crc_0;
    assign signal_const_207 = 4'b0101;
    assign signal_eq_57 = d$sys_op$binary_variant == signal_const_207;
    assign signal_and_135 = is_opcode$7 & signal_eq_57;
    assign crc_next = signal_and_135 ? crc_init : signal_mux_180;
    assign signal_mux_181 = go ? crc_next : crc_0;
    assign signal_mux_182 = start_0 ? crc_init : signal_mux_181;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            crc_reg <= signal_const_29;
        else
            crc_reg <= signal_mux_182;
    end
    assign crc_0 = crc_reg;
    assign signal_select_642 = crc_0[15:0];
    assign signal_select_643 = signal_mux_185[7:0];
    assign signal_cat_135 = { signal_select_643,
                              signal_const_34 };
    assign signal_select_644 = signal_mux_184[11:0];
    assign signal_cat_136 = { signal_select_644,
                              signal_const_35 };
    assign signal_select_645 = signal_mux_183[13:0];
    assign signal_cat_137 = { signal_select_645,
                              signal_const_5 };
    assign signal_select_646 = d$shift_count[0:0];
    assign signal_mux_183 = signal_select_646 ? signal_const_37 : signal_const_38;
    assign signal_select_647 = d$shift_count[1:1];
    assign signal_mux_184 = signal_select_647 ? signal_cat_137 : signal_mux_183;
    assign signal_select_648 = d$shift_count[2:2];
    assign signal_mux_185 = signal_select_648 ? signal_cat_136 : signal_mux_184;
    assign signal_select_649 = d$shift_count[3:3];
    assign signal_mux_186 = signal_select_649 ? signal_cat_135 : signal_mux_185;
    assign signal_select_650 = d$shift_count[4:4];
    assign signal_mux_187 = signal_select_650 ? signal_const : signal_mux_186;
    assign signal_not_49 = ~ signal_mux_187;
    assign signal_select_651 = signal_mux_191[31:16];
    assign signal_select_652 = signal_mux_191[15:0];
    assign signal_cat_138 = { signal_select_652,
                              signal_select_651 };
    assign signal_select_653 = signal_mux_190[31:8];
    assign signal_select_654 = signal_mux_190[7:0];
    assign signal_cat_139 = { signal_select_654,
                              signal_select_653 };
    assign signal_select_655 = signal_mux_189[31:4];
    assign signal_select_656 = signal_mux_189[3:0];
    assign signal_cat_140 = { signal_select_656,
                              signal_select_655 };
    assign signal_select_657 = signal_mux_188[31:2];
    assign signal_select_658 = signal_mux_188[1:0];
    assign signal_cat_141 = { signal_select_658,
                              signal_select_657 };
    assign signal_select_659 = sample[31:1];
    assign signal_select_660 = sample[0:0];
    assign signal_cat_142 = { signal_select_660,
                              signal_select_659 };
    assign signal_select_661 = signal_wire_42[0:0];
    assign signal_mux_188 = signal_select_661 ? signal_cat_142 : sample;
    assign signal_select_662 = signal_wire_42[1:1];
    assign signal_mux_189 = signal_select_662 ? signal_cat_141 : signal_mux_188;
    assign signal_select_663 = signal_wire_42[2:2];
    assign signal_mux_190 = signal_select_663 ? signal_cat_140 : signal_mux_189;
    assign signal_select_664 = signal_wire_42[3:3];
    assign signal_mux_191 = signal_select_664 ? signal_cat_139 : signal_mux_190;
    assign signal_select_665 = signal_wire_42[4:4];
    assign signal_mux_192 = signal_select_665 ? signal_cat_138 : signal_mux_191;
    assign signal_select_666 = signal_mux_192[15:0];
    assign signal_and_136 = signal_select_666 & signal_not_49;
    always @* begin
        case (d$out_dest$binary_variant)
        0:
            in_source_value <= signal_and_136;
        1:
            in_source_value <= x_0;
        2:
            in_source_value <= y_0;
        3:
            in_source_value <= signal_const;
        4:
            in_source_value <= isr_0;
        5:
            in_source_value <= osr_0;
        6:
            in_source_value <= signal_select_642;
        default:
            in_source_value <= signal_select_561;
        endcase
    end
    assign signal_mux_193 = line_in ? signal_cat_128 : in_source_value;
    assign in_value = signal_mux_193 & mask;
    assign signal_select_667 = signal_mux_196[7:0];
    assign signal_cat_143 = { signal_select_667,
                              signal_const_34 };
    assign signal_select_668 = signal_mux_195[11:0];
    assign signal_cat_144 = { signal_select_668,
                              signal_const_35 };
    assign signal_select_669 = signal_mux_194[13:0];
    assign signal_cat_145 = { signal_select_669,
                              signal_const_5 };
    assign signal_select_670 = isr_0[14:0];
    assign signal_cat_146 = { signal_select_670,
                              signal_const_1 };
    assign signal_select_671 = d$shift_count[0:0];
    assign signal_mux_194 = signal_select_671 ? signal_cat_146 : isr_0;
    assign signal_select_672 = d$shift_count[1:1];
    assign signal_mux_195 = signal_select_672 ? signal_cat_145 : signal_mux_194;
    assign signal_select_673 = d$shift_count[2:2];
    assign signal_mux_196 = signal_select_673 ? signal_cat_144 : signal_mux_195;
    assign signal_select_674 = d$shift_count[3:3];
    assign signal_mux_197 = signal_select_674 ? signal_cat_143 : signal_mux_196;
    assign signal_select_675 = d$shift_count[4:4];
    assign signal_mux_198 = signal_select_675 ? signal_const : signal_mux_197;
    assign signal_or_25 = signal_mux_198 | in_value;
    assign signal_wire_33 = config$in_shift_right;
    assign isr_shifted = signal_wire_33 ? signal_or_23 : signal_or_25;
    assign signal_not_50 = ~ line_drop;
    assign signal_wire_34 = config$push_threshold;
    assign signal_select_676 = signal_add_7[4:0];
    assign signal_cat_147 = { gnd,
                              d$shift_count };
    assign signal_eq_58 = d$sys_op$binary_variant == signal_const_109;
    assign signal_and_137 = is_opcode$7 & signal_eq_58;
    assign signal_mux_199 = signal_and_137 ? osr_count_zero : isr_count_0;
    assign signal_eq_59 = d$mov_dest$binary_variant == signal_const_11;
    assign signal_mux_200 = signal_eq_59 ? osr_count_zero : isr_count_0;
    assign signal_eq_60 = d$out_dest$binary_variant == signal_const_13;
    assign signal_mux_201 = signal_eq_60 ? d$shift_count : isr_count_0;
    assign signal_mux_202 = autopush_now ? osr_count_zero : isr_count_next;
    assign signal_mux_203 = line_drop ? isr_count_0 : signal_mux_202;
    always @* begin
        case (d$opcode$binary_variant)
        0:
            isr_count_next_value <= isr_count_0;
        1:
            isr_count_next_value <= isr_count_0;
        2:
            isr_count_next_value <= signal_mux_203;
        3:
            isr_count_next_value <= signal_mux_201;
        4:
            isr_count_next_value <= signal_mux_200;
        5:
            isr_count_next_value <= isr_count_0;
        6:
            isr_count_next_value <= isr_count_0;
        default:
            isr_count_next_value <= signal_mux_199;
        endcase
    end
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            isr_count_reg <= signal_const_68;
        else
            if (go)
                isr_count_reg <= isr_count_next_value;
    end
    assign isr_count_0 = isr_count_reg;
    assign signal_cat_148 = { gnd,
                              isr_count_0 };
    assign signal_add_7 = signal_cat_148 + signal_cat_147;
    assign signal_const_225 = 6'b010000;
    assign signal_lt_14 = signal_const_225 < signal_add_7;
    assign isr_count_next = signal_lt_14 ? signal_const_84 : signal_select_676;
    assign signal_lt_15 = isr_count_next < signal_wire_34;
    assign signal_not_51 = ~ signal_lt_15;
    assign signal_wire_35 = config$autopush;
    assign signal_and_138 = signal_wire_35 & signal_not_51;
    assign autopush_now = signal_and_138 & signal_not_50;
    assign signal_mux_204 = autopush_now ? signal_const : isr_shifted;
    assign signal_select_677 = line_pair[11:6];
    assign signal_eq_61 = signal_wire_37 == signal_const_74;
    assign signal_and_139 = line_write & signal_eq_61;
    assign signal_const_227 = 12'b000000000000;
    assign signal_select_678 = signal_wire_39[5:0];
    assign signal_select_679 = signal_wire_39[13:8];
    assign signal_cat_149 = { signal_select_679,
                              signal_select_678 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$15 <= signal_const_227;
        else
            if (signal_and_139)
                line_table$15 <= signal_cat_149;
    end
    assign signal_const_228 = 5'b01110;
    assign signal_eq_62 = signal_wire_37 == signal_const_228;
    assign signal_and_140 = line_write & signal_eq_62;
    assign signal_select_680 = signal_wire_39[5:0];
    assign signal_select_681 = signal_wire_39[13:8];
    assign signal_cat_150 = { signal_select_681,
                              signal_select_680 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$14 <= signal_const_227;
        else
            if (signal_and_140)
                line_table$14 <= signal_cat_150;
    end
    assign signal_const_230 = 5'b01101;
    assign signal_eq_63 = signal_wire_37 == signal_const_230;
    assign signal_and_141 = line_write & signal_eq_63;
    assign signal_select_682 = signal_wire_39[5:0];
    assign signal_select_683 = signal_wire_39[13:8];
    assign signal_cat_151 = { signal_select_683,
                              signal_select_682 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$13 <= signal_const_227;
        else
            if (signal_and_141)
                line_table$13 <= signal_cat_151;
    end
    assign signal_const_232 = 5'b01100;
    assign signal_eq_64 = signal_wire_37 == signal_const_232;
    assign signal_and_142 = line_write & signal_eq_64;
    assign signal_select_684 = signal_wire_39[5:0];
    assign signal_select_685 = signal_wire_39[13:8];
    assign signal_cat_152 = { signal_select_685,
                              signal_select_684 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$12 <= signal_const_227;
        else
            if (signal_and_142)
                line_table$12 <= signal_cat_152;
    end
    assign signal_const_234 = 5'b01011;
    assign signal_eq_65 = signal_wire_37 == signal_const_234;
    assign signal_and_143 = line_write & signal_eq_65;
    assign signal_select_686 = signal_wire_39[5:0];
    assign signal_select_687 = signal_wire_39[13:8];
    assign signal_cat_153 = { signal_select_687,
                              signal_select_686 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$11 <= signal_const_227;
        else
            if (signal_and_143)
                line_table$11 <= signal_cat_153;
    end
    assign signal_const_236 = 5'b01010;
    assign signal_eq_66 = signal_wire_37 == signal_const_236;
    assign signal_and_144 = line_write & signal_eq_66;
    assign signal_select_688 = signal_wire_39[5:0];
    assign signal_select_689 = signal_wire_39[13:8];
    assign signal_cat_154 = { signal_select_689,
                              signal_select_688 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$10 <= signal_const_227;
        else
            if (signal_and_144)
                line_table$10 <= signal_cat_154;
    end
    assign signal_const_238 = 5'b01001;
    assign signal_eq_67 = signal_wire_37 == signal_const_238;
    assign signal_and_145 = line_write & signal_eq_67;
    assign signal_select_690 = signal_wire_39[5:0];
    assign signal_select_691 = signal_wire_39[13:8];
    assign signal_cat_155 = { signal_select_691,
                              signal_select_690 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$9 <= signal_const_227;
        else
            if (signal_and_145)
                line_table$9 <= signal_cat_155;
    end
    assign signal_const_240 = 5'b01000;
    assign signal_eq_68 = signal_wire_37 == signal_const_240;
    assign signal_and_146 = line_write & signal_eq_68;
    assign signal_select_692 = signal_wire_39[5:0];
    assign signal_select_693 = signal_wire_39[13:8];
    assign signal_cat_156 = { signal_select_693,
                              signal_select_692 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$8 <= signal_const_227;
        else
            if (signal_and_146)
                line_table$8 <= signal_cat_156;
    end
    assign signal_eq_69 = signal_wire_37 == signal_const_72;
    assign signal_and_147 = line_write & signal_eq_69;
    assign signal_select_694 = signal_wire_39[5:0];
    assign signal_select_695 = signal_wire_39[13:8];
    assign signal_cat_157 = { signal_select_695,
                              signal_select_694 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$7 <= signal_const_227;
        else
            if (signal_and_147)
                line_table$7 <= signal_cat_157;
    end
    assign signal_const_244 = 5'b00110;
    assign signal_eq_70 = signal_wire_37 == signal_const_244;
    assign signal_and_148 = line_write & signal_eq_70;
    assign signal_select_696 = signal_wire_39[5:0];
    assign signal_select_697 = signal_wire_39[13:8];
    assign signal_cat_158 = { signal_select_697,
                              signal_select_696 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$6 <= signal_const_227;
        else
            if (signal_and_148)
                line_table$6 <= signal_cat_158;
    end
    assign signal_const_246 = 5'b00101;
    assign signal_eq_71 = signal_wire_37 == signal_const_246;
    assign signal_and_149 = line_write & signal_eq_71;
    assign signal_select_698 = signal_wire_39[5:0];
    assign signal_select_699 = signal_wire_39[13:8];
    assign signal_cat_159 = { signal_select_699,
                              signal_select_698 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$5 <= signal_const_227;
        else
            if (signal_and_149)
                line_table$5 <= signal_cat_159;
    end
    assign signal_const_248 = 5'b00100;
    assign signal_eq_72 = signal_wire_37 == signal_const_248;
    assign signal_and_150 = line_write & signal_eq_72;
    assign signal_select_700 = signal_wire_39[5:0];
    assign signal_select_701 = signal_wire_39[13:8];
    assign signal_cat_160 = { signal_select_701,
                              signal_select_700 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$4 <= signal_const_227;
        else
            if (signal_and_150)
                line_table$4 <= signal_cat_160;
    end
    assign signal_const_250 = 5'b00011;
    assign signal_eq_73 = signal_wire_37 == signal_const_250;
    assign signal_and_151 = line_write & signal_eq_73;
    assign signal_select_702 = signal_wire_39[5:0];
    assign signal_select_703 = signal_wire_39[13:8];
    assign signal_cat_161 = { signal_select_703,
                              signal_select_702 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$3 <= signal_const_227;
        else
            if (signal_and_151)
                line_table$3 <= signal_cat_161;
    end
    assign signal_eq_74 = signal_wire_37 == signal_const_65;
    assign signal_and_152 = line_write & signal_eq_74;
    assign signal_select_704 = signal_wire_39[5:0];
    assign signal_select_705 = signal_wire_39[13:8];
    assign signal_cat_162 = { signal_select_705,
                              signal_select_704 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$2 <= signal_const_227;
        else
            if (signal_and_152)
                line_table$2 <= signal_cat_162;
    end
    assign signal_eq_75 = signal_wire_37 == signal_const_71;
    assign signal_and_153 = line_write & signal_eq_75;
    assign signal_select_706 = signal_wire_39[5:0];
    assign signal_select_707 = signal_wire_39[13:8];
    assign signal_cat_163 = { signal_select_707,
                              signal_select_706 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$1 <= signal_const_227;
        else
            if (signal_and_153)
                line_table$1 <= signal_cat_163;
    end
    assign signal_eq_76 = signal_wire_37 == signal_const_68;
    assign signal_and_154 = line_write & signal_eq_76;
    assign signal_select_708 = signal_wire_39[5:0];
    assign signal_select_709 = signal_wire_39[13:8];
    assign signal_cat_164 = { signal_select_709,
                              signal_select_708 };
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_table$0 <= signal_const_227;
        else
            if (signal_and_154)
                line_table$0 <= signal_cat_164;
    end
    assign line_rx_start = line_modes[7:4];
    assign signal_select_710 = line_rx_entry[3:0];
    assign signal_mux_205 = line_steps_in ? signal_select_710 : line_rx_0;
    assign signal_mux_206 = start_0 ? line_rx_start : signal_mux_205;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_rx_reg <= signal_const_35;
        else
            line_rx_reg <= signal_mux_206;
    end
    assign line_rx_0 = line_rx_reg;
    assign signal_select_711 = line_pair[11:6];
    assign signal_select_712 = line_pair[5:0];
    assign signal_select_713 = pin_out_base[31:31];
    assign signal_select_714 = pin_out_base[30:30];
    assign signal_select_715 = pin_out_base[29:29];
    assign signal_select_716 = pin_out_base[28:28];
    assign signal_select_717 = pin_out_base[27:27];
    assign signal_select_718 = pin_out_base[26:26];
    assign signal_select_719 = pin_out_base[25:25];
    assign signal_select_720 = pin_out_base[24:24];
    assign signal_select_721 = pin_out_base[23:23];
    assign signal_select_722 = pin_out_base[22:22];
    assign signal_select_723 = pin_out_base[21:21];
    assign signal_select_724 = pin_out_base[20:20];
    assign signal_select_725 = pin_out_base[19:19];
    assign signal_select_726 = pin_out_base[18:18];
    assign signal_select_727 = pin_out_base[17:17];
    assign signal_select_728 = pin_out_base[16:16];
    assign signal_select_729 = pin_out_base[15:15];
    assign signal_select_730 = pin_out_base[14:14];
    assign signal_select_731 = pin_out_base[13:13];
    assign signal_select_732 = pin_out_base[12:12];
    assign signal_select_733 = pin_out_base[11:11];
    assign signal_select_734 = pin_out_base[10:10];
    assign signal_select_735 = pin_out_base[9:9];
    assign signal_select_736 = pin_out_base[8:8];
    assign signal_select_737 = pin_out_base[7:7];
    assign signal_select_738 = pin_out_base[6:6];
    assign signal_select_739 = pin_out_base[5:5];
    assign signal_select_740 = pin_out_base[4:4];
    assign signal_select_741 = pin_out_base[3:3];
    assign signal_select_742 = pin_out_base[2:2];
    assign signal_select_743 = pin_out_base[1:1];
    assign signal_select_744 = signal_mux_210[31:16];
    assign signal_select_745 = signal_mux_210[15:0];
    assign signal_cat_165 = { signal_select_745,
                              signal_select_744 };
    assign signal_select_746 = signal_mux_209[31:24];
    assign signal_select_747 = signal_mux_209[23:0];
    assign signal_cat_166 = { signal_select_747,
                              signal_select_746 };
    assign signal_select_748 = signal_mux_208[31:28];
    assign signal_select_749 = signal_mux_208[27:0];
    assign signal_cat_167 = { signal_select_749,
                              signal_select_748 };
    assign signal_select_750 = signal_mux_207[31:30];
    assign signal_select_751 = signal_mux_207[29:0];
    assign signal_cat_168 = { signal_select_751,
                              signal_select_750 };
    assign signal_select_752 = signal_cat_171[31:31];
    assign signal_select_753 = signal_cat_171[30:0];
    assign signal_cat_169 = { signal_select_753,
                              signal_select_752 };
    assign signal_cat_170 = { signal_const_51,
                              d$side_set };
    assign signal_cat_171 = { signal_const,
                              signal_cat_170 };
    assign signal_select_754 = signal_wire_52[0:0];
    assign signal_mux_207 = signal_select_754 ? signal_cat_169 : signal_cat_171;
    assign signal_select_755 = signal_wire_52[1:1];
    assign signal_mux_208 = signal_select_755 ? signal_cat_168 : signal_mux_207;
    assign signal_select_756 = signal_wire_52[2:2];
    assign signal_mux_209 = signal_select_756 ? signal_cat_167 : signal_mux_208;
    assign signal_select_757 = signal_wire_52[3:3];
    assign signal_mux_210 = signal_select_757 ? signal_cat_166 : signal_mux_209;
    assign signal_select_758 = signal_wire_52[4:4];
    assign signal_mux_211 = signal_select_758 ? signal_cat_165 : signal_mux_210;
    assign signal_and_155 = signal_mux_211 & signal_and_156;
    assign signal_select_759 = signal_mux_220[31:16];
    assign signal_select_760 = signal_mux_220[15:0];
    assign signal_cat_172 = { signal_select_760,
                              signal_select_759 };
    assign signal_select_761 = signal_mux_219[31:24];
    assign signal_select_762 = signal_mux_219[23:0];
    assign signal_cat_173 = { signal_select_762,
                              signal_select_761 };
    assign signal_select_763 = signal_mux_218[31:28];
    assign signal_select_764 = signal_mux_218[27:0];
    assign signal_cat_174 = { signal_select_764,
                              signal_select_763 };
    assign signal_select_765 = signal_mux_217[31:30];
    assign signal_select_766 = signal_mux_217[29:0];
    assign signal_cat_175 = { signal_select_766,
                              signal_select_765 };
    assign signal_select_767 = signal_cat_180[31:31];
    assign signal_select_768 = signal_cat_180[30:0];
    assign signal_cat_176 = { signal_select_768,
                              signal_select_767 };
    assign signal_select_769 = signal_mux_214[7:0];
    assign signal_cat_177 = { signal_select_769,
                              signal_const_34 };
    assign signal_select_770 = signal_mux_213[11:0];
    assign signal_cat_178 = { signal_select_770,
                              signal_const_35 };
    assign signal_select_771 = signal_mux_212[13:0];
    assign signal_cat_179 = { signal_select_771,
                              signal_const_5 };
    assign signal_select_772 = signal_cat_243[0:0];
    assign signal_mux_212 = signal_select_772 ? signal_const_37 : signal_const_38;
    assign signal_select_773 = signal_cat_243[1:1];
    assign signal_mux_213 = signal_select_773 ? signal_cat_179 : signal_mux_212;
    assign signal_select_774 = signal_cat_243[2:2];
    assign signal_mux_214 = signal_select_774 ? signal_cat_178 : signal_mux_213;
    assign signal_select_775 = signal_cat_243[3:3];
    assign signal_mux_215 = signal_select_775 ? signal_cat_177 : signal_mux_214;
    assign signal_select_776 = signal_cat_243[4:4];
    assign signal_mux_216 = signal_select_776 ? signal_const : signal_mux_215;
    assign signal_not_52 = ~ signal_mux_216;
    assign signal_cat_180 = { signal_const,
                              signal_not_52 };
    assign signal_select_777 = signal_wire_52[0:0];
    assign signal_mux_217 = signal_select_777 ? signal_cat_176 : signal_cat_180;
    assign signal_select_778 = signal_wire_52[1:1];
    assign signal_mux_218 = signal_select_778 ? signal_cat_175 : signal_mux_217;
    assign signal_select_779 = signal_wire_52[2:2];
    assign signal_mux_219 = signal_select_779 ? signal_cat_174 : signal_mux_218;
    assign signal_select_780 = signal_wire_52[3:3];
    assign signal_mux_220 = signal_select_780 ? signal_cat_173 : signal_mux_219;
    assign signal_select_781 = signal_wire_52[4:4];
    assign signal_mux_221 = signal_select_781 ? signal_cat_172 : signal_mux_220;
    assign signal_and_156 = signal_mux_221 & signal_const_32;
    assign signal_not_53 = ~ signal_and_156;
    assign signal_select_782 = signal_mux_225[31:16];
    assign signal_select_783 = signal_mux_225[15:0];
    assign signal_cat_181 = { signal_select_783,
                              signal_select_782 };
    assign signal_select_784 = signal_mux_224[31:24];
    assign signal_select_785 = signal_mux_224[23:0];
    assign signal_cat_182 = { signal_select_785,
                              signal_select_784 };
    assign signal_select_786 = signal_mux_223[31:28];
    assign signal_select_787 = signal_mux_223[27:0];
    assign signal_cat_183 = { signal_select_787,
                              signal_select_786 };
    assign signal_select_788 = signal_mux_222[31:30];
    assign signal_select_789 = signal_mux_222[29:0];
    assign signal_cat_184 = { signal_select_789,
                              signal_select_788 };
    assign signal_select_790 = signal_cat_188[31:31];
    assign signal_select_791 = signal_cat_188[30:0];
    assign signal_cat_185 = { signal_select_791,
                              signal_select_790 };
    assign signal_not_54 = ~ signal_not_55;
    assign signal_select_792 = out_value[0:0];
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            flip_bit_reg <= signal_const_1;
        else
            if (starts_manchester_bit)
                flip_bit_reg <= signal_select_792;
    end
    assign flip_bit_0 = flip_bit_reg;
    assign signal_not_55 = ~ flip_bit_0;
    assign signal_cat_186 = { signal_not_55,
                              signal_not_54 };
    assign signal_cat_187 = { signal_const_51,
                              signal_cat_186 };
    assign signal_cat_188 = { signal_const,
                              signal_cat_187 };
    assign signal_select_793 = signal_wire_50[0:0];
    assign signal_mux_222 = signal_select_793 ? signal_cat_185 : signal_cat_188;
    assign signal_select_794 = signal_wire_50[1:1];
    assign signal_mux_223 = signal_select_794 ? signal_cat_184 : signal_mux_222;
    assign signal_select_795 = signal_wire_50[2:2];
    assign signal_mux_224 = signal_select_795 ? signal_cat_183 : signal_mux_223;
    assign signal_select_796 = signal_wire_50[3:3];
    assign signal_mux_225 = signal_select_796 ? signal_cat_182 : signal_mux_224;
    assign signal_select_797 = signal_wire_50[4:4];
    assign signal_mux_226 = signal_select_797 ? signal_cat_181 : signal_mux_225;
    assign signal_and_157 = signal_mux_226 & signal_and_158;
    assign signal_select_798 = signal_mux_230[31:16];
    assign signal_select_799 = signal_mux_230[15:0];
    assign signal_cat_189 = { signal_select_799,
                              signal_select_798 };
    assign signal_select_800 = signal_mux_229[31:24];
    assign signal_select_801 = signal_mux_229[23:0];
    assign signal_cat_190 = { signal_select_801,
                              signal_select_800 };
    assign signal_select_802 = signal_mux_228[31:28];
    assign signal_select_803 = signal_mux_228[27:0];
    assign signal_cat_191 = { signal_select_803,
                              signal_select_802 };
    assign signal_select_804 = signal_mux_227[31:30];
    assign signal_select_805 = signal_mux_227[29:0];
    assign signal_cat_192 = { signal_select_805,
                              signal_select_804 };
    assign signal_select_806 = signal_wire_50[0:0];
    assign signal_mux_227 = signal_select_806 ? signal_const_54 : signal_const_55;
    assign signal_select_807 = signal_wire_50[1:1];
    assign signal_mux_228 = signal_select_807 ? signal_cat_192 : signal_mux_227;
    assign signal_select_808 = signal_wire_50[2:2];
    assign signal_mux_229 = signal_select_808 ? signal_cat_191 : signal_mux_228;
    assign signal_select_809 = signal_wire_50[3:3];
    assign signal_mux_230 = signal_select_809 ? signal_cat_190 : signal_mux_229;
    assign signal_select_810 = signal_wire_50[4:4];
    assign signal_mux_231 = signal_select_810 ? signal_cat_189 : signal_mux_230;
    assign signal_and_158 = signal_mux_231 & signal_const_32;
    assign signal_not_56 = ~ signal_and_158;
    assign signal_and_159 = pin_out_0 & signal_not_56;
    assign signal_or_26 = signal_and_159 | signal_and_157;
    assign signal_mux_232 = issue ? gnd : flip_pending_0;
    assign signal_eq_77 = d$shift_count == signal_const_71;
    assign manchester_out = signal_wire_36 & signal_eq_77;
    assign signal_eq_78 = d$out_dest$binary_variant == signal_const_40;
    assign signal_and_160 = op_go & is_opcode$3;
    assign signal_and_161 = signal_and_160 & signal_eq_78;
    assign starts_manchester_bit = signal_and_161 & manchester_out;
    assign signal_mux_233 = starts_manchester_bit ? vdd : signal_mux_232;
    assign signal_mux_234 = start_0 ? gnd : signal_mux_233;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            flip_pending_reg <= signal_const_1;
        else
            flip_pending_reg <= signal_mux_234;
    end
    assign flip_pending_0 = flip_pending_reg;
    assign pin_out_flipped = flip_pending_0 ? signal_or_26 : pin_out_0;
    assign signal_and_162 = pin_out_flipped & signal_not_53;
    assign pin_out_side = signal_and_162 | signal_and_155;
    assign pin_out_base = signal_wire_53 ? pin_out_flipped : pin_out_side;
    assign signal_select_811 = pin_out_base[0:0];
    always @* begin
        case (signal_wire_50)
        0:
            out_pin <= signal_select_811;
        1:
            out_pin <= signal_select_743;
        2:
            out_pin <= signal_select_742;
        3:
            out_pin <= signal_select_741;
        4:
            out_pin <= signal_select_740;
        5:
            out_pin <= signal_select_739;
        6:
            out_pin <= signal_select_738;
        7:
            out_pin <= signal_select_737;
        8:
            out_pin <= signal_select_736;
        9:
            out_pin <= signal_select_735;
        10:
            out_pin <= signal_select_734;
        11:
            out_pin <= signal_select_733;
        12:
            out_pin <= signal_select_732;
        13:
            out_pin <= signal_select_731;
        14:
            out_pin <= signal_select_730;
        15:
            out_pin <= signal_select_729;
        16:
            out_pin <= signal_select_728;
        17:
            out_pin <= signal_select_727;
        18:
            out_pin <= signal_select_726;
        19:
            out_pin <= signal_select_725;
        20:
            out_pin <= signal_select_724;
        21:
            out_pin <= signal_select_723;
        22:
            out_pin <= signal_select_722;
        23:
            out_pin <= signal_select_721;
        24:
            out_pin <= signal_select_720;
        25:
            out_pin <= signal_select_719;
        26:
            out_pin <= signal_select_718;
        27:
            out_pin <= signal_select_717;
        28:
            out_pin <= signal_select_716;
        29:
            out_pin <= signal_select_715;
        30:
            out_pin <= signal_select_714;
        default:
            out_pin <= signal_select_713;
        endcase
    end
    assign signal_select_812 = line_modes[0:0];
    assign signal_and_163 = signal_select_812 & out_pin;
    assign signal_eq_79 = d$sys_op$binary_variant == signal_const_104;
    assign signal_and_164 = is_opcode$7 & signal_eq_79;
    assign signal_and_165 = op_go & signal_and_164;
    assign signal_select_813 = out_value[0:0];
    assign signal_select_814 = line_tx_entry[5:5];
    assign signal_select_815 = line_rx_entry[5:5];
    assign signal_mux_235 = line_steps_in ? signal_select_815 : line_flag_0;
    assign signal_mux_236 = line_steps_out ? signal_select_814 : signal_mux_235;
    assign signal_not_57 = ~ line_stuffs;
    assign signal_eq_80 = d$sys_op$binary_variant == signal_const_104;
    assign signal_and_166 = is_opcode$7 & signal_eq_80;
    assign signal_and_167 = op_go & signal_and_166;
    assign signal_and_168 = signal_and_167 & signal_not_57;
    assign signal_mux_237 = signal_and_168 ? gnd : signal_mux_236;
    assign signal_mux_238 = start_0 ? gnd : signal_mux_237;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_flag_reg <= signal_const_1;
        else
            line_flag_reg <= signal_mux_238;
    end
    assign line_flag_0 = line_flag_reg;
    assign line_stuffs = line_modes[8:8];
    line_stuff
        line_stuff
        ( .clock(signal_wire_60),
          .clear(signal_wire_59),
          .start(start_0),
          .enable(line_stuffs),
          .step(line_steps_out),
          .stuffing(line_flag_0),
          .data(signal_select_813),
          .finish(signal_and_165),
          .sent(signal_inst_1[0:0]),
          .owed(signal_inst_1[1:1]),
          .held(signal_inst_1[16:2]),
          .count(signal_inst_1[20:17]),
          .draining(signal_inst_1[21:21]) );
    assign signal_select_816 = signal_inst_1[0:0];
    assign signal_xor_7 = signal_select_816 ^ signal_and_163;
    assign line_tx_entry = signal_xor_7 ? signal_select_711 : signal_select_712;
    assign signal_select_817 = line_tx_entry[3:0];
    assign signal_eq_81 = d$shift_count == signal_const_71;
    assign signal_wire_36 = config$manchester;
    assign signal_not_58 = ~ signal_wire_36;
    assign signal_and_169 = signal_wire_40 & signal_not_58;
    assign line_out = signal_and_169 & signal_eq_81;
    assign signal_eq_82 = d$out_dest$binary_variant == signal_const_40;
    assign signal_and_170 = op_go & is_opcode$3;
    assign signal_and_171 = signal_and_170 & signal_eq_82;
    assign line_steps_out = signal_and_171 & line_out;
    assign signal_mux_239 = line_steps_out ? signal_select_817 : line_tx_0;
    assign signal_mux_240 = start_0 ? signal_const_35 : signal_mux_239;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_tx_reg <= signal_const_35;
        else
            line_tx_reg <= signal_mux_240;
    end
    assign line_tx_0 = line_tx_reg;
    assign signal_mux_241 = is_opcode$2 ? line_rx_0 : line_tx_0;
    always @* begin
        case (signal_mux_241)
        0:
            line_pair <= line_table$0;
        1:
            line_pair <= line_table$1;
        2:
            line_pair <= line_table$2;
        3:
            line_pair <= line_table$3;
        4:
            line_pair <= line_table$4;
        5:
            line_pair <= line_table$5;
        6:
            line_pair <= line_table$6;
        7:
            line_pair <= line_table$7;
        8:
            line_pair <= line_table$8;
        9:
            line_pair <= line_table$9;
        10:
            line_pair <= line_table$10;
        11:
            line_pair <= line_table$11;
        12:
            line_pair <= line_table$12;
        13:
            line_pair <= line_table$13;
        14:
            line_pair <= line_table$14;
        default:
            line_pair <= line_table$15;
        endcase
    end
    assign signal_select_818 = line_pair[5:0];
    assign line_steps_in = op_go & line_in;
    assign signal_mux_242 = line_steps_in ? line_pin : line_last_0;
    assign signal_mux_243 = start_0 ? gnd : signal_mux_242;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_last_reg <= signal_const_1;
        else
            line_last_reg <= signal_mux_243;
    end
    assign line_last_0 = line_last_reg;
    assign signal_wire_37 = line_write$addr;
    assign signal_eq_83 = signal_wire_37 == signal_const_84;
    assign signal_wire_38 = line_write$valid;
    assign line_write = signal_wire_38 & halted_0;
    assign signal_and_172 = line_write & signal_eq_83;
    assign signal_wire_39 = line_write$data;
    assign signal_select_819 = signal_wire_39[8:0];
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            line_modes <= signal_const_26;
        else
            if (signal_and_172)
                line_modes <= signal_select_819;
    end
    assign signal_select_820 = line_modes[1:1];
    assign signal_and_173 = signal_select_820 & line_last_0;
    assign signal_select_821 = sample[31:31];
    assign signal_select_822 = sample[30:30];
    assign signal_select_823 = sample[29:29];
    assign signal_select_824 = sample[28:28];
    assign signal_select_825 = sample[27:27];
    assign signal_select_826 = sample[26:26];
    assign signal_select_827 = sample[25:25];
    assign signal_select_828 = sample[24:24];
    assign signal_select_829 = sample[23:23];
    assign signal_select_830 = sample[22:22];
    assign signal_select_831 = sample[21:21];
    assign signal_select_832 = sample[20:20];
    assign signal_select_833 = sample[19:19];
    assign signal_select_834 = sample[18:18];
    assign signal_select_835 = sample[17:17];
    assign signal_select_836 = sample[16:16];
    assign signal_select_837 = sample[15:15];
    assign signal_select_838 = sample[14:14];
    assign signal_select_839 = sample[13:13];
    assign signal_select_840 = sample[12:12];
    assign signal_select_841 = sample[11:11];
    assign signal_select_842 = sample[10:10];
    assign signal_select_843 = sample[9:9];
    assign signal_select_844 = sample[8:8];
    assign signal_select_845 = sample[7:7];
    assign signal_select_846 = sample[6:6];
    assign signal_select_847 = sample[5:5];
    assign signal_select_848 = sample[4:4];
    assign signal_select_849 = sample[3:3];
    assign signal_select_850 = sample[2:2];
    assign signal_select_851 = sample[1:1];
    assign signal_select_852 = sample[0:0];
    always @* begin
        case (signal_wire_42)
        0:
            line_pin <= signal_select_852;
        1:
            line_pin <= signal_select_851;
        2:
            line_pin <= signal_select_850;
        3:
            line_pin <= signal_select_849;
        4:
            line_pin <= signal_select_848;
        5:
            line_pin <= signal_select_847;
        6:
            line_pin <= signal_select_846;
        7:
            line_pin <= signal_select_845;
        8:
            line_pin <= signal_select_844;
        9:
            line_pin <= signal_select_843;
        10:
            line_pin <= signal_select_842;
        11:
            line_pin <= signal_select_841;
        12:
            line_pin <= signal_select_840;
        13:
            line_pin <= signal_select_839;
        14:
            line_pin <= signal_select_838;
        15:
            line_pin <= signal_select_837;
        16:
            line_pin <= signal_select_836;
        17:
            line_pin <= signal_select_835;
        18:
            line_pin <= signal_select_834;
        19:
            line_pin <= signal_select_833;
        20:
            line_pin <= signal_select_832;
        21:
            line_pin <= signal_select_831;
        22:
            line_pin <= signal_select_830;
        23:
            line_pin <= signal_select_829;
        24:
            line_pin <= signal_select_828;
        25:
            line_pin <= signal_select_827;
        26:
            line_pin <= signal_select_826;
        27:
            line_pin <= signal_select_825;
        28:
            line_pin <= signal_select_824;
        29:
            line_pin <= signal_select_823;
        30:
            line_pin <= signal_select_822;
        default:
            line_pin <= signal_select_821;
        endcase
    end
    assign signal_xor_8 = line_pin ^ signal_and_173;
    assign line_rx_entry = signal_xor_8 ? signal_select_677 : signal_select_818;
    assign signal_select_853 = line_rx_entry[5:5];
    assign signal_eq_84 = d$out_dest$binary_variant == signal_const_40;
    assign signal_eq_85 = d$shift_count == signal_const_71;
    assign signal_eq_86 = signal_select_995 == signal_const_14;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            is_opcode$2 <= gnd;
        else
            if (ir_load)
                is_opcode$2 <= signal_eq_86;
    end
    assign signal_wire_40 = config$line_code;
    assign signal_and_174 = signal_wire_40 & is_opcode$2;
    assign signal_and_175 = signal_and_174 & signal_eq_85;
    assign line_in = signal_and_175 & signal_eq_84;
    assign line_drop = line_in & signal_select_853;
    assign signal_mux_244 = line_drop ? isr_0 : signal_mux_204;
    always @* begin
        case (d$opcode$binary_variant)
        0:
            isr_next <= isr_0;
        1:
            isr_next <= isr_0;
        2:
            isr_next <= signal_mux_244;
        3:
            isr_next <= signal_mux_146;
        4:
            isr_next <= signal_mux_145;
        5:
            isr_next <= isr_0;
        6:
            isr_next <= isr_0;
        default:
            isr_next <= signal_mux_144;
        endcase
    end
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            isr_reg <= signal_const;
        else
            if (go)
                isr_reg <= isr_next;
    end
    assign isr_0 = isr_reg;
    assign signal_xor_9 = p_0 ^ alu_operand;
    assign signal_sub_8 = p_0 - alu_operand;
    assign signal_add_8 = p_0 + alu_operand;
    always @* begin
        case (d$alu_op$binary_variant)
        0:
            signal_mux_245 <= signal_add_8;
        1:
            signal_mux_245 <= signal_sub_8;
        default:
            signal_mux_245 <= signal_xor_9;
        endcase
    end
    assign signal_eq_87 = d$alu_dest$binary_variant == signal_const_8;
    assign signal_mux_246 = signal_eq_87 ? signal_mux_245 : p_0;
    assign signal_cat_193 = { signal_const_30,
                              d$set_value };
    assign signal_eq_88 = d$set_dest$binary_variant == signal_const_11;
    assign signal_mux_247 = signal_eq_88 ? signal_cat_193 : p_0;
    assign signal_eq_89 = d$mov_dest$binary_variant == signal_const_9;
    assign signal_mux_248 = signal_eq_89 ? mov_value : p_0;
    assign signal_eq_90 = d$out_dest$binary_variant == signal_const_9;
    assign signal_mux_249 = signal_eq_90 ? out_value : p_0;
    always @* begin
        case (d$opcode$binary_variant)
        0:
            p_next <= p_0;
        1:
            p_next <= p_0;
        2:
            p_next <= p_0;
        3:
            p_next <= signal_mux_249;
        4:
            p_next <= signal_mux_248;
        5:
            p_next <= signal_mux_247;
        6:
            p_next <= signal_mux_246;
        default:
            p_next <= p_0;
        endcase
    end
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            p_reg <= signal_const;
        else
            if (go)
                p_reg <= p_next;
    end
    assign p_0 = p_reg;
    assign signal_xor_10 = y_0 ^ alu_operand;
    assign signal_sub_9 = y_0 - alu_operand;
    assign signal_add_9 = y_0 + alu_operand;
    always @* begin
        case (d$alu_op$binary_variant)
        0:
            signal_mux_250 <= signal_add_9;
        1:
            signal_mux_250 <= signal_sub_9;
        default:
            signal_mux_250 <= signal_xor_10;
        endcase
    end
    assign signal_eq_91 = d$alu_dest$binary_variant == signal_const_4;
    assign signal_mux_251 = signal_eq_91 ? signal_mux_250 : y_0;
    assign signal_cat_194 = { signal_const_30,
                              d$set_value };
    assign signal_eq_92 = d$set_dest$binary_variant == signal_const_14;
    assign signal_mux_252 = signal_eq_92 ? signal_cat_194 : y_0;
    assign signal_eq_93 = d$mov_dest$binary_variant == signal_const_14;
    assign signal_mux_253 = signal_eq_93 ? mov_value : y_0;
    assign signal_eq_94 = d$out_dest$binary_variant == signal_const_14;
    assign signal_mux_254 = signal_eq_94 ? out_value : y_0;
    assign signal_const_303 = 16'b0000000000000001;
    assign signal_sub_10 = y_0 - signal_const_303;
    assign signal_eq_95 = d$jmp_cond$binary_variant == signal_const_25;
    assign signal_mux_255 = signal_eq_95 ? signal_sub_10 : y_0;
    always @* begin
        case (d$opcode$binary_variant)
        0:
            y_next <= signal_mux_255;
        1:
            y_next <= y_0;
        2:
            y_next <= y_0;
        3:
            y_next <= signal_mux_254;
        4:
            y_next <= signal_mux_253;
        5:
            y_next <= signal_mux_252;
        6:
            y_next <= signal_mux_251;
        default:
            y_next <= y_0;
        endcase
    end
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            y_reg <= signal_const;
        else
            if (go)
                y_reg <= y_next;
    end
    assign y_0 = y_reg;
    always @* begin
        case (d$alu_reg$binary_variant)
        0:
            signal_mux_256 <= x_0;
        1:
            signal_mux_256 <= y_0;
        2:
            signal_mux_256 <= p_0;
        3:
            signal_mux_256 <= isr_0;
        default:
            signal_mux_256 <= osr_0;
        endcase
    end
    assign d$alu_reg$binary_variant = word[2:0];
    assign signal_const_305 = 13'b0000000000000;
    assign signal_cat_195 = { signal_const_305,
                              d$alu_reg$binary_variant };
    assign d$alu_is_reg = word[3:3];
    assign alu_operand = d$alu_is_reg ? signal_mux_256 : signal_cat_195;
    assign signal_add_10 = x_0 + alu_operand;
    assign d$alu_op$binary_variant = word[5:4];
    always @* begin
        case (d$alu_op$binary_variant)
        0:
            signal_mux_257 <= signal_add_10;
        1:
            signal_mux_257 <= signal_sub_5;
        default:
            signal_mux_257 <= signal_xor_2;
        endcase
    end
    assign d$alu_dest$binary_variant = word[7:6];
    assign signal_eq_96 = d$alu_dest$binary_variant == signal_const_5;
    assign signal_mux_258 = signal_eq_96 ? signal_mux_257 : x_0;
    assign d$set_value = word[4:0];
    assign signal_cat_196 = { signal_const_30,
                              d$set_value };
    assign signal_const_308 = 3'b001;
    assign d$set_dest$binary_variant = word[7:5];
    assign signal_eq_97 = d$set_dest$binary_variant == signal_const_308;
    assign signal_mux_259 = signal_eq_97 ? signal_cat_196 : x_0;
    assign signal_eq_98 = d$mov_dest$binary_variant == signal_const_308;
    assign signal_mux_260 = signal_eq_98 ? mov_value : x_0;
    assign signal_eq_99 = d$out_dest$binary_variant == signal_const_308;
    assign signal_mux_261 = signal_eq_99 ? out_value : x_0;
    assign signal_sub_11 = x_0 - signal_const_303;
    assign d$jmp_cond$binary_variant = word[12:9];
    assign signal_eq_100 = d$jmp_cond$binary_variant == signal_const_77;
    assign signal_mux_262 = signal_eq_100 ? signal_sub_11 : x_0;
    always @* begin
        case (d$opcode$binary_variant)
        0:
            x_next <= signal_mux_262;
        1:
            x_next <= x_0;
        2:
            x_next <= x_0;
        3:
            x_next <= signal_mux_261;
        4:
            x_next <= signal_mux_260;
        5:
            x_next <= signal_mux_259;
        6:
            x_next <= signal_mux_258;
        default:
            x_next <= x_0;
        endcase
    end
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            x_reg <= signal_const;
        else
            if (go)
                x_reg <= x_next;
    end
    assign x_0 = x_reg;
    assign signal_cat_197 = { signal_const_34,
                              x_0 };
    assign signal_select_854 = signal_mux_265[7:0];
    assign signal_cat_198 = { signal_select_854,
                              signal_const_34 };
    assign signal_select_855 = signal_mux_264[11:0];
    assign signal_cat_199 = { signal_select_855,
                              signal_const_35 };
    assign signal_select_856 = signal_mux_263[13:0];
    assign signal_cat_200 = { signal_select_856,
                              signal_const_5 };
    assign signal_select_857 = signal_wire_41[0:0];
    assign signal_mux_263 = signal_select_857 ? signal_const_37 : signal_const_38;
    assign signal_select_858 = signal_wire_41[1:1];
    assign signal_mux_264 = signal_select_858 ? signal_cat_200 : signal_mux_263;
    assign signal_select_859 = signal_wire_41[2:2];
    assign signal_mux_265 = signal_select_859 ? signal_cat_199 : signal_mux_264;
    assign signal_select_860 = signal_wire_41[3:3];
    assign signal_mux_266 = signal_select_860 ? signal_cat_198 : signal_mux_265;
    assign signal_wire_41 = config$in_count;
    assign signal_select_861 = signal_wire_41[4:4];
    assign signal_mux_267 = signal_select_861 ? signal_const : signal_mux_266;
    assign signal_not_59 = ~ signal_mux_267;
    assign signal_select_862 = signal_mux_271[31:16];
    assign signal_select_863 = signal_mux_271[15:0];
    assign signal_cat_201 = { signal_select_863,
                              signal_select_862 };
    assign signal_select_864 = signal_mux_270[31:8];
    assign signal_select_865 = signal_mux_270[7:0];
    assign signal_cat_202 = { signal_select_865,
                              signal_select_864 };
    assign signal_select_866 = signal_mux_269[31:4];
    assign signal_select_867 = signal_mux_269[3:0];
    assign signal_cat_203 = { signal_select_867,
                              signal_select_866 };
    assign signal_select_868 = signal_mux_268[31:2];
    assign signal_select_869 = signal_mux_268[1:0];
    assign signal_cat_204 = { signal_select_869,
                              signal_select_868 };
    assign signal_select_870 = sample[31:1];
    assign signal_select_871 = sample[0:0];
    assign signal_cat_205 = { signal_select_871,
                              signal_select_870 };
    assign signal_select_872 = signal_wire_42[0:0];
    assign signal_mux_268 = signal_select_872 ? signal_cat_205 : sample;
    assign signal_select_873 = signal_wire_42[1:1];
    assign signal_mux_269 = signal_select_873 ? signal_cat_204 : signal_mux_268;
    assign signal_select_874 = signal_wire_42[2:2];
    assign signal_mux_270 = signal_select_874 ? signal_cat_203 : signal_mux_269;
    assign signal_select_875 = signal_wire_42[3:3];
    assign signal_mux_271 = signal_select_875 ? signal_cat_202 : signal_mux_270;
    assign signal_wire_42 = config$in_base;
    assign signal_select_876 = signal_wire_42[4:4];
    assign signal_mux_272 = signal_select_876 ? signal_cat_201 : signal_mux_271;
    assign signal_select_877 = signal_mux_272[15:0];
    assign signal_and_176 = signal_select_877 & signal_not_59;
    assign signal_cat_206 = { signal_const_34,
                              signal_and_176 };
    assign d$mov_source$binary_variant = word[2:0];
    always @* begin
        case (d$mov_source$binary_variant)
        0:
            mov_value24 <= signal_cat_206;
        1:
            mov_value24 <= signal_cat_197;
        2:
            mov_value24 <= signal_cat_116;
        3:
            mov_value24 <= signal_const_20;
        4:
            mov_value24 <= signal_cat_115;
        5:
            mov_value24 <= signal_cat_114;
        6:
            mov_value24 <= now_0;
        default:
            mov_value24 <= capture_0;
        endcase
    end
    assign signal_select_878 = mov_value24[15:0];
    assign d$mov_op$binary_variant = word[4:3];
    always @* begin
        case (d$mov_op$binary_variant)
        0:
            mov_value <= signal_select_878;
        1:
            mov_value <= signal_not_45;
        default:
            mov_value <= signal_cat_113;
        endcase
    end
    assign signal_eq_101 = d$mov_dest$binary_variant == signal_const_13;
    assign signal_mux_273 = signal_eq_101 ? mov_value : osr_0;
    assign signal_select_879 = signal_mux_276[15:8];
    assign signal_cat_207 = { signal_const_34,
                              signal_select_879 };
    assign signal_select_880 = signal_mux_275[15:4];
    assign signal_cat_208 = { signal_const_35,
                              signal_select_880 };
    assign signal_select_881 = signal_mux_274[15:2];
    assign signal_cat_209 = { signal_const_5,
                              signal_select_881 };
    assign signal_select_882 = osr_before[15:1];
    assign signal_cat_210 = { signal_const_1,
                              signal_select_882 };
    assign signal_select_883 = d$shift_count[0:0];
    assign signal_mux_274 = signal_select_883 ? signal_cat_210 : osr_before;
    assign signal_select_884 = d$shift_count[1:1];
    assign signal_mux_275 = signal_select_884 ? signal_cat_209 : signal_mux_274;
    assign signal_select_885 = d$shift_count[2:2];
    assign signal_mux_276 = signal_select_885 ? signal_cat_208 : signal_mux_275;
    assign signal_select_886 = d$shift_count[3:3];
    assign signal_mux_277 = signal_select_886 ? signal_cat_207 : signal_mux_276;
    assign signal_select_887 = d$shift_count[4:4];
    assign signal_mux_278 = signal_select_887 ? signal_const : signal_mux_277;
    assign signal_select_888 = signal_mux_281[7:0];
    assign signal_cat_211 = { signal_select_888,
                              signal_const_34 };
    assign signal_select_889 = signal_mux_280[11:0];
    assign signal_cat_212 = { signal_select_889,
                              signal_const_35 };
    assign signal_select_890 = signal_mux_279[13:0];
    assign signal_cat_213 = { signal_select_890,
                              signal_const_5 };
    assign signal_select_891 = osr_before[14:0];
    assign signal_cat_214 = { signal_select_891,
                              signal_const_1 };
    assign signal_select_892 = d$shift_count[0:0];
    assign signal_mux_279 = signal_select_892 ? signal_cat_214 : osr_before;
    assign signal_select_893 = d$shift_count[1:1];
    assign signal_mux_280 = signal_select_893 ? signal_cat_213 : signal_mux_279;
    assign signal_select_894 = d$shift_count[2:2];
    assign signal_mux_281 = signal_select_894 ? signal_cat_212 : signal_mux_280;
    assign signal_select_895 = d$shift_count[3:3];
    assign signal_mux_282 = signal_select_895 ? signal_cat_211 : signal_mux_281;
    assign signal_select_896 = d$shift_count[4:4];
    assign signal_mux_283 = signal_select_896 ? signal_const : signal_mux_282;
    assign osr_shifted = signal_wire_49 ? signal_mux_278 : signal_mux_283;
    always @* begin
        case (d$opcode$binary_variant)
        0:
            osr_next <= osr_0;
        1:
            osr_next <= osr_0;
        2:
            osr_next <= osr_0;
        3:
            osr_next <= osr_shifted;
        4:
            osr_next <= signal_mux_273;
        5:
            osr_next <= osr_0;
        6:
            osr_next <= osr_0;
        default:
            osr_next <= signal_mux_143;
        endcase
    end
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            osr_reg <= signal_const;
        else
            if (go)
                osr_reg <= osr_next;
    end
    assign osr_0 = osr_reg;
    assign signal_wire_43 = flush;
    assign flush_0 = signal_wire_43 & halted_0;
    assign signal_not_60 = ~ signal_select_897;
    assign signal_and_177 = pulls & signal_not_60;
    assign signal_and_178 = is_opcode$3 & pull_ok;
    assign signal_or_27 = signal_and_178 | signal_and_177;
    assign signal_and_179 = op_go & signal_or_27;
    assign tx_pop = signal_and_179;
    assign signal_wire_44 = tx$value;
    assign signal_wire_45 = tx$valid;
    host_fifo
        tx
        ( .clock(signal_wire_60),
          .clear(signal_wire_59),
          .push$valid(signal_wire_45),
          .push$value(signal_wire_44),
          .pop(tx_pop),
          .flush(flush_0),
          .head(signal_inst_2[15:0]),
          .level(signal_inst_2[19:16]),
          .empty(signal_inst_2[20:20]),
          .full(signal_inst_2[21:21]) );
    assign signal_select_897 = signal_inst_2[20:20];
    assign signal_not_61 = ~ signal_select_897;
    assign signal_not_62 = ~ signal_wire_46;
    assign pull_fifo = pull_now & signal_not_62;
    assign pull_ok = pull_fifo & signal_not_61;
    assign signal_mux_284 = pull_ok ? signal_select_420 : osr_0;
    assign signal_eq_102 = signal_select_995 == signal_const_141;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            is_opcode$3 <= gnd;
        else
            if (ir_load)
                is_opcode$3 <= signal_eq_102;
    end
    assign signal_and_180 = op_go & is_opcode$3;
    assign pulls_data = signal_and_180 & pull_data_ok;
    assign signal_const_334 = 4'b1000;
    assign signal_eq_103 = d$sys_op$binary_variant == signal_const_334;
    assign signal_and_181 = is_opcode$7 & signal_eq_103;
    assign seeks = op_go & signal_and_181;
    assign signal_or_28 = seeks | pulls_data;
    assign signal_mux_285 = start_0 ? gnd : signal_or_28;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            data_moved_reg <= signal_const_1;
        else
            data_moved_reg <= signal_mux_285;
    end
    assign data_moved = data_moved_reg;
    assign signal_not_63 = ~ data_moved;
    assign signal_wire_46 = config$autopull_data;
    assign signal_wire_47 = config$pull_threshold;
    assign signal_const_336 = 4'b0100;
    assign signal_eq_104 = d$sys_op$binary_variant == signal_const_336;
    assign pulls = is_opcode$7 & signal_eq_104;
    assign signal_mux_286 = pulls ? osr_count_zero : osr_count_0;
    assign osr_count_zero = 5'b00000;
    assign d$mov_dest$binary_variant = word[7:5];
    assign signal_eq_105 = d$mov_dest$binary_variant == signal_const_13;
    assign signal_mux_287 = signal_eq_105 ? osr_count_zero : osr_count_0;
    assign signal_select_898 = signal_add_11[4:0];
    assign signal_cat_215 = { gnd,
                              d$shift_count };
    assign osr_count_before = pull_now ? signal_const_68 : osr_count_0;
    assign signal_cat_216 = { gnd,
                              osr_count_before };
    assign signal_add_11 = signal_cat_216 + signal_cat_215;
    assign signal_lt_16 = signal_const_225 < signal_add_11;
    assign osr_count_next = signal_lt_16 ? signal_const_84 : signal_select_898;
    always @* begin
        case (d$opcode$binary_variant)
        0:
            osr_count_next_value <= osr_count_0;
        1:
            osr_count_next_value <= osr_count_0;
        2:
            osr_count_next_value <= osr_count_0;
        3:
            osr_count_next_value <= osr_count_next;
        4:
            osr_count_next_value <= signal_mux_287;
        5:
            osr_count_next_value <= osr_count_0;
        6:
            osr_count_next_value <= osr_count_0;
        default:
            osr_count_next_value <= signal_mux_286;
        endcase
    end
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            osr_count_reg <= signal_const_84;
        else
            if (go)
                osr_count_reg <= osr_count_next_value;
    end
    assign osr_count_0 = osr_count_reg;
    assign signal_lt_17 = osr_count_0 < signal_wire_47;
    assign signal_not_64 = ~ signal_lt_17;
    assign signal_wire_48 = config$autopull;
    assign pull_now = signal_wire_48 & signal_not_64;
    assign pull_data = pull_now & signal_wire_46;
    assign pull_data_ok = pull_data & signal_not_63;
    assign osr_before = pull_data_ok ? signal_wire_24 : signal_mux_284;
    assign signal_select_899 = shift_back[0:0];
    assign signal_mux_288 = signal_select_899 ? signal_cat_112 : osr_before;
    assign signal_select_900 = shift_back[1:1];
    assign signal_mux_289 = signal_select_900 ? signal_cat_111 : signal_mux_288;
    assign signal_select_901 = shift_back[2:2];
    assign signal_mux_290 = signal_select_901 ? signal_cat_110 : signal_mux_289;
    assign signal_select_902 = shift_back[3:3];
    assign signal_mux_291 = signal_select_902 ? signal_cat_109 : signal_mux_290;
    assign shift_back = signal_const_84 - d$shift_count;
    assign signal_select_903 = shift_back[4:4];
    assign signal_mux_292 = signal_select_903 ? signal_const : signal_mux_291;
    assign signal_and_182 = signal_mux_292 & mask;
    assign signal_wire_49 = config$out_shift_right;
    assign osr_out_value = signal_wire_49 ? signal_and_128 : signal_and_182;
    assign signal_eq_106 = d$shift_count == signal_const_71;
    assign signal_const_344 = 4'b1001;
    assign signal_eq_107 = d$sys_op$binary_variant == signal_const_344;
    assign signal_and_183 = is_opcode$7 & signal_eq_107;
    assign signal_and_184 = op_go & signal_and_183;
    assign signal_mux_293 = signal_and_184 ? vdd : crc_sending_0;
    assign d$sys_op$binary_variant = word[3:0];
    assign signal_eq_108 = d$sys_op$binary_variant == signal_const_207;
    assign signal_eq_109 = signal_select_995 == signal_const_113;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            is_opcode$7 <= gnd;
        else
            if (ir_load)
                is_opcode$7 <= signal_eq_109;
    end
    assign signal_and_185 = is_opcode$7 & signal_eq_108;
    assign signal_and_186 = op_go & signal_and_185;
    assign signal_mux_294 = signal_and_186 ? gnd : signal_mux_293;
    assign signal_mux_295 = start_0 ? gnd : signal_mux_294;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            crc_sending_reg <= signal_const_1;
        else
            crc_sending_reg <= signal_mux_295;
    end
    assign crc_sending_0 = crc_sending_reg;
    assign signal_and_187 = crc_sending_0 & signal_eq_106;
    assign out_value = signal_and_187 ? signal_cat_108 : osr_out_value;
    assign signal_cat_217 = { signal_const,
                              out_value };
    assign signal_select_904 = signal_wire_50[0:0];
    assign signal_mux_296 = signal_select_904 ? signal_cat_107 : signal_cat_217;
    assign signal_select_905 = signal_wire_50[1:1];
    assign signal_mux_297 = signal_select_905 ? signal_cat_106 : signal_mux_296;
    assign signal_select_906 = signal_wire_50[2:2];
    assign signal_mux_298 = signal_select_906 ? signal_cat_105 : signal_mux_297;
    assign signal_select_907 = signal_wire_50[3:3];
    assign signal_mux_299 = signal_select_907 ? signal_cat_104 : signal_mux_298;
    assign signal_select_908 = signal_wire_50[4:4];
    assign signal_mux_300 = signal_select_908 ? signal_cat_103 : signal_mux_299;
    assign signal_and_188 = signal_mux_300 & signal_and_189;
    assign signal_select_909 = signal_mux_309[31:16];
    assign signal_select_910 = signal_mux_309[15:0];
    assign signal_cat_218 = { signal_select_910,
                              signal_select_909 };
    assign signal_select_911 = signal_mux_308[31:24];
    assign signal_select_912 = signal_mux_308[23:0];
    assign signal_cat_219 = { signal_select_912,
                              signal_select_911 };
    assign signal_select_913 = signal_mux_307[31:28];
    assign signal_select_914 = signal_mux_307[27:0];
    assign signal_cat_220 = { signal_select_914,
                              signal_select_913 };
    assign signal_select_915 = signal_mux_306[31:30];
    assign signal_select_916 = signal_mux_306[29:0];
    assign signal_cat_221 = { signal_select_916,
                              signal_select_915 };
    assign signal_select_917 = signal_cat_226[31:31];
    assign signal_select_918 = signal_cat_226[30:0];
    assign signal_cat_222 = { signal_select_918,
                              signal_select_917 };
    assign signal_select_919 = signal_mux_303[7:0];
    assign signal_cat_223 = { signal_select_919,
                              signal_const_34 };
    assign signal_select_920 = signal_mux_302[11:0];
    assign signal_cat_224 = { signal_select_920,
                              signal_const_35 };
    assign signal_select_921 = signal_mux_301[13:0];
    assign signal_cat_225 = { signal_select_921,
                              signal_const_5 };
    assign signal_select_922 = d$shift_count[0:0];
    assign signal_mux_301 = signal_select_922 ? signal_const_37 : signal_const_38;
    assign signal_select_923 = d$shift_count[1:1];
    assign signal_mux_302 = signal_select_923 ? signal_cat_225 : signal_mux_301;
    assign signal_select_924 = d$shift_count[2:2];
    assign signal_mux_303 = signal_select_924 ? signal_cat_224 : signal_mux_302;
    assign signal_select_925 = d$shift_count[3:3];
    assign signal_mux_304 = signal_select_925 ? signal_cat_223 : signal_mux_303;
    assign d$shift_count = word[4:0];
    assign signal_select_926 = d$shift_count[4:4];
    assign signal_mux_305 = signal_select_926 ? signal_const : signal_mux_304;
    assign signal_not_65 = ~ signal_mux_305;
    assign signal_cat_226 = { signal_const,
                              signal_not_65 };
    assign signal_select_927 = signal_wire_50[0:0];
    assign signal_mux_306 = signal_select_927 ? signal_cat_222 : signal_cat_226;
    assign signal_select_928 = signal_wire_50[1:1];
    assign signal_mux_307 = signal_select_928 ? signal_cat_221 : signal_mux_306;
    assign signal_select_929 = signal_wire_50[2:2];
    assign signal_mux_308 = signal_select_929 ? signal_cat_220 : signal_mux_307;
    assign signal_select_930 = signal_wire_50[3:3];
    assign signal_mux_309 = signal_select_930 ? signal_cat_219 : signal_mux_308;
    assign signal_wire_50 = config$out_base;
    assign signal_select_931 = signal_wire_50[4:4];
    assign signal_mux_310 = signal_select_931 ? signal_cat_218 : signal_mux_309;
    assign signal_and_189 = signal_mux_310 & signal_const_132;
    assign signal_not_66 = ~ signal_and_189;
    assign signal_and_190 = pin_dir_base & signal_not_66;
    assign signal_or_29 = signal_and_190 | signal_and_188;
    assign d$out_dest$binary_variant = word[7:5];
    assign signal_eq_110 = d$out_dest$binary_variant == signal_const_11;
    assign signal_mux_311 = signal_eq_110 ? signal_or_29 : pin_dir_base;
    assign signal_select_932 = signal_mux_315[31:16];
    assign signal_select_933 = signal_mux_315[15:0];
    assign signal_cat_227 = { signal_select_933,
                              signal_select_932 };
    assign signal_select_934 = signal_mux_314[31:24];
    assign signal_select_935 = signal_mux_314[23:0];
    assign signal_cat_228 = { signal_select_935,
                              signal_select_934 };
    assign signal_select_936 = signal_mux_313[31:28];
    assign signal_select_937 = signal_mux_313[27:0];
    assign signal_cat_229 = { signal_select_937,
                              signal_select_936 };
    assign signal_select_938 = signal_mux_312[31:30];
    assign signal_select_939 = signal_mux_312[29:0];
    assign signal_cat_230 = { signal_select_939,
                              signal_select_938 };
    assign signal_select_940 = signal_cat_234[31:31];
    assign signal_select_941 = signal_cat_234[30:0];
    assign signal_cat_231 = { signal_select_941,
                              signal_select_940 };
    assign signal_select_942 = signal_select_944[4:3];
    assign signal_select_943 = signal_select_944[4:3];
    assign signal_select_944 = word[12:8];
    assign signal_select_945 = signal_select_944[4:4];
    assign signal_cat_232 = { gnd,
                              signal_select_945 };
    always @* begin
        case (signal_wire_51)
        0:
            d$side_set <= signal_const_5;
        1:
            d$side_set <= signal_cat_232;
        2:
            d$side_set <= signal_select_943;
        default:
            d$side_set <= signal_select_942;
        endcase
    end
    assign signal_cat_233 = { signal_const_51,
                              d$side_set };
    assign signal_cat_234 = { signal_const,
                              signal_cat_233 };
    assign signal_select_946 = signal_wire_52[0:0];
    assign signal_mux_312 = signal_select_946 ? signal_cat_231 : signal_cat_234;
    assign signal_select_947 = signal_wire_52[1:1];
    assign signal_mux_313 = signal_select_947 ? signal_cat_230 : signal_mux_312;
    assign signal_select_948 = signal_wire_52[2:2];
    assign signal_mux_314 = signal_select_948 ? signal_cat_229 : signal_mux_313;
    assign signal_select_949 = signal_wire_52[3:3];
    assign signal_mux_315 = signal_select_949 ? signal_cat_228 : signal_mux_314;
    assign signal_select_950 = signal_wire_52[4:4];
    assign signal_mux_316 = signal_select_950 ? signal_cat_227 : signal_mux_315;
    assign signal_and_191 = signal_mux_316 & signal_and_192;
    assign signal_select_951 = signal_mux_325[31:16];
    assign signal_select_952 = signal_mux_325[15:0];
    assign signal_cat_235 = { signal_select_952,
                              signal_select_951 };
    assign signal_select_953 = signal_mux_324[31:24];
    assign signal_select_954 = signal_mux_324[23:0];
    assign signal_cat_236 = { signal_select_954,
                              signal_select_953 };
    assign signal_select_955 = signal_mux_323[31:28];
    assign signal_select_956 = signal_mux_323[27:0];
    assign signal_cat_237 = { signal_select_956,
                              signal_select_955 };
    assign signal_select_957 = signal_mux_322[31:30];
    assign signal_select_958 = signal_mux_322[29:0];
    assign signal_cat_238 = { signal_select_958,
                              signal_select_957 };
    assign signal_select_959 = signal_cat_244[31:31];
    assign signal_select_960 = signal_cat_244[30:0];
    assign signal_cat_239 = { signal_select_960,
                              signal_select_959 };
    assign signal_select_961 = signal_mux_319[7:0];
    assign signal_cat_240 = { signal_select_961,
                              signal_const_34 };
    assign signal_select_962 = signal_mux_318[11:0];
    assign signal_cat_241 = { signal_select_962,
                              signal_const_35 };
    assign signal_select_963 = signal_mux_317[13:0];
    assign signal_cat_242 = { signal_select_963,
                              signal_const_5 };
    assign signal_select_964 = signal_cat_243[0:0];
    assign signal_mux_317 = signal_select_964 ? signal_const_37 : signal_const_38;
    assign signal_select_965 = signal_cat_243[1:1];
    assign signal_mux_318 = signal_select_965 ? signal_cat_242 : signal_mux_317;
    assign signal_select_966 = signal_cat_243[2:2];
    assign signal_mux_319 = signal_select_966 ? signal_cat_241 : signal_mux_318;
    assign signal_select_967 = signal_cat_243[3:3];
    assign signal_mux_320 = signal_select_967 ? signal_cat_240 : signal_mux_319;
    assign signal_wire_51 = config$side_set_count;
    assign signal_cat_243 = { signal_const_40,
                              signal_wire_51 };
    assign signal_select_968 = signal_cat_243[4:4];
    assign signal_mux_321 = signal_select_968 ? signal_const : signal_mux_320;
    assign signal_not_67 = ~ signal_mux_321;
    assign signal_cat_244 = { signal_const,
                              signal_not_67 };
    assign signal_select_969 = signal_wire_52[0:0];
    assign signal_mux_322 = signal_select_969 ? signal_cat_239 : signal_cat_244;
    assign signal_select_970 = signal_wire_52[1:1];
    assign signal_mux_323 = signal_select_970 ? signal_cat_238 : signal_mux_322;
    assign signal_select_971 = signal_wire_52[2:2];
    assign signal_mux_324 = signal_select_971 ? signal_cat_237 : signal_mux_323;
    assign signal_select_972 = signal_wire_52[3:3];
    assign signal_mux_325 = signal_select_972 ? signal_cat_236 : signal_mux_324;
    assign signal_wire_52 = config$side_set_base;
    assign signal_select_973 = signal_wire_52[4:4];
    assign signal_mux_326 = signal_select_973 ? signal_cat_235 : signal_mux_325;
    assign signal_and_192 = signal_mux_326 & signal_const_132;
    assign signal_not_68 = ~ signal_and_192;
    assign signal_and_193 = pin_dir_0 & signal_not_68;
    assign pin_dir_side = signal_and_193 | signal_and_191;
    assign signal_wire_53 = config$side_set_pindirs;
    assign pin_dir_base = signal_wire_53 ? pin_dir_side : pin_dir_0;
    assign d$opcode$binary_variant = word[15:13];
    always @* begin
        case (d$opcode$binary_variant)
        0:
            pin_dir_next <= pin_dir_base;
        1:
            pin_dir_next <= pin_dir_base;
        2:
            pin_dir_next <= pin_dir_base;
        3:
            pin_dir_next <= signal_mux_311;
        4:
            pin_dir_next <= signal_mux_142;
        5:
            pin_dir_next <= signal_mux_126;
        6:
            pin_dir_next <= pin_dir_base;
        default:
            pin_dir_next <= pin_dir_base;
        endcase
    end
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            pin_dir_reg <= signal_const_29;
        else
            if (op_go)
                pin_dir_reg <= pin_dir_next;
    end
    assign pin_dir_0 = pin_dir_reg;
    assign signal_select_974 = pin_dir_0[19:19];
    assign signal_mux_327 = signal_select_974 ? signal_select_328 : signal_select_329;
    assign signal_select_975 = signal_wire_54[20:20];
    assign signal_select_976 = pin_out_0[20:20];
    assign signal_or_30 = signal_select_976 | signal_select_975;
    assign signal_select_977 = signal_wire_54[21:21];
    assign signal_select_978 = pin_out_0[21:21];
    assign signal_or_31 = signal_select_978 | signal_select_977;
    assign signal_select_979 = signal_wire_54[22:22];
    assign signal_select_980 = pin_out_0[22:22];
    assign signal_or_32 = signal_select_980 | signal_select_979;
    assign signal_select_981 = signal_wire_54[23:23];
    assign signal_select_982 = pin_out_0[23:23];
    assign signal_or_33 = signal_select_982 | signal_select_981;
    assign signal_select_983 = signal_wire_54[24:24];
    assign signal_select_984 = pin_out_0[24:24];
    assign signal_or_34 = signal_select_984 | signal_select_983;
    assign signal_select_985 = signal_wire_54[25:25];
    assign signal_select_986 = pin_out_0[25:25];
    assign signal_or_35 = signal_select_986 | signal_select_985;
    assign signal_select_987 = signal_wire_54[26:26];
    assign signal_select_988 = pin_out_0[26:26];
    assign signal_or_36 = signal_select_988 | signal_select_987;
    assign signal_select_989 = signal_wire_54[27:27];
    assign signal_select_990 = pin_out_0[27:27];
    assign signal_or_37 = signal_select_990 | signal_select_989;
    assign signal_select_991 = signal_wire_54[28:28];
    assign signal_select_992 = signal_wire_54[29:29];
    assign signal_select_993 = signal_wire_54[30:30];
    assign signal_wire_54 = inputs;
    assign signal_select_994 = signal_wire_54[31:31];
    assign sample = { signal_select_994,
                      signal_select_993,
                      signal_select_992,
                      signal_select_991,
                      signal_or_37,
                      signal_or_36,
                      signal_or_35,
                      signal_or_34,
                      signal_or_33,
                      signal_or_32,
                      signal_or_31,
                      signal_or_30,
                      signal_mux_327,
                      signal_mux_110,
                      signal_mux_109,
                      signal_mux_108,
                      signal_mux_107,
                      signal_mux_106,
                      signal_mux_105,
                      signal_mux_104,
                      signal_select_306,
                      signal_select_305,
                      signal_select_304,
                      signal_select_303,
                      signal_select_302,
                      signal_select_301,
                      signal_select_300,
                      signal_select_299,
                      signal_select_298,
                      signal_select_297,
                      signal_select_296,
                      signal_select_295 };
    assign signal_and_194 = sample & wait_select_0;
    assign signal_eq_111 = signal_and_194 == signal_const_29;
    assign wait_pin_cur = ~ signal_eq_111;
    assign signal_eq_112 = wait_pin_cur == d$wait_polarity;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            word <= signal_const;
        else
            if (ir_load)
                word <= signal_wire_57;
    end
    assign d$wait_source$binary_variant = word[6:5];
    always @* begin
        case (d$wait_source$binary_variant)
        0:
            wait_ready <= signal_eq_112;
        1:
            wait_ready <= signal_and_61;
        2:
            wait_ready <= deadline_ready;
        default:
            wait_ready <= signal_mux_94;
        endcase
    end
    assign signal_not_69 = ~ wait_ready;
    assign gnd = 1'b0;
    assign signal_eq_113 = signal_select_995 == signal_const_308;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            is_opcode$1 <= gnd;
        else
            if (ir_load)
                is_opcode$1 <= signal_eq_113;
    end
    assign wait_holds = is_opcode$1 & signal_not_69;
    assign signal_not_70 = ~ wait_holds;
    assign advance = op_go & signal_not_70;
    assign signal_or_38 = advance | refill;
    assign ir_load = signal_or_38;
    assign signal_eq_114 = signal_select_995 == signal_const_40;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            is_opcode$0 <= vdd;
        else
            if (ir_load)
                is_opcode$0 <= signal_eq_114;
    end
    assign jmp_go = go & is_opcode$0;
    assign signal_mux_328 = jmp_go ? jmp_target_or_next : pc_after_next;
    assign signal_mux_329 = starting ? signal_const_26 : signal_mux_328;
    assign fetch_addr = signal_mux_329;
    assign signal_or_39 = signal_wire_61 | start_0;
    assign signal_not_71 = ~ signal_or_39;
    assign free_0 = halted_0 & signal_not_71;
    assign signal_wire_55 = program_read$valid;
    assign program_read = signal_wire_55 & free_0;
    assign signal_mux_330 = program_read ? signal_wire_8 : fetch_addr;
    assign signal_mux_331 = program_write ? signal_wire_7 : signal_mux_330;
    assign signal_wire_56 = program_write$valid;
    assign program_write = signal_wire_56 & halted_0;
    assign vdd = 1'b1;
    sram_macro
        sram_macro
        ( .clock(signal_wire_60),
          .men(vdd),
          .wen(program_write),
          .ren(vdd),
          .addr(signal_mux_331),
          .din(signal_wire_6),
          .bm(signal_const_38),
          .dout(signal_inst_3[15:0]) );
    assign signal_wire_57 = signal_inst_3;
    assign signal_select_995 = signal_wire_57[15:13];
    always @* begin
        case (signal_select_995)
        0:
            signal_mux_332 <= signal_lt_11;
        1:
            signal_mux_332 <= signal_mux_80;
        2:
            signal_mux_332 <= signal_and_52;
        3:
            signal_mux_332 <= signal_and_52;
        4:
            signal_mux_332 <= signal_lt_6;
        5:
            signal_mux_332 <= signal_lt_5;
        6:
            signal_mux_332 <= signal_and_51;
        default:
            signal_mux_332 <= signal_and_50;
        endcase
    end
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            decode_ok_0 <= vdd;
        else
            if (ir_load)
                decode_ok_0 <= signal_mux_332;
    end
    assign signal_not_72 = ~ decode_ok_0;
    assign signal_and_195 = issue & signal_not_72;
    assign signal_mux_333 = signal_and_195 ? vdd : signal_mux_79;
    assign signal_wire_58 = stop;
    assign signal_mux_334 = signal_wire_58 ? vdd : signal_mux_333;
    assign signal_wire_59 = clear;
    assign signal_wire_60 = clock;
    assign signal_wire_61 = start;
    assign starting = signal_wire_61 & halted_0;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            start_0 <= signal_const_1;
        else
            start_0 <= starting;
    end
    assign halted_next = start_0 ? gnd : signal_mux_334;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            halted_reg <= vdd;
        else
            halted_reg <= halted_next;
    end
    assign halted_0 = halted_reg;
    assign signal_not_73 = ~ halted_0;
    assign signal_and_196 = signal_not_73 & signal_eq_22;
    assign issue = signal_and_196 & signal_not_16;
    assign go = issue & decode_ok_0;
    assign op_go = go & signal_not_15;
    assign signal_mux_335 = op_go ? pin_out_next : pin_out_flipped;
    always @(posedge signal_wire_60) begin
        if (signal_wire_59)
            pin_out_reg <= signal_const_29;
        else
            if (signal_or_13)
                pin_out_reg <= signal_mux_335;
    end
    assign pin_out_0 = pin_out_reg;
    assign d$alu_imm = d$alu_reg$binary_variant;
    assign d$in_source$binary_variant = d$out_dest$binary_variant;
    assign pin_out = pin_out_0;
    assign pin_dir = pin_dir_0;
    assign pc = pc_0;
    assign data_ptr = data_ptr_0;
    assign data_addr = data_ptr_next;
    assign x = x_0;
    assign y = y_0;
    assign p = p_0;
    assign t = t_0;
    assign t_fraction = t_fraction_0;
    assign osr = osr_0;
    assign osr_count = osr_count_0;
    assign isr = isr_0;
    assign isr_count = isr_count_0;
    assign now = now_0;
    assign stall = stall_0;
    assign halted = halted_0;
    assign free = free_0;
    assign irq = irq_0;
    assign fault$underflow = fault$underflow_0;
    assign fault$overflow = fault$overflow_0;
    assign fault$missed_deadline = fault$missed_deadline_0;
    assign fault$decode = fault$decode_0;
    assign fault$assumption = fault$assumption_0;
    assign faulted = faulted_0;
    assign capture = capture_0;
    assign capture_armed = capture_armed_0;
    assign tx_level = signal_select_6;
    assign rx_level = signal_select_5;
    assign rx_head = rx_head_0;
    assign instruction = word;
    assign program_word = signal_wire_57;
    assign decode_ok = decode_ok_0;
    assign opcode_onehot = signal_cat;
    assign wait_select = wait_select_0;
    assign crc = crc_0;
    assign crc_sending = crc_sending_0;
    assign stuff_run = stuff_run_0;
    assign flip_pending = flip_pending_0;
    assign flip_bit = flip_bit_0;
    assign push$valid = signal_and;
    assign push$value = push_value;
    assign line_tx = line_tx_0;
    assign line_rx = line_rx_0;
    assign line_flag = line_flag_0;
    assign line_last = line_last_0;
    assign line_stuff$sent = signal_select_816;
    assign line_stuff$owed = signal_select_196;
    assign line_stuff$held = signal_select_2;
    assign line_stuff$count = signal_select_1;
    assign line_stuff$draining = signal_select;

endmodule
module load_checker (
    clock,
    clear,
    check,
    abort,
    written$valid,
    written$value,
    config$side_set_count,
    config$capture_pin,
    config$capture_rising,
    config$wrap_bottom,
    config$wrap_top,
    config$period_fraction,
    setup$base,
    setup$loaded$valid,
    setup$loaded$value,
    setup$floor,
    setup$single_edge,
    program_word,
    data_word,
    config$autopull,
    config$autopull_data,
    config$autopush,
    config$crc_complement,
    config$crc_init,
    config$crc_init_high,
    config$crc_poly,
    config$crc_poly_high,
    config$crc_reflect,
    config$crc_width,
    config$in_base,
    config$in_count,
    config$in_shift_right,
    config$jmp_pin,
    config$line_code,
    config$manchester,
    config$out_base,
    config$out_count,
    config$out_shift_right,
    config$pull_threshold,
    config$push_threshold,
    config$route,
    config$set_base,
    config$set_count,
    config$side_set_base,
    config$side_set_pindirs,
    config$stuff_level,
    config$stuff_threshold,
    program_read$valid,
    program_read$value,
    data_read$valid,
    data_read$value,
    busy,
    finished,
    accepted,
    reject_pc,
    reason
);

    input clock;
    input clear;
    input check;
    input abort;
    input written$valid;
    input [8:0] written$value;
    input [1:0] config$side_set_count;
    input [4:0] config$capture_pin;
    input config$capture_rising;
    input [8:0] config$wrap_bottom;
    input [8:0] config$wrap_top;
    input [15:0] config$period_fraction;
    input [8:0] setup$base;
    input setup$loaded$valid;
    input [15:0] setup$loaded$value;
    input setup$floor;
    input setup$single_edge;
    input [15:0] program_word;
    input [15:0] data_word;
    input config$autopull;
    input config$autopull_data;
    input config$autopush;
    input config$crc_complement;
    input [15:0] config$crc_init;
    input [15:0] config$crc_init_high;
    input [15:0] config$crc_poly;
    input [15:0] config$crc_poly_high;
    input config$crc_reflect;
    input [5:0] config$crc_width;
    input [4:0] config$in_base;
    input [4:0] config$in_count;
    input config$in_shift_right;
    input [4:0] config$jmp_pin;
    input config$line_code;
    input config$manchester;
    input [4:0] config$out_base;
    input [4:0] config$out_count;
    input config$out_shift_right;
    input [4:0] config$pull_threshold;
    input [4:0] config$push_threshold;
    input config$route;
    input [4:0] config$set_base;
    input [2:0] config$set_count;
    input [4:0] config$side_set_base;
    input config$side_set_pindirs;
    input config$stuff_level;
    input [4:0] config$stuff_threshold;
    output program_read$valid;
    output [8:0] program_read$value;
    output data_read$valid;
    output [8:0] data_read$value;
    output busy;
    output finished;
    output accepted;
    output [9:0] reject_pc;
    output [4:0] reason;

    wire [4:0] signal_const;
    wire [4:0] signal_const_2;
    wire [4:0] signal_const_3;
    wire [4:0] signal_mux;
    wire [4:0] signal_const_5;
    wire [4:0] signal_mux_1;
    wire [4:0] signal_const_6;
    wire [4:0] signal_mux_2;
    wire [4:0] signal_const_7;
    wire [4:0] signal_const_8;
    wire [4:0] signal_mux_3;
    wire [4:0] signal_const_9;
    wire [4:0] signal_const_10;
    wire [4:0] signal_mux_4;
    wire [4:0] signal_mux_5;
    wire [4:0] signal_mux_6;
    wire [4:0] signal_const_11;
    wire [4:0] signal_const_12;
    wire [4:0] signal_mux_7;
    wire [4:0] signal_const_13;
    wire [4:0] signal_const_14;
    wire [4:0] signal_mux_8;
    wire [4:0] signal_mux_9;
    wire [4:0] signal_const_15;
    wire [4:0] signal_const_16;
    wire [4:0] signal_mux_10;
    wire [4:0] signal_const_17;
    wire [4:0] signal_mux_11;
    wire [4:0] signal_mux_12;
    wire [4:0] signal_mux_13;
    wire [4:0] signal_const_18;
    wire [4:0] signal_mux_14;
    wire signal_not;
    wire signal_not_1;
    wire signal_not_2;
    wire signal_or;
    wire signal_not_3;
    wire signal_not_4;
    wire signal_or_1;
    wire signal_or_2;
    wire signal_or_3;
    wire signal_not_5;
    wire signal_not_6;
    wire signal_or_4;
    wire signal_not_7;
    wire signal_not_8;
    wire signal_or_5;
    wire signal_or_6;
    wire signal_not_9;
    wire signal_not_10;
    wire signal_or_7;
    wire signal_or_8;
    wire signal_or_9;
    wire [4:0] next_reason;
    wire [4:0] signal_const_21;
    wire [4:0] signal_mux_15;
    wire [4:0] signal_mux_16;
    wire [4:0] signal_const_23;
    wire [4:0] signal_const_24;
    wire [4:0] signal_mux_17;
    wire [4:0] signal_const_25;
    wire [4:0] signal_const_26;
    wire [4:0] signal_mux_18;
    wire [4:0] signal_mux_19;
    wire [4:0] signal_const_27;
    wire [4:0] signal_const_28;
    wire [4:0] signal_mux_20;
    wire [4:0] signal_mux_21;
    wire [4:0] signal_mux_22;
    wire [4:0] signal_mux_23;
    wire signal_not_11;
    wire signal_not_12;
    wire signal_not_13;
    wire signal_or_10;
    wire signal_or_11;
    wire signal_not_14;
    wire signal_not_15;
    wire signal_or_12;
    wire signal_not_16;
    wire signal_not_17;
    wire signal_or_13;
    wire signal_or_14;
    wire signal_or_15;
    wire signal_not_18;
    wire signal_not_19;
    wire signal_or_16;
    wire signal_not_20;
    wire signal_or_17;
    wire signal_or_18;
    wire [4:0] target_reason;
    wire [4:0] signal_mux_24;
    wire [4:0] signal_mux_25;
    wire [4:0] signal_const_31;
    wire [4:0] signal_mux_26;
    wire [4:0] signal_mux_27;
    wire [4:0] signal_mux_28;
    wire [4:0] signal_mux_29;
    reg [4:0] signal_cases;
    wire [4:0] signal_mux_30;
    wire [4:0] signal_wire;
    reg [4:0] reason_0;
    wire [9:0] signal_const_33;
    wire [9:0] signal_cat;
    wire [9:0] signal_const_35;
    wire [9:0] signal_mux_31;
    wire [9:0] signal_cat_1;
    wire [9:0] signal_cat_2;
    wire [9:0] signal_mux_32;
    wire [9:0] signal_mux_33;
    wire [9:0] signal_cat_3;
    wire [9:0] signal_mux_34;
    wire [9:0] signal_mux_35;
    wire [9:0] signal_mux_36;
    wire [9:0] signal_mux_37;
    reg [9:0] signal_cases_1;
    wire [9:0] signal_mux_38;
    wire [9:0] signal_wire_1;
    reg [9:0] reject_pc_0;
    wire signal_const_37;
    wire signal_mux_39;
    wire signal_mux_40;
    wire signal_mux_41;
    wire signal_mux_42;
    wire signal_mux_43;
    wire signal_mux_44;
    wire signal_mux_45;
    reg signal_cases_2;
    wire signal_mux_46;
    wire signal_wire_2;
    reg accepted_0;
    wire signal_mux_47;
    wire signal_mux_48;
    wire signal_mux_49;
    wire signal_mux_50;
    wire signal_mux_51;
    wire signal_mux_52;
    reg signal_cases_3;
    wire signal_mux_53;
    wire signal_wire_3;
    reg finished_0;
    wire signal_eq;
    wire signal_not_21;
    wire [3:0] signal_const_41;
    wire signal_eq_1;
    wire [3:0] signal_mux_54;
    wire [3:0] signal_mux_55;
    wire [3:0] signal_mux_56;
    wire [3:0] signal_mux_57;
    wire [3:0] signal_mux_58;
    wire [3:0] signal_mux_59;
    wire [3:0] signal_mux_60;
    wire [3:0] signal_mux_61;
    wire [3:0] signal_mux_62;
    reg [3:0] signal_cases_4;
    wire [3:0] signal_mux_63;
    wire [3:0] signal_const_43;
    wire [3:0] signal_mux_64;
    wire [3:0] signal_const_431;
    reg [3:0] signal_cases_5;
    wire [3:0] signal_mux_65;
    wire [3:0] signal_mux_66;
    wire [3:0] signal_mux_67;
    wire [3:0] signal_const_398;
    wire [3:0] signal_mux_68;
    wire [3:0] signal_mux_69;
    wire [3:0] signal_mux_70;
    wire [3:0] signal_mux_71;
    wire [3:0] signal_mux_72;
    wire [3:0] signal_const_457;
    wire [3:0] signal_const_429;
    wire [3:0] signal_mux_73;
    wire [3:0] signal_mux_74;
    wire [3:0] signal_mux_75;
    wire [3:0] signal_const_455;
    wire [3:0] signal_mux_76;
    wire [3:0] signal_const_440;
    wire [3:0] signal_mux_77;
    wire signal_lt;
    wire signal_not_22;
    wire [3:0] signal_mux_78;
    wire [3:0] signal_mux_79;
    wire [3:0] signal_const_453;
    wire [3:0] signal_mux_80;
    wire [3:0] signal_const_459;
    wire [3:0] signal_mux_81;
    wire [3:0] signal_mux_82;
    wire [3:0] signal_mux_83;
    wire [3:0] signal_const_460;
    wire [3:0] signal_mux_84;
    reg [3:0] signal_cases_6;
    wire signal_eq_2;
    wire signal_not_23;
    wire [9:0] signal_const_47;
    wire [8:0] signal_const_48;
    wire [6:0] signal_const_50;
    wire [8:0] signal_cat_4;
    wire [7:0] signal_select;
    wire [8:0] signal_cat_5;
    wire [6:0] signal_const_52;
    wire [6:0] signal_sub;
    wire [1:0] signal_const_53;
    wire [8:0] signal_cat_6;
    wire [8:0] signal_add;
    wire [8:0] signal_add_1;
    wire [6:0] signal_sub_1;
    wire [8:0] signal_cat_7;
    wire [7:0] signal_select_1;
    wire [8:0] signal_cat_8;
    wire [7:0] signal_select_2;
    wire [8:0] signal_cat_9;
    wire [7:0] signal_const_58;
    wire [7:0] signal_select_3;
    wire [7:0] signal_mux_85;
    wire [7:0] signal_mux_86;
    wire [7:0] signal_mux_87;
    reg [7:0] signal_cases_7;
    wire [7:0] signal_wire_4;
    reg [7:0] wide_count;
    wire [8:0] signal_cat_10;
    wire [8:0] signal_add_2;
    wire [7:0] signal_select_4;
    wire [8:0] signal_cat_11;
    wire [8:0] signal_cat_12;
    wire [8:0] signal_add_3;
    wire [8:0] wide_at;
    wire [8:0] narrow_at;
    wire [8:0] signal_add_4;
    wire [8:0] signal_mux_88;
    wire [8:0] interval_at;
    wire [8:0] signal_mux_89;
    wire [8:0] signal_mux_90;
    wire [8:0] signal_cat_13;
    wire [7:0] signal_select_5;
    wire [8:0] signal_cat_14;
    wire [7:0] signal_mux_91;
    wire [7:0] signal_mux_92;
    wire [7:0] signal_mux_93;
    wire [7:0] signal_mux_94;
    wire [7:0] signal_mux_95;
    wire [7:0] signal_mux_96;
    wire [7:0] signal_mux_97;
    wire [7:0] signal_mux_98;
    wire [7:0] signal_mux_99;
    reg [7:0] signal_cases_8;
    wire [7:0] signal_wire_5;
    reg [7:0] sel;
    wire [8:0] signal_cat_15;
    wire [8:0] signal_add_5;
    wire [8:0] signal_add_6;
    wire [8:0] signal_add_7;
    wire [7:0] signal_select_6;
    wire [8:0] signal_cat_16;
    wire [8:0] signal_cat_17;
    wire [8:0] signal_add_8;
    wire [8:0] signal_add_9;
    wire [8:0] signal_mux_100;
    wire [8:0] signal_cat_18;
    wire [7:0] signal_select_7;
    wire [8:0] signal_cat_19;
    wire [8:0] signal_cat_20;
    wire [8:0] signal_add_10;
    wire [8:0] signal_const_70;
    wire [8:0] entries_at;
    wire [8:0] signal_add_11;
    wire [8:0] signal_add_12;
    wire [8:0] signal_mux_101;
    wire [8:0] signal_cat_21;
    wire [8:0] signal_add_13;
    reg [8:0] signal_cases_9;
    wire [8:0] data_addr;
    reg [8:0] read_at;
    wire [8:0] signal_sub_2;
    wire [9:0] signal_cat_22;
    wire [9:0] reach;
    wire signal_lt_1;
    wire signal_mux_102;
    wire signal_mux_103;
    wire signal_mux_104;
    wire [7:0] signal_mux_105;
    wire [7:0] signal_mux_106;
    wire [7:0] signal_mux_107;
    reg [7:0] signal_cases_10;
    wire [7:0] signal_mux_108;
    wire [7:0] signal_cat_23;
    wire [7:0] signal_add_14;
    reg [7:0] signal_cases_11;
    wire [2:0] signal_const_78;
    wire [2:0] signal_const_79;
    wire [2:0] signal_mux_109;
    wire [2:0] signal_mux_110;
    wire [2:0] signal_const_82;
    wire [2:0] signal_add_15;
    wire [2:0] signal_add_16;
    wire [2:0] signal_mux_111;
    wire [2:0] signal_mux_112;
    wire [2:0] signal_mux_113;
    wire [2:0] signal_add_17;
    wire [2:0] signal_mux_114;
    wire [2:0] signal_mux_115;
    wire [2:0] signal_mux_116;
    wire [2:0] signal_mux_117;
    wire [2:0] signal_mux_118;
    wire [7:0] signal_mux_119;
    wire [7:0] signal_mux_120;
    wire [7:0] signal_const_90;
    wire signal_eq_3;
    wire [7:0] signal_mux_121;
    wire [7:0] signal_mux_122;
    wire [7:0] signal_mux_123;
    wire [7:0] signal_mux_124;
    wire [7:0] signal_mux_125;
    wire [7:0] signal_mux_126;
    wire [7:0] signal_select_8;
    wire signal_eq_4;
    wire [7:0] signal_mux_127;
    wire [7:0] signal_mux_128;
    wire [7:0] signal_mux_129;
    reg [7:0] signal_cases_12;
    wire [7:0] signal_wire_6;
    reg [7:0] count;
    wire [7:0] signal_mux_130;
    wire [7:0] signal_mux_131;
    wire [7:0] signal_mux_132;
    reg [7:0] signal_cases_13;
    wire [7:0] signal_wire_7;
    reg [7:0] hi;
    wire [8:0] signal_cat_24;
    wire [8:0] signal_cat_25;
    wire [8:0] signal_add_18;
    wire [7:0] signal_select_9;
    wire [8:0] signal_cat_26;
    wire [7:0] mid;
    wire [7:0] signal_add_19;
    wire signal_lt_2;
    wire [7:0] signal_mux_133;
    wire [7:0] signal_mux_134;
    wire [7:0] signal_mux_135;
    wire [7:0] signal_mux_136;
    wire signal_eq_5;
    wire [7:0] signal_mux_137;
    wire [15:0] signal_const_103;
    wire [15:0] signal_wire_8;
    wire [1:0] signal_const_104;
    wire [1:0] signal_mux_138;
    wire [1:0] signal_mux_139;
    wire [1:0] signal_mux_140;
    wire [1:0] signal_mux_141;
    wire [1:0] signal_mux_142;
    wire [1:0] signal_mux_143;
    wire [1:0] signal_mux_144;
    reg [1:0] signal_cases_14;
    wire [1:0] signal_mux_145;
    wire [1:0] signal_mux_146;
    reg [1:0] signal_cases_15;
    wire [1:0] signal_add_20;
    wire [1:0] signal_mux_147;
    wire [1:0] signal_mux_148;
    wire [1:0] signal_mux_149;
    wire [1:0] signal_mux_150;
    wire [1:0] signal_add_21;
    wire [1:0] signal_mux_151;
    wire [1:0] signal_mux_152;
    wire [8:0] signal_wire_9;
    wire [8:0] signal_const_119;
    wire [8:0] signal_add_22;
    wire [8:0] signal_wire_10;
    wire [8:0] signal_mux_153;
    wire [8:0] signal_mux_154;
    wire [8:0] signal_mux_155;
    wire [8:0] signal_mux_156;
    wire [8:0] signal_mux_157;
    reg [8:0] signal_cases_16;
    wire [2:0] signal_const_122;
    wire signal_eq_6;
    wire [8:0] signal_mux_158;
    wire [8:0] signal_select_10;
    wire [8:0] signal_const_123;
    wire signal_eq_7;
    wire [8:0] signal_mux_159;
    wire [2:0] signal_mux_160;
    wire [2:0] signal_mux_161;
    reg signal_cases_17;
    wire signal_mux_162;
    wire signal_mux_163;
    reg signal_cases_18;
    wire signal_wire_11;
    reg failed_next$edge_b;
    wire signal_not_24;
    reg signal_cases_19;
    wire signal_mux_164;
    wire signal_mux_165;
    reg signal_cases_20;
    wire signal_wire_12;
    reg failed_next$edge_a;
    wire signal_not_25;
    wire signal_not_26;
    reg signal_cases_21;
    wire signal_mux_166;
    wire signal_mux_167;
    reg signal_cases_22;
    wire signal_wire_13;
    reg failed_next$awaiting;
    wire signal_not_27;
    wire signal_not_28;
    reg signal_cases_23;
    wire signal_mux_168;
    wire signal_mux_169;
    reg signal_cases_24;
    wire signal_wire_14;
    reg failed_next$captured;
    wire signal_not_29;
    wire signal_not_30;
    reg signal_cases_25;
    wire signal_mux_170;
    wire signal_mux_171;
    reg signal_cases_26;
    wire signal_wire_15;
    reg failed_next$arm;
    wire signal_not_31;
    wire signal_not_32;
    reg signal_cases_27;
    wire signal_mux_172;
    wire signal_mux_173;
    reg signal_cases_28;
    wire signal_wire_16;
    reg failed_next$y;
    wire signal_not_33;
    wire signal_not_34;
    reg signal_cases_29;
    wire signal_mux_174;
    wire signal_mux_175;
    reg signal_cases_30;
    wire signal_wire_17;
    reg failed_next$x;
    wire signal_not_35;
    wire signal_not_36;
    reg signal_cases_31;
    wire signal_mux_176;
    wire signal_mux_177;
    reg signal_cases_32;
    wire signal_wire_18;
    reg failed_next$period;
    wire signal_not_37;
    reg signal_cases_33;
    wire signal_mux_178;
    wire signal_mux_179;
    reg signal_cases_34;
    wire signal_wire_19;
    reg failed_next$offset;
    wire signal_not_38;
    wire signal_not_39;
    reg signal_cases_35;
    wire signal_mux_180;
    wire signal_mux_181;
    reg signal_cases_36;
    wire signal_wire_20;
    reg failed_next$phase;
    wire signal_not_40;
    wire [22:0] signal_select_11;
    wire signal_select_12;
    wire signal_not_41;
    wire [23:0] signal_cat_27;
    wire [23:0] signal_const_144;
    wire signal_lt_3;
    wire signal_not_42;
    wire signal_not_43;
    wire signal_eq_8;
    wire [2:0] signal_const_147;
    wire signal_eq_9;
    wire signal_and;
    wire [3:0] signal_select_13;
    wire signal_lt_4;
    wire [3:0] signal_select_14;
    wire signal_eq_10;
    wire signal_and_1;
    wire signal_lt_5;
    wire signal_not_44;
    wire signal_or_19;
    wire [1:0] signal_const_151;
    wire signal_lt_6;
    wire signal_and_2;
    wire signal_lt_7;
    wire signal_lt_8;
    wire signal_lt_9;
    wire signal_not_45;
    wire [4:0] signal_select_15;
    wire signal_lt_10;
    wire signal_not_46;
    wire signal_and_3;
    wire signal_eq_11;
    wire signal_eq_12;
    wire [5:0] signal_const_158;
    wire [5:0] signal_cat_28;
    wire signal_lt_11;
    wire [5:0] signal_cat_29;
    wire signal_lt_12;
    reg signal_mux_182;
    wire [3:0] signal_const_160;
    wire [3:0] signal_select_16;
    wire signal_lt_13;
    reg signal_mux_183;
    wire signal_not_47;
    wire signal_or_20;
    reg word_class;
    wire signal_not_48;
    wire signal_lt_14;
    wire signal_lt_15;
    wire signal_lt_16;
    wire signal_lt_17;
    wire [22:0] signal_select_17;
    wire signal_select_18;
    wire signal_not_49;
    wire [23:0] signal_cat_30;
    wire [22:0] signal_select_19;
    wire [23:0] signal_const_161;
    wire [23:0] signal_mux_184;
    wire [23:0] signal_mux_185;
    wire [23:0] signal_mux_186;
    wire [23:0] signal_mux_187;
    wire [47:0] signal_const_162;
    wire [47:0] signal_mux_188;
    wire [47:0] signal_const_163;
    wire [47:0] signal_const_166;
    wire [47:0] signal_const_167;
    reg [47:0] signal_mux_189;
    wire [31:0] signal_cat_31;
    wire [47:0] signal_cat_32;
    wire [31:0] signal_cat_33;
    wire [47:0] signal_cat_34;
    wire [31:0] signal_cat_35;
    wire [47:0] signal_cat_36;
    wire [47:0] signal_cat_37;
    wire [23:0] signal_select_20;
    wire [23:0] signal_const_171;
    wire [23:0] signal_mux_190;
    wire [23:0] fell$phase_hi;
    wire [23:0] signal_select_21;
    wire [24:0] signal_select_22;
    wire signal_select_23;
    wire signal_not_50;
    wire [25:0] signal_cat_38;
    wire [25:0] signal_const_174;
    wire signal_lt_18;
    wire signal_not_51;
    wire [25:0] signal_const_175;
    wire [24:0] signal_select_24;
    wire signal_select_25;
    wire signal_not_52;
    wire [25:0] signal_cat_39;
    wire signal_lt_19;
    wire signal_not_53;
    wire signal_and_4;
    wire signal_and_5;
    wire [23:0] signal_mux_191;
    wire signal_eq_13;
    wire signal_eq_14;
    wire signal_lt_20;
    wire signal_not_54;
    wire [15:0] signal_const_179;
    wire [15:0] signal_sub_3;
    wire [15:0] signal_mux_192;
    wire [15:0] signal_mux_193;
    wire [15:0] signal_mux_194;
    wire [15:0] signal_mux_195;
    wire [15:0] signal_mux_196;
    wire [15:0] fell$y_hi;
    wire [15:0] signal_mux_197;
    wire [15:0] signal_mux_198;
    reg signal_cases_37;
    wire signal_mux_199;
    wire signal_mux_200;
    reg signal_cases_38;
    wire signal_wire_21;
    reg failed_target$edge_b;
    wire signal_not_55;
    reg signal_cases_39;
    wire signal_mux_201;
    wire signal_mux_202;
    reg signal_cases_40;
    wire signal_wire_22;
    reg failed_target$edge_a;
    wire signal_not_56;
    wire signal_not_57;
    wire signal_or_21;
    wire held$awaiting;
    wire signal_wire_23;
    wire signal_eq_15;
    wire signal_and_6;
    wire signal_eq_16;
    wire checked_awaiting;
    wire signal_not_58;
    wire signal_or_22;
    wire signal_not_59;
    wire signal_or_23;
    wire way$awaiting;
    wire signal_not_60;
    reg signal_cases_41;
    wire signal_mux_203;
    wire signal_mux_204;
    reg signal_cases_42;
    wire signal_wire_24;
    reg failed_target$awaiting;
    wire signal_not_61;
    wire signal_not_62;
    wire signal_or_24;
    wire held$captured;
    wire signal_wire_25;
    wire signal_eq_17;
    wire signal_and_7;
    wire signal_eq_18;
    wire checked_captured;
    wire signal_not_63;
    wire signal_or_25;
    wire signal_not_64;
    wire signal_or_26;
    wire way$captured;
    wire signal_not_65;
    reg signal_cases_43;
    wire signal_mux_205;
    wire signal_mux_206;
    reg signal_cases_44;
    wire signal_wire_26;
    reg failed_target$captured;
    wire signal_not_66;
    wire signal_not_67;
    wire signal_or_27;
    wire [25:0] signal_cat_40;
    wire signal_lt_21;
    wire signal_not_68;
    wire [25:0] signal_cat_41;
    wire signal_lt_22;
    wire signal_not_69;
    wire signal_and_8;
    wire signal_and_9;
    wire [23:0] signal_const_190;
    wire signal_eq_19;
    wire signal_eq_20;
    wire signal_and_10;
    wire signal_or_28;
    wire signal_not_70;
    wire signal_or_29;
    wire way$arm;
    wire signal_not_71;
    reg signal_cases_45;
    wire signal_mux_207;
    wire signal_mux_208;
    reg signal_cases_46;
    wire signal_wire_27;
    reg failed_target$arm;
    wire signal_not_72;
    wire signal_not_73;
    wire signal_or_30;
    wire signal_eq_21;
    wire signal_eq_22;
    wire signal_and_11;
    wire [15:0] signal_sub_4;
    wire [15:0] signal_mux_209;
    wire [15:0] signal_mux_210;
    wire [15:0] signal_mux_211;
    wire [15:0] signal_mux_212;
    wire signal_lt_23;
    wire signal_not_74;
    wire [15:0] signal_sub_5;
    wire signal_eq_23;
    wire [15:0] signal_mux_213;
    wire [15:0] signal_mux_214;
    wire signal_not_75;
    wire signal_and_12;
    wire [15:0] signal_mux_215;
    wire [15:0] signal_mux_216;
    wire [15:0] signal_mux_217;
    wire signal_lt_24;
    wire signal_not_76;
    wire signal_and_13;
    wire signal_mux_218;
    wire signal_not_77;
    wire signal_or_31;
    wire way$y;
    wire signal_not_78;
    reg signal_cases_47;
    wire signal_mux_219;
    wire signal_mux_220;
    reg signal_cases_48;
    wire signal_wire_28;
    reg failed_target$y;
    wire signal_not_79;
    wire signal_not_80;
    wire signal_or_32;
    wire signal_eq_24;
    wire signal_eq_25;
    wire signal_and_14;
    wire [15:0] signal_sub_6;
    wire [15:0] signal_mux_221;
    wire [15:0] signal_mux_222;
    wire [15:0] signal_mux_223;
    wire [15:0] signal_mux_224;
    wire signal_lt_25;
    wire signal_not_81;
    wire [15:0] signal_sub_7;
    wire signal_eq_26;
    wire [15:0] signal_mux_225;
    wire [15:0] signal_mux_226;
    wire signal_not_82;
    wire signal_and_15;
    wire [15:0] signal_mux_227;
    wire [15:0] signal_mux_228;
    wire [15:0] signal_mux_229;
    wire signal_lt_26;
    wire signal_not_83;
    wire signal_and_16;
    wire signal_mux_230;
    wire signal_not_84;
    wire signal_or_33;
    wire way$x;
    wire signal_not_85;
    reg signal_cases_49;
    wire signal_mux_231;
    wire signal_mux_232;
    reg signal_cases_50;
    wire signal_wire_29;
    reg failed_target$x;
    wire signal_not_86;
    wire signal_not_87;
    wire signal_or_34;
    wire signal_eq_27;
    wire signal_eq_28;
    wire signal_and_17;
    wire [15:0] signal_select_26;
    wire signal_lt_27;
    wire signal_not_88;
    wire [15:0] signal_select_27;
    wire signal_lt_28;
    wire signal_not_89;
    wire signal_and_18;
    wire signal_not_90;
    wire signal_and_19;
    wire signal_mux_233;
    wire signal_not_91;
    wire signal_or_35;
    wire way$period;
    wire signal_not_92;
    reg signal_cases_51;
    wire signal_mux_234;
    wire signal_mux_235;
    reg signal_cases_52;
    wire signal_wire_30;
    reg failed_target$period;
    wire signal_not_93;
    reg signal_cases_53;
    wire signal_mux_236;
    wire signal_mux_237;
    reg signal_cases_54;
    wire signal_wire_31;
    reg failed_target$offset;
    wire signal_not_94;
    wire signal_eq_29;
    wire signal_not_95;
    wire signal_eq_30;
    wire signal_not_96;
    wire signal_eq_31;
    wire signal_eq_32;
    wire signal_eq_33;
    wire signal_and_20;
    wire signal_and_21;
    wire signal_not_97;
    wire signal_mux_238;
    wire signal_mux_239;
    wire signal_mux_240;
    wire signal_mux_241;
    wire signal_and_22;
    wire signal_and_23;
    wire signal_and_24;
    wire signal_not_98;
    wire signal_or_36;
    wire [24:0] signal_select_28;
    wire signal_select_29;
    wire signal_not_99;
    wire [25:0] signal_cat_42;
    wire [24:0] signal_select_30;
    wire signal_select_31;
    wire [1:0] signal_cat_43;
    wire [25:0] signal_cat_44;
    wire signal_select_32;
    wire signal_not_100;
    wire [25:0] signal_cat_45;
    wire signal_lt_29;
    wire signal_not_101;
    wire [24:0] signal_select_33;
    wire signal_select_34;
    wire [1:0] signal_cat_46;
    wire [25:0] signal_cat_47;
    wire signal_select_35;
    wire signal_not_102;
    wire [25:0] signal_cat_48;
    wire [24:0] signal_select_36;
    wire signal_select_37;
    wire signal_not_103;
    wire [25:0] signal_cat_49;
    wire signal_lt_30;
    wire signal_not_104;
    wire [24:0] signal_select_38;
    wire [15:0] signal_mux_242;
    wire [15:0] signal_mux_243;
    wire [15:0] signal_mux_244;
    wire [15:0] fell$period_lo;
    wire [15:0] signal_mux_245;
    wire [15:0] signal_mux_246;
    wire [15:0] signal_mux_247;
    wire [15:0] signal_mux_248;
    reg [15:0] signal_cases_55;
    wire [15:0] signal_mux_249;
    wire [15:0] signal_mux_250;
    wire [15:0] signal_mux_251;
    wire [15:0] signal_mux_252;
    wire [15:0] signal_mux_253;
    wire [15:0] signal_mux_254;
    wire [15:0] signal_mux_255;
    wire [15:0] signal_mux_256;
    wire [15:0] signal_mux_257;
    reg [15:0] signal_cases_56;
    wire [15:0] signal_wire_32;
    reg [15:0] row$period_lo;
    wire [25:0] signal_cat_50;
    wire [25:0] signal_cat_51;
    wire [15:0] signal_sub_8;
    wire signal_eq_34;
    wire [15:0] signal_mux_258;
    wire [15:0] signal_mux_259;
    wire [15:0] signal_sub_9;
    wire signal_eq_35;
    wire [15:0] signal_mux_260;
    wire [15:0] signal_mux_261;
    wire [15:0] signal_mux_262;
    wire [15:0] signal_mux_263;
    wire [15:0] signal_mux_264;
    wire [15:0] signal_mux_265;
    wire [15:0] fell$x_lo;
    wire [15:0] signal_mux_266;
    wire [15:0] signal_mux_267;
    wire [15:0] signal_mux_268;
    wire [15:0] signal_mux_269;
    reg [15:0] signal_cases_57;
    wire [15:0] signal_mux_270;
    wire [15:0] signal_mux_271;
    wire [15:0] signal_mux_272;
    wire [15:0] signal_mux_273;
    wire [15:0] signal_mux_274;
    wire [15:0] signal_mux_275;
    wire [15:0] signal_mux_276;
    wire [15:0] signal_mux_277;
    wire [15:0] signal_mux_278;
    reg [15:0] signal_cases_58;
    wire [15:0] signal_wire_33;
    reg [15:0] row$x_lo;
    wire signal_lt_31;
    wire [15:0] signal_mux_279;
    wire signal_not_105;
    wire signal_and_25;
    wire [15:0] signal_mux_280;
    wire [15:0] signal_mux_281;
    wire [2:0] signal_const_233;
    wire signal_eq_36;
    wire signal_eq_37;
    wire signal_and_26;
    reg word_class_1;
    wire [15:0] signal_mux_282;
    wire signal_eq_38;
    wire [2:0] signal_const_238;
    wire signal_eq_39;
    wire signal_and_27;
    wire signal_eq_40;
    wire [2:0] signal_const_240;
    wire signal_eq_41;
    wire signal_and_28;
    wire signal_eq_42;
    wire signal_eq_43;
    wire signal_and_29;
    wire signal_or_37;
    wire signal_or_38;
    reg word_class_2;
    wire signal_not_106;
    wire [15:0] signal_mux_283;
    wire [15:0] fell$y_lo;
    wire [15:0] signal_mux_284;
    wire [15:0] signal_mux_285;
    wire [15:0] signal_mux_286;
    wire [15:0] signal_mux_287;
    wire [15:0] signal_select_39;
    reg [15:0] signal_cases_59;
    wire [15:0] signal_mux_288;
    wire [15:0] signal_mux_289;
    wire [15:0] signal_mux_290;
    wire [15:0] signal_mux_291;
    wire [15:0] signal_mux_292;
    wire [15:0] signal_mux_293;
    wire [15:0] signal_mux_294;
    wire [15:0] signal_mux_295;
    wire [15:0] signal_mux_296;
    reg [15:0] signal_cases_60;
    wire [15:0] signal_wire_34;
    reg [15:0] row$y_lo;
    wire [25:0] signal_cat_52;
    wire [25:0] signal_mux_297;
    wire [25:0] signal_mux_298;
    wire signal_or_39;
    wire [25:0] signal_mux_299;
    wire [25:0] signal_sub_10;
    wire [25:0] signal_const_246;
    wire [25:0] signal_const_247;
    wire [25:0] signal_cat_53;
    wire [25:0] signal_sub_11;
    wire [25:0] signal_const_250;
    wire [24:0] signal_select_40;
    wire signal_select_41;
    wire signal_not_107;
    wire [25:0] signal_cat_54;
    wire signal_lt_32;
    wire [25:0] signal_mux_300;
    wire [24:0] signal_select_42;
    wire [23:0] fell$offset_hi;
    wire [23:0] signal_mux_301;
    wire [23:0] signal_mux_302;
    wire [23:0] signal_mux_303;
    wire [23:0] signal_mux_304;
    wire [23:0] signal_mux_305;
    wire [23:0] signal_mux_306;
    wire [23:0] signal_mux_307;
    wire [23:0] signal_mux_308;
    reg [23:0] signal_cases_61;
    wire [23:0] signal_wire_35;
    reg [23:0] row$offset_hi;
    wire signal_select_43;
    wire [1:0] signal_cat_55;
    wire [25:0] signal_cat_56;
    wire signal_select_44;
    wire signal_not_108;
    wire [25:0] signal_cat_57;
    wire [24:0] signal_select_45;
    wire signal_select_46;
    wire signal_not_109;
    wire [25:0] signal_cat_58;
    wire signal_lt_33;
    wire [25:0] signal_mux_309;
    wire [25:0] signal_mux_310;
    wire [25:0] signal_mux_311;
    wire [25:0] signal_mux_312;
    wire [25:0] signal_mux_313;
    wire [25:0] signal_add_23;
    wire signal_select_47;
    wire signal_not_110;
    wire [25:0] signal_cat_59;
    wire signal_lt_34;
    wire signal_not_111;
    wire [24:0] signal_select_48;
    wire [15:0] signal_wire_36;
    wire signal_eq_44;
    wire signal_not_112;
    wire signal_and_30;
    wire [24:0] signal_const_258;
    wire [25:0] signal_cat_60;
    wire [15:0] signal_wire_37;
    reg [15:0] setup$loaded$value_0;
    wire signal_wire_38;
    reg setup$floor_0;
    wire [15:0] signal_mux_314;
    wire [15:0] signal_mux_315;
    wire signal_eq_45;
    wire signal_eq_46;
    wire signal_and_31;
    reg word_class_3;
    wire [15:0] signal_mux_316;
    wire signal_wire_39;
    reg setup$loaded$valid_0;
    wire signal_not_113;
    wire [1:0] signal_const_270;
    wire signal_eq_47;
    wire signal_eq_48;
    wire signal_and_32;
    wire signal_eq_49;
    wire signal_eq_50;
    wire signal_and_33;
    wire signal_eq_51;
    wire signal_eq_52;
    wire signal_and_34;
    wire signal_or_40;
    wire signal_or_41;
    reg word_class_4;
    wire signal_and_35;
    wire signal_not_114;
    wire [15:0] signal_mux_317;
    wire [15:0] fell$period_hi;
    wire [15:0] signal_mux_318;
    wire [15:0] signal_mux_319;
    wire [15:0] signal_mux_320;
    wire [15:0] signal_mux_321;
    reg [15:0] signal_cases_62;
    wire [15:0] signal_mux_322;
    wire [15:0] signal_mux_323;
    wire [15:0] signal_mux_324;
    wire [15:0] signal_mux_325;
    wire [15:0] signal_mux_326;
    wire [15:0] signal_mux_327;
    wire [15:0] signal_mux_328;
    wire [15:0] signal_mux_329;
    wire [15:0] signal_const_278;
    wire [15:0] signal_mux_330;
    reg [15:0] signal_cases_63;
    wire [15:0] signal_wire_40;
    reg [15:0] row$period_hi;
    wire [25:0] signal_cat_61;
    wire [25:0] signal_add_24;
    wire [4:0] signal_select_49;
    wire [10:0] signal_const_282;
    wire [15:0] signal_cat_62;
    reg [15:0] word_class_5;
    wire [15:0] signal_sub_12;
    wire [15:0] signal_mux_331;
    wire signal_lt_35;
    wire [15:0] signal_mux_332;
    wire signal_not_115;
    wire signal_and_36;
    wire [15:0] signal_mux_333;
    wire [15:0] signal_mux_334;
    wire [2:0] signal_select_50;
    wire signal_eq_53;
    wire signal_eq_54;
    wire signal_and_37;
    reg word_class_6;
    wire [15:0] signal_mux_335;
    wire signal_eq_55;
    wire signal_eq_56;
    wire signal_and_38;
    wire signal_eq_57;
    wire signal_eq_58;
    wire signal_and_39;
    wire signal_eq_59;
    wire signal_eq_60;
    wire signal_and_40;
    wire signal_or_42;
    wire signal_or_43;
    reg word_class_7;
    wire signal_not_116;
    wire [15:0] signal_mux_336;
    wire [15:0] fell$x_hi;
    wire [15:0] signal_mux_337;
    wire [15:0] signal_mux_338;
    wire [15:0] signal_mux_339;
    wire [15:0] signal_mux_340;
    reg [15:0] signal_cases_64;
    wire [15:0] signal_mux_341;
    wire [15:0] signal_mux_342;
    wire [15:0] signal_mux_343;
    wire [15:0] signal_mux_344;
    wire [15:0] signal_mux_345;
    wire [15:0] signal_mux_346;
    wire [15:0] signal_mux_347;
    wire [15:0] signal_mux_348;
    wire [15:0] signal_mux_349;
    reg [15:0] signal_cases_65;
    wire [15:0] signal_wire_41;
    reg [15:0] row$x_hi;
    wire [25:0] signal_cat_63;
    wire [25:0] signal_cat_64;
    wire [20:0] signal_const_301;
    wire [23:0] signal_cat_65;
    reg [23:0] word_class_8;
    wire [25:0] signal_cat_66;
    wire [25:0] signal_sub_13;
    reg word_class_9;
    wire [25:0] signal_mux_350;
    reg word_class_10;
    wire [25:0] signal_mux_351;
    wire signal_eq_61;
    wire signal_and_41;
    wire signal_and_42;
    wire signal_and_43;
    reg word_class_11;
    wire [25:0] signal_mux_352;
    wire signal_eq_62;
    wire signal_and_44;
    wire signal_and_45;
    wire signal_and_46;
    reg word_class_12;
    wire [25:0] signal_mux_353;
    wire signal_eq_63;
    wire signal_and_47;
    wire signal_and_48;
    wire signal_and_49;
    reg word_class_13;
    wire signal_and_50;
    reg word_class_14;
    wire signal_or_44;
    wire [25:0] signal_mux_354;
    wire [25:0] signal_cat_67;
    wire [25:0] signal_sub_14;
    wire [24:0] signal_select_51;
    wire signal_select_52;
    wire signal_not_117;
    wire [25:0] signal_cat_68;
    wire signal_lt_36;
    wire [25:0] signal_mux_355;
    wire [24:0] signal_select_53;
    wire signal_select_54;
    wire signal_not_118;
    wire [25:0] signal_cat_69;
    wire [24:0] signal_select_55;
    wire [23:0] fell$offset_lo;
    wire [23:0] signal_mux_356;
    wire [23:0] signal_mux_357;
    wire [23:0] signal_mux_358;
    wire [23:0] signal_mux_359;
    wire [23:0] signal_mux_360;
    wire [23:0] signal_mux_361;
    wire [23:0] signal_mux_362;
    wire [23:0] signal_mux_363;
    reg [23:0] signal_cases_66;
    wire [23:0] signal_wire_42;
    reg [23:0] row$offset_lo;
    wire signal_select_56;
    wire [1:0] signal_cat_70;
    wire [25:0] signal_cat_71;
    wire signal_select_57;
    wire signal_not_119;
    wire [25:0] signal_cat_72;
    wire signal_lt_37;
    wire [25:0] signal_mux_364;
    wire signal_not_120;
    wire signal_and_51;
    wire [25:0] signal_mux_365;
    wire [25:0] signal_mux_366;
    wire [25:0] signal_mux_367;
    reg word_class_15;
    wire [25:0] signal_mux_368;
    wire [25:0] signal_add_25;
    wire signal_select_58;
    wire signal_not_121;
    wire [25:0] signal_cat_73;
    wire signal_lt_38;
    wire signal_not_122;
    wire signal_and_52;
    wire signal_eq_64;
    wire [24:0] signal_select_59;
    wire signal_select_60;
    wire [1:0] signal_cat_74;
    wire [25:0] signal_cat_75;
    wire [25:0] signal_sub_15;
    wire signal_select_61;
    wire signal_not_123;
    wire [25:0] signal_cat_76;
    wire signal_lt_39;
    wire [25:0] signal_mux_369;
    wire [25:0] signal_cat_77;
    wire [25:0] signal_add_26;
    wire [25:0] signal_add_27;
    wire [25:0] signal_cat_78;
    wire [25:0] signal_add_28;
    wire [25:0] signal_mux_370;
    wire [25:0] signal_mux_371;
    wire [23:0] signal_select_62;
    wire [25:0] signal_const_334;
    wire [24:0] signal_select_63;
    wire [23:0] signal_const_338;
    wire [23:0] signal_mux_372;
    wire [23:0] signal_mux_373;
    wire [23:0] signal_mux_374;
    wire [23:0] signal_mux_375;
    reg [23:0] signal_cases_67;
    wire [23:0] signal_mux_376;
    wire [23:0] signal_mux_377;
    wire [23:0] signal_mux_378;
    wire [23:0] signal_mux_379;
    wire [23:0] signal_mux_380;
    wire [23:0] signal_mux_381;
    wire [23:0] signal_mux_382;
    wire [23:0] signal_mux_383;
    wire [23:0] signal_mux_384;
    reg [23:0] signal_cases_68;
    wire [23:0] signal_wire_43;
    reg [23:0] row$phase_lo;
    wire signal_select_64;
    wire [1:0] signal_cat_79;
    wire [25:0] signal_cat_80;
    wire [25:0] signal_sub_16;
    wire signal_select_65;
    wire signal_not_124;
    wire [25:0] signal_cat_81;
    wire signal_lt_40;
    wire [25:0] signal_mux_385;
    wire [25:0] signal_cat_82;
    wire [25:0] signal_add_29;
    wire [25:0] signal_add_30;
    wire [23:0] signal_const_343;
    wire [4:0] signal_and_53;
    wire [4:0] signal_and_54;
    wire [4:0] signal_and_55;
    wire [4:0] signal_select_66;
    wire [1:0] signal_wire_44;
    reg [4:0] signal_mux_386;
    wire [18:0] signal_const_348;
    wire [23:0] signal_cat_83;
    wire [23:0] signal_add_31;
    wire [23:0] signal_mux_387;
    reg [23:0] word_class_16;
    wire [25:0] signal_cat_84;
    wire [23:0] signal_select_67;
    wire [23:0] signal_mux_388;
    wire [23:0] fell$arm_hi;
    wire [23:0] signal_mux_389;
    wire [23:0] signal_mux_390;
    wire [23:0] signal_mux_391;
    wire [23:0] signal_mux_392;
    reg [23:0] signal_cases_69;
    wire [23:0] signal_mux_393;
    wire [23:0] signal_mux_394;
    wire [23:0] signal_mux_395;
    wire [23:0] signal_mux_396;
    wire [23:0] signal_mux_397;
    wire [23:0] signal_mux_398;
    wire [23:0] signal_mux_399;
    wire [23:0] signal_mux_400;
    wire [23:0] signal_mux_401;
    reg [23:0] signal_cases_70;
    wire [23:0] signal_wire_45;
    reg [23:0] row$arm_hi;
    wire [25:0] signal_cat_85;
    wire [25:0] signal_add_32;
    reg word_class_17;
    wire [25:0] signal_mux_402;
    wire [25:0] signal_mux_403;
    wire signal_lt_41;
    wire signal_not_125;
    wire signal_not_126;
    wire signal_eq_65;
    wire signal_and_56;
    reg word_class_18;
    wire signal_and_57;
    wire signal_not_127;
    wire signal_and_58;
    wire signal_and_59;
    wire signal_or_45;
    wire [23:0] signal_mux_404;
    wire [23:0] fell$arm_lo;
    wire [23:0] signal_mux_405;
    wire [23:0] signal_mux_406;
    wire [23:0] signal_mux_407;
    wire [23:0] signal_mux_408;
    wire [23:0] signal_select_68;
    reg [23:0] signal_cases_71;
    wire [23:0] signal_mux_409;
    wire [23:0] signal_mux_410;
    wire [23:0] signal_mux_411;
    wire [23:0] signal_mux_412;
    wire [23:0] signal_mux_413;
    wire [23:0] signal_mux_414;
    wire [23:0] signal_mux_415;
    wire [23:0] signal_mux_416;
    wire [23:0] signal_mux_417;
    reg [23:0] signal_cases_72;
    wire [23:0] signal_wire_46;
    reg [23:0] row$arm_lo;
    wire signal_eq_66;
    wire signal_and_60;
    wire signal_not_128;
    wire signal_not_129;
    wire signal_and_61;
    wire signal_mux_418;
    wire fell$awaiting;
    wire signal_mux_419;
    wire signal_mux_420;
    wire signal_mux_421;
    wire signal_mux_422;
    wire arriving$awaiting;
    wire signal_mux_423;
    wire signal_mux_424;
    wire signal_mux_425;
    wire signal_mux_426;
    reg signal_cases_73;
    wire signal_wire_47;
    reg row$awaiting;
    wire signal_wire_48;
    wire signal_select_69;
    wire signal_eq_67;
    wire [4:0] signal_wire_49;
    wire [4:0] signal_select_70;
    wire signal_eq_68;
    wire signal_wire_50;
    reg setup$single_edge_0;
    wire signal_eq_69;
    wire signal_eq_70;
    wire signal_or_46;
    wire signal_eq_71;
    wire signal_and_62;
    wire signal_and_63;
    wire signal_and_64;
    wire signal_and_65;
    reg word_class_19;
    wire signal_and_66;
    wire signal_and_67;
    wire signal_or_47;
    wire [3:0] signal_select_71;
    wire signal_eq_72;
    wire signal_eq_73;
    wire signal_and_68;
    reg word_class_20;
    wire signal_mux_427;
    wire fell$captured;
    wire signal_mux_428;
    wire signal_mux_429;
    wire signal_mux_430;
    wire signal_mux_431;
    wire [45:0] signal_select_72;
    wire arriving$captured;
    wire signal_mux_432;
    wire signal_mux_433;
    wire signal_mux_434;
    wire signal_mux_435;
    reg signal_cases_74;
    wire signal_wire_51;
    reg row$captured;
    wire signal_eq_74;
    wire signal_eq_75;
    wire signal_and_69;
    wire signal_and_70;
    reg word_class_21;
    wire signal_and_71;
    wire signal_and_72;
    wire signal_not_130;
    wire signal_eq_76;
    wire signal_and_73;
    wire signal_and_74;
    wire signal_eq_77;
    wire signal_and_75;
    wire signal_and_76;
    wire signal_and_77;
    wire signal_eq_78;
    wire signal_and_78;
    wire signal_and_79;
    wire signal_and_80;
    wire [2:0] signal_select_73;
    wire signal_eq_79;
    wire signal_and_81;
    wire signal_and_82;
    wire signal_and_83;
    wire signal_select_74;
    wire signal_not_131;
    wire [1:0] signal_select_75;
    wire signal_eq_80;
    wire signal_and_84;
    wire signal_and_85;
    wire signal_or_48;
    wire signal_or_49;
    wire signal_or_50;
    wire signal_or_51;
    wire signal_not_132;
    wire [1:0] signal_select_76;
    wire signal_eq_81;
    wire signal_eq_82;
    wire signal_and_86;
    wire signal_and_87;
    wire [2:0] signal_select_77;
    wire signal_eq_83;
    wire signal_eq_84;
    wire signal_and_88;
    wire [2:0] signal_select_78;
    wire signal_eq_85;
    wire [1:0] signal_select_79;
    wire signal_eq_86;
    wire signal_and_89;
    wire signal_and_90;
    wire signal_not_133;
    wire [2:0] signal_select_80;
    wire signal_eq_87;
    wire signal_eq_88;
    wire signal_and_91;
    wire signal_and_92;
    wire [1:0] signal_select_81;
    wire signal_eq_89;
    wire signal_eq_90;
    wire signal_and_93;
    wire signal_not_134;
    wire signal_eq_91;
    wire signal_and_94;
    wire signal_or_52;
    wire signal_or_53;
    wire signal_or_54;
    wire signal_not_135;
    reg word_class_22;
    wire signal_or_55;
    wire signal_and_95;
    wire signal_and_96;
    wire signal_and_97;
    wire [25:0] signal_const_395;
    wire [23:0] signal_select_82;
    wire signal_select_83;
    wire [1:0] signal_cat_86;
    wire [25:0] signal_cat_87;
    wire signal_eq_92;
    wire [25:0] signal_const_396;
    wire [23:0] signal_select_84;
    wire signal_select_85;
    wire [1:0] signal_cat_88;
    wire [25:0] signal_cat_89;
    wire signal_eq_93;
    wire signal_and_98;
    wire signal_or_56;
    wire signal_eq_94;
    wire signal_not_136;
    wire signal_and_99;
    wire signal_not_137;
    wire signal_or_57;
    wire way$phase;
    wire signal_not_138;
    reg signal_cases_75;
    wire signal_eq_95;
    wire signal_mux_436;
    wire signal_mux_437;
    reg signal_cases_76;
    wire signal_wire_52;
    reg failed_target$phase;
    wire signal_not_139;
    wire signal_and_100;
    wire signal_and_101;
    wire signal_and_102;
    wire signal_and_103;
    wire signal_and_104;
    wire signal_and_105;
    wire signal_and_106;
    wire signal_and_107;
    wire signal_and_108;
    wire target_fails;
    wire [15:0] signal_mux_438;
    wire [15:0] signal_mux_439;
    wire [15:0] signal_select_86;
    reg [15:0] signal_cases_77;
    wire [15:0] signal_mux_440;
    wire [15:0] signal_mux_441;
    wire [15:0] signal_mux_442;
    wire [15:0] signal_mux_443;
    wire [15:0] signal_mux_444;
    wire [15:0] signal_mux_445;
    wire [15:0] signal_mux_446;
    wire [15:0] signal_mux_447;
    wire [15:0] signal_mux_448;
    reg [15:0] signal_cases_78;
    wire [15:0] signal_wire_53;
    reg [15:0] row$y_hi;
    wire signal_lt_42;
    wire signal_not_140;
    wire signal_and_109;
    wire signal_eq_96;
    wire signal_and_110;
    reg word_class_23;
    wire signal_mux_449;
    wire [3:0] signal_const_404;
    wire signal_eq_97;
    wire signal_and_111;
    reg word_class_24;
    wire signal_mux_450;
    wire signal_eq_98;
    wire signal_and_112;
    reg word_class_25;
    wire signal_mux_451;
    wire [3:0] signal_select_87;
    wire signal_eq_99;
    wire signal_and_113;
    reg word_class_26;
    wire signal_mux_452;
    wire [2:0] signal_select_88;
    wire signal_eq_100;
    reg word_class_27;
    wire signal_not_141;
    wire signal_or_58;
    wire signal_and_114;
    wire [23:0] fell$phase_lo;
    wire [47:0] signal_cat_90;
    reg [47:0] signal_mux_453;
    wire [47:0] signal_const_415;
    reg [47:0] signal_mux_454;
    wire signal_eq_101;
    wire [47:0] signal_mux_455;
    wire signal_eq_102;
    wire [47:0] stand_in;
    wire signal_eq_103;
    wire [47:0] signal_mux_456;
    wire [47:0] signal_mux_457;
    wire [47:0] signal_mux_458;
    reg [47:0] signal_cases_79;
    wire [47:0] signal_wire_54;
    reg [47:0] acc;
    wire [31:0] signal_select_89;
    wire [47:0] shifted;
    wire [23:0] signal_select_90;
    reg [23:0] signal_cases_80;
    wire signal_eq_104;
    wire [23:0] signal_mux_459;
    wire signal_eq_105;
    wire signal_eq_106;
    wire wide;
    wire last_word;
    wire [23:0] signal_mux_460;
    wire [23:0] signal_mux_461;
    wire [6:0] held$y;
    wire [6:0] held$x;
    wire [6:0] held$period;
    wire [6:0] held$arm;
    wire [31:0] signal_select_91;
    wire [47:0] entry_shifted;
    wire [47:0] signal_mux_462;
    reg [47:0] signal_cases_81;
    wire [47:0] signal_wire_55;
    reg [47:0] entry;
    wire [45:0] signal_select_92;
    wire [6:0] held$phase;
    reg [6:0] index;
    wire signal_eq_107;
    wire signal_not_142;
    wire [1:0] signal_mux_463;
    wire [1:0] signal_mux_464;
    wire [1:0] signal_mux_465;
    wire [1:0] signal_mux_466;
    wire [1:0] signal_mux_467;
    wire [1:0] signal_mux_468;
    reg [1:0] signal_cases_82;
    wire [1:0] signal_wire_56;
    (* fsm_encoding="one_hot" *)
    reg [1:0] source;
    wire signal_eq_108;
    wire from_dictionary;
    wire [23:0] signal_mux_469;
    wire [23:0] signal_mux_470;
    wire signal_eq_109;
    wire [23:0] signal_mux_471;
    wire signal_eq_110;
    wire [23:0] signal_mux_472;
    wire [23:0] signal_mux_473;
    wire [23:0] signal_mux_474;
    reg [23:0] signal_cases_83;
    wire [23:0] signal_wire_57;
    reg [23:0] row$phase_hi;
    wire signal_select_93;
    wire signal_not_143;
    wire [23:0] signal_cat_91;
    wire signal_lt_43;
    wire signal_or_59;
    wire signal_or_60;
    wire signal_or_61;
    wire signal_or_62;
    wire signal_not_144;
    wire signal_and_115;
    wire signal_not_145;
    wire signal_or_63;
    wire signal_or_64;
    wire signal_and_116;
    wire signal_and_117;
    wire signal_and_118;
    wire signal_and_119;
    wire signal_and_120;
    wire signal_and_121;
    wire signal_and_122;
    wire signal_and_123;
    wire signal_and_124;
    wire signal_and_125;
    wire next_fails;
    wire [2:0] signal_mux_475;
    wire [9:0] signal_cat_92;
    wire [9:0] next_pc;
    wire [9:0] signal_cat_93;
    wire signal_eq_111;
    wire signal_mux_476;
    wire signal_mux_477;
    wire signal_mux_478;
    reg signal_cases_84;
    wire signal_wire_58;
    reg stored;
    wire [2:0] signal_mux_479;
    wire [2:0] signal_mux_480;
    wire [2:0] signal_mux_481;
    wire [2:0] signal_mux_482;
    reg [2:0] signal_cases_85;
    wire [2:0] signal_wire_59;
    (* fsm_encoding="one_hot" *)
    reg [2:0] purpose;
    reg [8:0] signal_cases_86;
    wire [8:0] signal_mux_483;
    wire [8:0] signal_mux_484;
    reg [8:0] signal_cases_87;
    wire [8:0] signal_wire_60;
    reg [8:0] pc;
    wire signal_eq_112;
    wire [8:0] following;
    wire [9:0] signal_cat_94;
    wire falls_to_next;
    wire [8:0] signal_mux_485;
    wire [8:0] jump_target;
    wire [8:0] signal_mux_486;
    wire [8:0] signal_mux_487;
    reg [8:0] signal_cases_88;
    wire [8:0] signal_wire_61;
    reg [8:0] key;
    wire [15:0] signal_wire_62;
    wire [8:0] entry_tag;
    wire signal_eq_113;
    wire [1:0] signal_mux_488;
    wire [1:0] signal_mux_489;
    wire [1:0] signal_mux_490;
    wire [1:0] signal_add_33;
    wire [1:0] signal_mux_491;
    wire [1:0] signal_add_34;
    wire signal_eq_114;
    wire [1:0] signal_mux_492;
    wire [1:0] signal_add_35;
    wire signal_not_146;
    wire signal_and_126;
    wire [1:0] signal_mux_493;
    wire [1:0] signal_wire_63;
    reg [1:0] read_wait;
    wire read_done;
    wire [1:0] signal_mux_494;
    wire [1:0] signal_mux_495;
    reg [1:0] signal_cases_89;
    wire [1:0] signal_wire_64;
    reg [1:0] k;
    wire signal_eq_115;
    wire [15:0] signal_mux_496;
    reg [15:0] signal_cases_90;
    wire [15:0] signal_wire_65;
    reg [15:0] word;
    wire [2:0] signal_select_94;
    wire is_jump;
    wire [7:0] signal_mux_497;
    wire [7:0] signal_mux_498;
    reg [7:0] signal_cases_91;
    wire [7:0] signal_wire_66;
    reg [7:0] lo;
    wire signal_lt_44;
    wire signal_not_147;
    wire [2:0] signal_mux_499;
    wire [2:0] signal_mux_500;
    reg [2:0] signal_cases_92;
    wire [2:0] signal_wire_67;
    reg [2:0] field;
    wire signal_eq_116;
    wire [7:0] signal_mux_501;
    wire [7:0] signal_mux_502;
    reg [7:0] signal_cases_93;
    wire [7:0] signal_wire_68;
    reg [7:0] ptr;
    wire signal_lt_45;
    wire signal_mux_503;
    wire vdd;
    reg signal_cases_94;
    wire reading;
    reg read_valid;
    wire signal_and_127;
    wire [9:0] signal_mux_504;
    wire signal_eq_117;
    wire [9:0] signal_mux_505;
    wire [9:0] signal_wire_69;
    reg [9:0] span;
    wire signal_wire_70;
    wire signal_eq_118;
    wire signal_and_128;
    wire signal_wire_71;
    wire signal_wire_72;
    wire [8:0] signal_wire_73;
    reg [8:0] setup$base_0;
    wire [8:0] signal_wire_74;
    wire [8:0] signal_sub_17;
    wire gnd;
    wire [9:0] signal_cat_95;
    wire signal_lt_46;
    wire signal_wire_75;
    wire overwritten;
    wire signal_wire_76;
    wire signal_or_65;
    wire signal_and_129;
    wire [3:0] signal_mux_506;
    wire [3:0] signal_wire_77;
    (* fsm_encoding="one_hot" *)
    reg [3:0] sm;
    wire signal_eq_119;
    assign signal_const = 5'b00000;
    assign signal_const_2 = 5'b11101;
    assign signal_const_3 = 5'b11111;
    assign signal_mux = signal_eq_1 ? reason_0 : signal_const_3;
    assign signal_const_5 = 5'b00001;
    assign signal_mux_1 = signal_not_10 ? signal_const : signal_const_5;
    assign signal_const_6 = 5'b00011;
    assign signal_mux_2 = signal_not_10 ? signal_mux_1 : signal_const_6;
    assign signal_const_7 = 5'b00100;
    assign signal_const_8 = 5'b00101;
    assign signal_mux_3 = signal_not_8 ? signal_const_7 : signal_const_8;
    assign signal_const_9 = 5'b00110;
    assign signal_const_10 = 5'b00111;
    assign signal_mux_4 = signal_not_6 ? signal_const_9 : signal_const_10;
    assign signal_mux_5 = signal_or_5 ? signal_mux_3 : signal_mux_4;
    assign signal_mux_6 = signal_or_7 ? signal_mux_2 : signal_mux_5;
    assign signal_const_11 = 5'b01000;
    assign signal_const_12 = 5'b01001;
    assign signal_mux_7 = signal_not_4 ? signal_const_11 : signal_const_12;
    assign signal_const_13 = 5'b01010;
    assign signal_const_14 = 5'b01011;
    assign signal_mux_8 = signal_not_2 ? signal_const_13 : signal_const_14;
    assign signal_mux_9 = signal_or_1 ? signal_mux_7 : signal_mux_8;
    assign signal_const_15 = 5'b01100;
    assign signal_const_16 = 5'b01101;
    assign signal_mux_10 = signal_not ? signal_const_15 : signal_const_16;
    assign signal_const_17 = 5'b01111;
    assign signal_mux_11 = signal_not ? signal_mux_10 : signal_const_17;
    assign signal_mux_12 = signal_or_2 ? signal_mux_9 : signal_mux_11;
    assign signal_mux_13 = signal_or_8 ? signal_mux_6 : signal_mux_12;
    assign signal_const_18 = 5'b10110;
    assign signal_mux_14 = signal_or_9 ? signal_mux_13 : signal_const_18;
    assign signal_not = ~ signal_not_24;
    assign signal_not_1 = ~ signal_not_25;
    assign signal_not_2 = ~ signal_not_27;
    assign signal_or = signal_not_2 | signal_not_1;
    assign signal_not_3 = ~ signal_not_29;
    assign signal_not_4 = ~ signal_not_31;
    assign signal_or_1 = signal_not_4 | signal_not_3;
    assign signal_or_2 = signal_or_1 | signal_or;
    assign signal_or_3 = signal_or_2 | signal_not;
    assign signal_not_5 = ~ signal_not_33;
    assign signal_not_6 = ~ signal_not_35;
    assign signal_or_4 = signal_not_6 | signal_not_5;
    assign signal_not_7 = ~ signal_not_37;
    assign signal_not_8 = ~ signal_not_38;
    assign signal_or_5 = signal_not_8 | signal_not_7;
    assign signal_or_6 = signal_or_5 | signal_or_4;
    assign signal_not_9 = ~ signal_not_40;
    assign signal_not_10 = ~ signal_or_64;
    assign signal_or_7 = signal_not_10 | signal_not_9;
    assign signal_or_8 = signal_or_7 | signal_or_6;
    assign signal_or_9 = signal_or_8 | signal_or_3;
    assign next_reason = signal_or_9 ? signal_mux_14 : signal_const;
    assign signal_const_21 = 5'b01110;
    assign signal_mux_15 = signal_not_19 ? signal_const_21 : signal_const_17;
    assign signal_mux_16 = signal_not_20 ? signal_const_16 : signal_mux_15;
    assign signal_const_23 = 5'b10000;
    assign signal_const_24 = 5'b10001;
    assign signal_mux_17 = signal_not_17 ? signal_const_23 : signal_const_24;
    assign signal_const_25 = 5'b10010;
    assign signal_const_26 = 5'b10011;
    assign signal_mux_18 = signal_not_15 ? signal_const_25 : signal_const_26;
    assign signal_mux_19 = signal_or_13 ? signal_mux_17 : signal_mux_18;
    assign signal_const_27 = 5'b10100;
    assign signal_const_28 = 5'b10101;
    assign signal_mux_20 = signal_not_13 ? signal_const_27 : signal_const_28;
    assign signal_mux_21 = signal_or_10 ? signal_mux_20 : signal_const_18;
    assign signal_mux_22 = signal_or_14 ? signal_mux_19 : signal_mux_21;
    assign signal_mux_23 = signal_or_17 ? signal_mux_16 : signal_mux_22;
    assign signal_not_11 = ~ signal_not_55;
    assign signal_not_12 = ~ signal_not_56;
    assign signal_not_13 = ~ signal_not_61;
    assign signal_or_10 = signal_not_13 | signal_not_12;
    assign signal_or_11 = signal_or_10 | signal_not_11;
    assign signal_not_14 = ~ signal_not_66;
    assign signal_not_15 = ~ signal_not_72;
    assign signal_or_12 = signal_not_15 | signal_not_14;
    assign signal_not_16 = ~ signal_not_79;
    assign signal_not_17 = ~ signal_not_86;
    assign signal_or_13 = signal_not_17 | signal_not_16;
    assign signal_or_14 = signal_or_13 | signal_or_12;
    assign signal_or_15 = signal_or_14 | signal_or_11;
    assign signal_not_18 = ~ signal_not_93;
    assign signal_not_19 = ~ signal_not_94;
    assign signal_or_16 = signal_not_19 | signal_not_18;
    assign signal_not_20 = ~ signal_not_139;
    assign signal_or_17 = signal_not_20 | signal_or_16;
    assign signal_or_18 = signal_or_17 | signal_or_15;
    assign target_reason = signal_or_18 ? signal_mux_23 : signal_const;
    assign signal_mux_24 = target_fails ? target_reason : reason_0;
    assign signal_mux_25 = next_fails ? next_reason : signal_mux_24;
    assign signal_const_31 = 5'b11110;
    assign signal_mux_26 = signal_not_22 ? signal_const_31 : reason_0;
    assign signal_mux_27 = read_done ? signal_mux_26 : reason_0;
    assign signal_mux_28 = signal_lt_45 ? signal_mux_27 : reason_0;
    assign signal_mux_29 = signal_wire_70 ? signal_const : reason_0;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases <= signal_mux_29;
        4'b0011:
            signal_cases <= signal_mux_28;
        4'b1010:
            signal_cases <= signal_mux_25;
        4'b1011:
            signal_cases <= signal_mux;
        default:
            signal_cases <= reason_0;
        endcase
    end
    assign signal_mux_30 = signal_and_129 ? signal_const_2 : signal_cases;
    assign signal_wire = signal_mux_30;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            reason_0 <= signal_const;
        else
            if (signal_wire_71)
                reason_0 <= signal_const;
            else
                reason_0 <= signal_wire;
    end
    assign signal_const_33 = 10'b0000000000;
    assign signal_cat = { gnd,
                          pc };
    assign signal_const_35 = 10'b1000000000;
    assign signal_mux_31 = signal_eq_1 ? reject_pc_0 : signal_const_35;
    assign signal_cat_1 = { gnd,
                            pc };
    assign signal_cat_2 = { gnd,
                            pc };
    assign signal_mux_32 = target_fails ? signal_cat_2 : reject_pc_0;
    assign signal_mux_33 = next_fails ? signal_cat_1 : signal_mux_32;
    assign signal_cat_3 = { gnd,
                            pc };
    assign signal_mux_34 = signal_not_22 ? signal_cat_3 : reject_pc_0;
    assign signal_mux_35 = read_done ? signal_mux_34 : reject_pc_0;
    assign signal_mux_36 = signal_lt_45 ? signal_mux_35 : reject_pc_0;
    assign signal_mux_37 = signal_wire_70 ? signal_const_33 : reject_pc_0;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_1 <= signal_mux_37;
        4'b0011:
            signal_cases_1 <= signal_mux_36;
        4'b1010:
            signal_cases_1 <= signal_mux_33;
        4'b1011:
            signal_cases_1 <= signal_mux_31;
        default:
            signal_cases_1 <= reject_pc_0;
        endcase
    end
    assign signal_mux_38 = signal_and_129 ? signal_cat : signal_cases_1;
    assign signal_wire_1 = signal_mux_38;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            reject_pc_0 <= signal_const_33;
        else
            if (signal_wire_71)
                reject_pc_0 <= signal_const_33;
            else
                reject_pc_0 <= signal_wire_1;
    end
    assign signal_const_37 = 1'b0;
    assign signal_mux_39 = signal_eq_1 ? vdd : gnd;
    assign signal_mux_40 = target_fails ? gnd : accepted_0;
    assign signal_mux_41 = next_fails ? gnd : signal_mux_40;
    assign signal_mux_42 = signal_not_22 ? gnd : accepted_0;
    assign signal_mux_43 = read_done ? signal_mux_42 : accepted_0;
    assign signal_mux_44 = signal_lt_45 ? signal_mux_43 : accepted_0;
    assign signal_mux_45 = signal_wire_70 ? gnd : accepted_0;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_2 <= signal_mux_45;
        4'b0011:
            signal_cases_2 <= signal_mux_44;
        4'b1010:
            signal_cases_2 <= signal_mux_41;
        4'b1011:
            signal_cases_2 <= signal_mux_39;
        default:
            signal_cases_2 <= accepted_0;
        endcase
    end
    assign signal_mux_46 = signal_and_129 ? gnd : signal_cases_2;
    assign signal_wire_2 = signal_mux_46;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            accepted_0 <= signal_const_37;
        else
            if (signal_wire_71)
                accepted_0 <= signal_const_37;
            else
                accepted_0 <= signal_wire_2;
    end
    assign signal_mux_47 = signal_eq_1 ? vdd : vdd;
    assign signal_mux_48 = target_fails ? vdd : gnd;
    assign signal_mux_49 = next_fails ? vdd : signal_mux_48;
    assign signal_mux_50 = signal_not_22 ? vdd : gnd;
    assign signal_mux_51 = read_done ? signal_mux_50 : gnd;
    assign signal_mux_52 = signal_lt_45 ? signal_mux_51 : gnd;
    always @* begin
        case (sm)
        4'b0011:
            signal_cases_3 <= signal_mux_52;
        4'b1010:
            signal_cases_3 <= signal_mux_49;
        4'b1011:
            signal_cases_3 <= signal_mux_47;
        default:
            signal_cases_3 <= gnd;
        endcase
    end
    assign signal_mux_53 = signal_and_129 ? vdd : signal_cases_3;
    assign signal_wire_3 = signal_mux_53;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            finished_0 <= signal_const_37;
        else
            if (signal_wire_71)
                finished_0 <= signal_const_37;
            else
                finished_0 <= signal_wire_3;
    end
    assign signal_eq = signal_const_41 == sm;
    assign signal_not_21 = ~ signal_eq;
    assign signal_const_41 = 4'b0000;
    assign signal_eq_1 = ptr == count;
    assign signal_mux_54 = signal_eq_1 ? signal_const_41 : signal_const_41;
    assign signal_mux_55 = signal_eq_7 ? signal_const_43 : signal_const_404;
    assign signal_mux_56 = stored ? signal_const_429 : signal_mux_55;
    assign signal_mux_57 = target_fails ? signal_const_41 : signal_mux_56;
    assign signal_mux_58 = next_fails ? signal_const_41 : signal_mux_57;
    assign signal_mux_59 = stored ? signal_const_429 : signal_const_457;
    assign signal_mux_60 = signal_eq_3 ? signal_const_431 : signal_const_455;
    assign signal_mux_61 = falls_to_next ? signal_mux_59 : signal_mux_60;
    assign signal_mux_62 = signal_eq_7 ? signal_const_43 : signal_const_404;
    always @* begin
        case (purpose)
        3'b000:
            signal_cases_4 <= signal_const_440;
        3'b001:
            signal_cases_4 <= signal_const_431;
        3'b010:
            signal_cases_4 <= signal_const_431;
        3'b011:
            signal_cases_4 <= signal_const_431;
        3'b100:
            signal_cases_4 <= signal_mux_62;
        default:
            signal_cases_4 <= sm;
        endcase
    end
    assign signal_mux_63 = signal_eq_6 ? signal_cases_4 : signal_const_457;
    assign signal_const_43 = 4'b1011;
    assign signal_mux_64 = signal_eq_7 ? signal_const_43 : signal_const_404;
    assign signal_const_431 = 4'b1010;
    always @* begin
        case (purpose)
        3'b000:
            signal_cases_5 <= signal_const_440;
        3'b001:
            signal_cases_5 <= signal_const_431;
        3'b010:
            signal_cases_5 <= signal_const_431;
        3'b011:
            signal_cases_5 <= signal_const_431;
        3'b100:
            signal_cases_5 <= signal_mux_64;
        default:
            signal_cases_5 <= sm;
        endcase
    end
    assign signal_mux_65 = signal_eq_104 ? sm : signal_const_398;
    assign signal_mux_66 = last_word ? signal_mux_65 : sm;
    assign signal_mux_67 = read_done ? signal_mux_66 : sm;
    assign signal_const_398 = 4'b1000;
    assign signal_mux_68 = signal_eq_103 ? sm : signal_const_398;
    assign signal_mux_69 = from_dictionary ? signal_mux_67 : signal_mux_68;
    assign signal_mux_70 = signal_eq_116 ? signal_cases_5 : signal_mux_69;
    assign signal_mux_71 = signal_eq_110 ? signal_const_457 : sm;
    assign signal_mux_72 = read_done ? signal_mux_71 : sm;
    assign signal_const_457 = 4'b0111;
    assign signal_const_429 = 4'b0110;
    assign signal_mux_73 = signal_eq_113 ? signal_const_429 : sm;
    assign signal_mux_74 = read_done ? signal_mux_73 : sm;
    assign signal_mux_75 = signal_not_147 ? signal_const_457 : signal_mux_74;
    assign signal_const_455 = 4'b0101;
    assign signal_mux_76 = signal_eq_5 ? signal_const_440 : signal_const_455;
    assign signal_const_440 = 4'b1001;
    assign signal_mux_77 = is_jump ? signal_mux_76 : signal_const_440;
    assign signal_lt = pc < entry_tag;
    assign signal_not_22 = ~ signal_lt;
    assign signal_mux_78 = signal_not_22 ? signal_const_41 : signal_const_453;
    assign signal_mux_79 = read_done ? signal_mux_78 : sm;
    assign signal_const_453 = 4'b0100;
    assign signal_mux_80 = signal_lt_45 ? signal_mux_79 : signal_const_453;
    assign signal_const_459 = 4'b0011;
    assign signal_mux_81 = signal_eq_115 ? signal_const_459 : sm;
    assign signal_mux_82 = signal_eq_114 ? signal_const_404 : sm;
    assign signal_mux_83 = read_done ? signal_mux_82 : sm;
    assign signal_const_460 = 4'b0001;
    assign signal_mux_84 = signal_wire_70 ? signal_const_460 : sm;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_6 <= signal_mux_84;
        4'b0001:
            signal_cases_6 <= signal_mux_83;
        4'b0010:
            signal_cases_6 <= signal_mux_81;
        4'b0011:
            signal_cases_6 <= signal_mux_80;
        4'b0100:
            signal_cases_6 <= signal_mux_77;
        4'b0101:
            signal_cases_6 <= signal_mux_75;
        4'b0110:
            signal_cases_6 <= signal_mux_72;
        4'b0111:
            signal_cases_6 <= signal_mux_70;
        4'b1000:
            signal_cases_6 <= signal_mux_63;
        4'b1001:
            signal_cases_6 <= signal_mux_61;
        4'b1010:
            signal_cases_6 <= signal_mux_58;
        4'b1011:
            signal_cases_6 <= signal_mux_54;
        default:
            signal_cases_6 <= sm;
        endcase
    end
    assign signal_eq_2 = signal_const_41 == sm;
    assign signal_not_23 = ~ signal_eq_2;
    assign signal_const_47 = 10'b0000000001;
    assign signal_const_48 = 9'b000000000;
    assign signal_const_50 = 7'b0000000;
    assign signal_cat_4 = { signal_const_50,
                            k };
    assign signal_select = signal_cat_6[7:0];
    assign signal_cat_5 = { signal_select,
                            signal_const_37 };
    assign signal_const_52 = 7'b0000001;
    assign signal_sub = index - signal_const_52;
    assign signal_const_53 = 2'b00;
    assign signal_cat_6 = { signal_const_53,
                            signal_sub };
    assign signal_add = signal_cat_6 + signal_cat_5;
    assign signal_add_1 = wide_at + signal_add;
    assign signal_sub_1 = index - signal_const_52;
    assign signal_cat_7 = { signal_const_53,
                            signal_sub_1 };
    assign signal_select_1 = signal_cat_7[7:0];
    assign signal_cat_8 = { signal_select_1,
                            signal_const_37 };
    assign signal_select_2 = signal_cat_10[7:0];
    assign signal_cat_9 = { signal_select_2,
                            signal_const_37 };
    assign signal_const_58 = 8'b00000000;
    assign signal_select_3 = signal_wire_62[7:0];
    assign signal_mux_85 = signal_eq_4 ? wide_count : signal_select_3;
    assign signal_mux_86 = read_done ? signal_mux_85 : wide_count;
    assign signal_mux_87 = signal_wire_70 ? signal_const_58 : wide_count;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_7 <= signal_mux_87;
        4'b0001:
            signal_cases_7 <= signal_mux_86;
        default:
            signal_cases_7 <= wide_count;
        endcase
    end
    assign signal_wire_4 = signal_cases_7;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            wide_count <= signal_const_58;
        else
            if (signal_wire_71)
                wide_count <= signal_const_58;
            else
                wide_count <= signal_wire_4;
    end
    assign signal_cat_10 = { gnd,
                             wide_count };
    assign signal_add_2 = signal_cat_10 + signal_cat_9;
    assign signal_select_4 = signal_cat_12[7:0];
    assign signal_cat_11 = { signal_select_4,
                             signal_const_37 };
    assign signal_cat_12 = { gnd,
                             count };
    assign signal_add_3 = signal_cat_12 + signal_cat_11;
    assign wide_at = entries_at + signal_add_3;
    assign narrow_at = wide_at + signal_add_2;
    assign signal_add_4 = narrow_at + signal_cat_8;
    assign signal_mux_88 = wide ? signal_add_1 : signal_add_4;
    assign interval_at = signal_mux_88 + signal_cat_4;
    assign signal_mux_89 = from_dictionary ? interval_at : signal_const_48;
    assign signal_mux_90 = signal_eq_116 ? signal_const_48 : signal_mux_89;
    assign signal_cat_13 = { signal_const_50,
                             k };
    assign signal_select_5 = signal_cat_15[7:0];
    assign signal_cat_14 = { signal_select_5,
                             signal_const_37 };
    assign signal_mux_91 = stored ? ptr : sel;
    assign signal_mux_92 = target_fails ? sel : signal_mux_91;
    assign signal_mux_93 = next_fails ? sel : signal_mux_92;
    assign signal_mux_94 = stored ? ptr : sel;
    assign signal_mux_95 = falls_to_next ? signal_mux_94 : sel;
    assign signal_mux_96 = signal_eq_113 ? mid : sel;
    assign signal_mux_97 = read_done ? signal_mux_96 : sel;
    assign signal_mux_98 = signal_not_147 ? sel : signal_mux_97;
    assign signal_mux_99 = signal_wire_70 ? signal_const_58 : sel;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_8 <= signal_mux_99;
        4'b0101:
            signal_cases_8 <= signal_mux_98;
        4'b1001:
            signal_cases_8 <= signal_mux_95;
        4'b1010:
            signal_cases_8 <= signal_mux_93;
        default:
            signal_cases_8 <= sel;
        endcase
    end
    assign signal_wire_5 = signal_cases_8;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            sel <= signal_const_58;
        else
            if (signal_wire_71)
                sel <= signal_const_58;
            else
                sel <= signal_wire_5;
    end
    assign signal_cat_15 = { gnd,
                             sel };
    assign signal_add_5 = signal_cat_15 + signal_cat_14;
    assign signal_add_6 = entries_at + signal_add_5;
    assign signal_add_7 = signal_add_6 + signal_cat_13;
    assign signal_select_6 = signal_cat_17[7:0];
    assign signal_cat_16 = { signal_select_6,
                             signal_const_37 };
    assign signal_cat_17 = { gnd,
                             mid };
    assign signal_add_8 = signal_cat_17 + signal_cat_16;
    assign signal_add_9 = entries_at + signal_add_8;
    assign signal_mux_100 = signal_not_147 ? signal_const_48 : signal_add_9;
    assign signal_cat_18 = { signal_const_50,
                             k };
    assign signal_select_7 = signal_cat_20[7:0];
    assign signal_cat_19 = { signal_select_7,
                             signal_const_37 };
    assign signal_cat_20 = { gnd,
                             ptr };
    assign signal_add_10 = signal_cat_20 + signal_cat_19;
    assign signal_const_70 = 9'b000000010;
    assign entries_at = setup$base_0 + signal_const_70;
    assign signal_add_11 = entries_at + signal_add_10;
    assign signal_add_12 = signal_add_11 + signal_cat_18;
    assign signal_mux_101 = signal_lt_45 ? signal_add_12 : signal_const_48;
    assign signal_cat_21 = { signal_const_50,
                             k };
    assign signal_add_13 = setup$base_0 + signal_cat_21;
    always @* begin
        case (sm)
        4'b0001:
            signal_cases_9 <= signal_add_13;
        4'b0011:
            signal_cases_9 <= signal_mux_101;
        4'b0101:
            signal_cases_9 <= signal_mux_100;
        4'b0110:
            signal_cases_9 <= signal_add_7;
        4'b0111:
            signal_cases_9 <= signal_mux_90;
        default:
            signal_cases_9 <= signal_const_48;
        endcase
    end
    assign data_addr = signal_cases_9;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            read_at <= signal_const_48;
        else
            if (signal_wire_71)
                read_at <= signal_const_48;
            else
                read_at <= data_addr;
    end
    assign signal_sub_2 = read_at - setup$base_0;
    assign signal_cat_22 = { gnd,
                             signal_sub_2 };
    assign reach = signal_cat_22 + signal_const_47;
    assign signal_lt_1 = span < reach;
    assign signal_mux_102 = from_dictionary ? vdd : gnd;
    assign signal_mux_103 = signal_eq_116 ? gnd : signal_mux_102;
    assign signal_mux_104 = signal_not_147 ? gnd : vdd;
    assign signal_mux_105 = stored ? ptr : signal_add_14;
    assign signal_mux_106 = target_fails ? ptr : signal_mux_105;
    assign signal_mux_107 = next_fails ? ptr : signal_mux_106;
    always @* begin
        case (purpose)
        3'b100:
            signal_cases_10 <= signal_add_14;
        default:
            signal_cases_10 <= ptr;
        endcase
    end
    assign signal_mux_108 = signal_eq_6 ? signal_cases_10 : ptr;
    assign signal_cat_23 = { signal_const_50,
                             stored };
    assign signal_add_14 = ptr + signal_cat_23;
    always @* begin
        case (purpose)
        3'b100:
            signal_cases_11 <= signal_add_14;
        default:
            signal_cases_11 <= ptr;
        endcase
    end
    assign signal_const_78 = 3'b101;
    assign signal_const_79 = 3'b000;
    assign signal_mux_109 = stored ? field : signal_const_79;
    assign signal_mux_110 = falls_to_next ? signal_mux_109 : field;
    assign signal_const_82 = 3'b001;
    assign signal_add_15 = field + signal_const_82;
    assign signal_add_16 = field + signal_const_82;
    assign signal_mux_111 = signal_eq_104 ? signal_add_16 : field;
    assign signal_mux_112 = last_word ? signal_mux_111 : field;
    assign signal_mux_113 = read_done ? signal_mux_112 : field;
    assign signal_add_17 = field + signal_const_82;
    assign signal_mux_114 = signal_eq_103 ? signal_add_17 : field;
    assign signal_mux_115 = from_dictionary ? signal_mux_113 : signal_mux_114;
    assign signal_mux_116 = signal_eq_116 ? field : signal_mux_115;
    assign signal_mux_117 = signal_eq_110 ? signal_const_79 : field;
    assign signal_mux_118 = read_done ? signal_mux_117 : field;
    assign signal_mux_119 = signal_eq_3 ? lo : signal_const_58;
    assign signal_mux_120 = falls_to_next ? lo : signal_mux_119;
    assign signal_const_90 = 8'b00000001;
    assign signal_eq_3 = following == signal_const_48;
    assign signal_mux_121 = signal_eq_3 ? hi : count;
    assign signal_mux_122 = falls_to_next ? hi : signal_mux_121;
    assign signal_mux_123 = signal_lt_2 ? hi : mid;
    assign signal_mux_124 = signal_eq_113 ? hi : signal_mux_123;
    assign signal_mux_125 = read_done ? signal_mux_124 : hi;
    assign signal_mux_126 = signal_not_147 ? hi : signal_mux_125;
    assign signal_select_8 = signal_wire_62[7:0];
    assign signal_eq_4 = k == signal_const_53;
    assign signal_mux_127 = signal_eq_4 ? signal_select_8 : count;
    assign signal_mux_128 = read_done ? signal_mux_127 : count;
    assign signal_mux_129 = signal_wire_70 ? signal_const_58 : count;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_12 <= signal_mux_129;
        4'b0001:
            signal_cases_12 <= signal_mux_128;
        default:
            signal_cases_12 <= count;
        endcase
    end
    assign signal_wire_6 = signal_cases_12;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            count <= signal_const_58;
        else
            if (signal_wire_71)
                count <= signal_const_58;
            else
                count <= signal_wire_6;
    end
    assign signal_mux_130 = signal_eq_5 ? hi : count;
    assign signal_mux_131 = is_jump ? signal_mux_130 : hi;
    assign signal_mux_132 = signal_wire_70 ? signal_const_58 : hi;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_13 <= signal_mux_132;
        4'b0100:
            signal_cases_13 <= signal_mux_131;
        4'b0101:
            signal_cases_13 <= signal_mux_126;
        4'b1001:
            signal_cases_13 <= signal_mux_122;
        default:
            signal_cases_13 <= hi;
        endcase
    end
    assign signal_wire_7 = signal_cases_13;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            hi <= signal_const_58;
        else
            if (signal_wire_71)
                hi <= signal_const_58;
            else
                hi <= signal_wire_7;
    end
    assign signal_cat_24 = { gnd,
                             hi };
    assign signal_cat_25 = { gnd,
                             lo };
    assign signal_add_18 = signal_cat_25 + signal_cat_24;
    assign signal_select_9 = signal_add_18[8:1];
    assign signal_cat_26 = { signal_const_37,
                             signal_select_9 };
    assign mid = signal_cat_26[7:0];
    assign signal_add_19 = mid + signal_const_90;
    assign signal_lt_2 = entry_tag < key;
    assign signal_mux_133 = signal_lt_2 ? signal_add_19 : lo;
    assign signal_mux_134 = signal_eq_113 ? lo : signal_mux_133;
    assign signal_mux_135 = read_done ? signal_mux_134 : lo;
    assign signal_mux_136 = signal_not_147 ? lo : signal_mux_135;
    assign signal_eq_5 = jump_target == signal_const_48;
    assign signal_mux_137 = signal_eq_5 ? lo : signal_const_58;
    assign signal_const_103 = 16'b0000000000000000;
    assign signal_wire_8 = program_word;
    assign signal_const_104 = 2'b01;
    assign signal_mux_138 = signal_eq_7 ? k : signal_const_53;
    assign signal_mux_139 = stored ? signal_const_53 : signal_mux_138;
    assign signal_mux_140 = target_fails ? k : signal_mux_139;
    assign signal_mux_141 = next_fails ? k : signal_mux_140;
    assign signal_mux_142 = stored ? signal_const_53 : signal_const_53;
    assign signal_mux_143 = falls_to_next ? signal_mux_142 : k;
    assign signal_mux_144 = signal_eq_7 ? k : signal_const_53;
    always @* begin
        case (purpose)
        3'b100:
            signal_cases_14 <= signal_mux_144;
        default:
            signal_cases_14 <= k;
        endcase
    end
    assign signal_mux_145 = signal_eq_6 ? signal_cases_14 : k;
    assign signal_mux_146 = signal_eq_7 ? k : signal_const_53;
    always @* begin
        case (purpose)
        3'b100:
            signal_cases_15 <= signal_mux_146;
        default:
            signal_cases_15 <= k;
        endcase
    end
    assign signal_add_20 = k + signal_const_104;
    assign signal_mux_147 = last_word ? signal_const_53 : signal_add_20;
    assign signal_mux_148 = read_done ? signal_mux_147 : k;
    assign signal_mux_149 = from_dictionary ? signal_mux_148 : k;
    assign signal_mux_150 = signal_eq_116 ? signal_cases_15 : signal_mux_149;
    assign signal_add_21 = k + signal_const_104;
    assign signal_mux_151 = signal_eq_110 ? signal_const_53 : signal_add_21;
    assign signal_mux_152 = read_done ? signal_mux_151 : k;
    assign signal_wire_9 = config$wrap_bottom;
    assign signal_const_119 = 9'b000000001;
    assign signal_add_22 = pc + signal_const_119;
    assign signal_wire_10 = config$wrap_top;
    assign signal_mux_153 = signal_eq_7 ? pc : signal_select_10;
    assign signal_mux_154 = stored ? pc : signal_mux_153;
    assign signal_mux_155 = target_fails ? pc : signal_mux_154;
    assign signal_mux_156 = next_fails ? pc : signal_mux_155;
    assign signal_mux_157 = signal_eq_7 ? pc : signal_select_10;
    always @* begin
        case (purpose)
        3'b100:
            signal_cases_16 <= signal_mux_157;
        default:
            signal_cases_16 <= pc;
        endcase
    end
    assign signal_const_122 = 3'b100;
    assign signal_eq_6 = field == signal_const_122;
    assign signal_mux_158 = signal_eq_6 ? signal_cases_16 : pc;
    assign signal_select_10 = next_pc[8:0];
    assign signal_const_123 = 9'b111111111;
    assign signal_eq_7 = pc == signal_const_123;
    assign signal_mux_159 = signal_eq_7 ? pc : signal_select_10;
    assign signal_mux_160 = stored ? signal_const_122 : purpose;
    assign signal_mux_161 = target_fails ? purpose : signal_mux_160;
    always @* begin
        case (field)
        3'b100:
            signal_cases_17 <= signal_const_37;
        default:
            signal_cases_17 <= failed_next$edge_b;
        endcase
    end
    assign signal_mux_162 = signal_eq_95 ? failed_next$edge_b : signal_cases_17;
    assign signal_mux_163 = signal_eq_115 ? gnd : failed_next$edge_b;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_18 <= signal_mux_163;
        4'b1000:
            signal_cases_18 <= signal_mux_162;
        default:
            signal_cases_18 <= failed_next$edge_b;
        endcase
    end
    assign signal_wire_11 = signal_cases_18;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_next$edge_b <= signal_const_37;
        else
            failed_next$edge_b <= signal_wire_11;
    end
    assign signal_not_24 = ~ failed_next$edge_b;
    always @* begin
        case (field)
        3'b100:
            signal_cases_19 <= signal_const_37;
        default:
            signal_cases_19 <= failed_next$edge_a;
        endcase
    end
    assign signal_mux_164 = signal_eq_95 ? failed_next$edge_a : signal_cases_19;
    assign signal_mux_165 = signal_eq_115 ? gnd : failed_next$edge_a;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_20 <= signal_mux_165;
        4'b1000:
            signal_cases_20 <= signal_mux_164;
        default:
            signal_cases_20 <= failed_next$edge_a;
        endcase
    end
    assign signal_wire_12 = signal_cases_20;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_next$edge_a <= signal_const_37;
        else
            failed_next$edge_a <= signal_wire_12;
    end
    assign signal_not_25 = ~ failed_next$edge_a;
    assign signal_not_26 = ~ way$awaiting;
    always @* begin
        case (field)
        3'b100:
            signal_cases_21 <= signal_not_26;
        default:
            signal_cases_21 <= failed_next$awaiting;
        endcase
    end
    assign signal_mux_166 = signal_eq_95 ? failed_next$awaiting : signal_cases_21;
    assign signal_mux_167 = signal_eq_115 ? gnd : failed_next$awaiting;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_22 <= signal_mux_167;
        4'b1000:
            signal_cases_22 <= signal_mux_166;
        default:
            signal_cases_22 <= failed_next$awaiting;
        endcase
    end
    assign signal_wire_13 = signal_cases_22;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_next$awaiting <= signal_const_37;
        else
            failed_next$awaiting <= signal_wire_13;
    end
    assign signal_not_27 = ~ failed_next$awaiting;
    assign signal_not_28 = ~ way$captured;
    always @* begin
        case (field)
        3'b100:
            signal_cases_23 <= signal_not_28;
        default:
            signal_cases_23 <= failed_next$captured;
        endcase
    end
    assign signal_mux_168 = signal_eq_95 ? failed_next$captured : signal_cases_23;
    assign signal_mux_169 = signal_eq_115 ? gnd : failed_next$captured;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_24 <= signal_mux_169;
        4'b1000:
            signal_cases_24 <= signal_mux_168;
        default:
            signal_cases_24 <= failed_next$captured;
        endcase
    end
    assign signal_wire_14 = signal_cases_24;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_next$captured <= signal_const_37;
        else
            failed_next$captured <= signal_wire_14;
    end
    assign signal_not_29 = ~ failed_next$captured;
    assign signal_not_30 = ~ way$arm;
    always @* begin
        case (field)
        3'b001:
            signal_cases_25 <= signal_not_30;
        default:
            signal_cases_25 <= failed_next$arm;
        endcase
    end
    assign signal_mux_170 = signal_eq_95 ? failed_next$arm : signal_cases_25;
    assign signal_mux_171 = signal_eq_115 ? gnd : failed_next$arm;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_26 <= signal_mux_171;
        4'b1000:
            signal_cases_26 <= signal_mux_170;
        default:
            signal_cases_26 <= failed_next$arm;
        endcase
    end
    assign signal_wire_15 = signal_cases_26;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_next$arm <= signal_const_37;
        else
            failed_next$arm <= signal_wire_15;
    end
    assign signal_not_31 = ~ failed_next$arm;
    assign signal_not_32 = ~ way$y;
    always @* begin
        case (field)
        3'b100:
            signal_cases_27 <= signal_not_32;
        default:
            signal_cases_27 <= failed_next$y;
        endcase
    end
    assign signal_mux_172 = signal_eq_95 ? failed_next$y : signal_cases_27;
    assign signal_mux_173 = signal_eq_115 ? gnd : failed_next$y;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_28 <= signal_mux_173;
        4'b1000:
            signal_cases_28 <= signal_mux_172;
        default:
            signal_cases_28 <= failed_next$y;
        endcase
    end
    assign signal_wire_16 = signal_cases_28;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_next$y <= signal_const_37;
        else
            failed_next$y <= signal_wire_16;
    end
    assign signal_not_33 = ~ failed_next$y;
    assign signal_not_34 = ~ way$x;
    always @* begin
        case (field)
        3'b011:
            signal_cases_29 <= signal_not_34;
        default:
            signal_cases_29 <= failed_next$x;
        endcase
    end
    assign signal_mux_174 = signal_eq_95 ? failed_next$x : signal_cases_29;
    assign signal_mux_175 = signal_eq_115 ? gnd : failed_next$x;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_30 <= signal_mux_175;
        4'b1000:
            signal_cases_30 <= signal_mux_174;
        default:
            signal_cases_30 <= failed_next$x;
        endcase
    end
    assign signal_wire_17 = signal_cases_30;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_next$x <= signal_const_37;
        else
            failed_next$x <= signal_wire_17;
    end
    assign signal_not_35 = ~ failed_next$x;
    assign signal_not_36 = ~ way$period;
    always @* begin
        case (field)
        3'b010:
            signal_cases_31 <= signal_not_36;
        default:
            signal_cases_31 <= failed_next$period;
        endcase
    end
    assign signal_mux_176 = signal_eq_95 ? failed_next$period : signal_cases_31;
    assign signal_mux_177 = signal_eq_115 ? gnd : failed_next$period;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_32 <= signal_mux_177;
        4'b1000:
            signal_cases_32 <= signal_mux_176;
        default:
            signal_cases_32 <= failed_next$period;
        endcase
    end
    assign signal_wire_18 = signal_cases_32;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_next$period <= signal_const_37;
        else
            failed_next$period <= signal_wire_18;
    end
    assign signal_not_37 = ~ failed_next$period;
    always @* begin
        case (field)
        3'b100:
            signal_cases_33 <= signal_const_37;
        default:
            signal_cases_33 <= failed_next$offset;
        endcase
    end
    assign signal_mux_178 = signal_eq_95 ? failed_next$offset : signal_cases_33;
    assign signal_mux_179 = signal_eq_115 ? gnd : failed_next$offset;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_34 <= signal_mux_179;
        4'b1000:
            signal_cases_34 <= signal_mux_178;
        default:
            signal_cases_34 <= failed_next$offset;
        endcase
    end
    assign signal_wire_19 = signal_cases_34;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_next$offset <= signal_const_37;
        else
            failed_next$offset <= signal_wire_19;
    end
    assign signal_not_38 = ~ failed_next$offset;
    assign signal_not_39 = ~ way$phase;
    always @* begin
        case (field)
        3'b000:
            signal_cases_35 <= signal_not_39;
        default:
            signal_cases_35 <= failed_next$phase;
        endcase
    end
    assign signal_mux_180 = signal_eq_95 ? failed_next$phase : signal_cases_35;
    assign signal_mux_181 = signal_eq_115 ? gnd : failed_next$phase;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_36 <= signal_mux_181;
        4'b1000:
            signal_cases_36 <= signal_mux_180;
        default:
            signal_cases_36 <= failed_next$phase;
        endcase
    end
    assign signal_wire_20 = signal_cases_36;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_next$phase <= signal_const_37;
        else
            failed_next$phase <= signal_wire_20;
    end
    assign signal_not_40 = ~ failed_next$phase;
    assign signal_select_11 = row$phase_hi[22:0];
    assign signal_select_12 = row$phase_hi[23:23];
    assign signal_not_41 = ~ signal_select_12;
    assign signal_cat_27 = { signal_not_41,
                             signal_select_11 };
    assign signal_const_144 = 24'b100000000000000000000000;
    assign signal_lt_3 = signal_const_144 < signal_cat_27;
    assign signal_not_42 = ~ signal_lt_3;
    assign signal_not_43 = ~ word_class_17;
    assign signal_eq_8 = signal_select_71 == signal_const_460;
    assign signal_const_147 = 3'b111;
    assign signal_eq_9 = signal_select_88 == signal_const_147;
    assign signal_and = signal_eq_9 & signal_eq_8;
    assign signal_select_13 = word[3:0];
    assign signal_lt_4 = signal_select_13 < signal_const_431;
    assign signal_select_14 = word[7:4];
    assign signal_eq_10 = signal_select_14 == signal_const_41;
    assign signal_and_1 = signal_eq_10 & signal_lt_4;
    assign signal_lt_5 = signal_select_73 < signal_const_78;
    assign signal_not_44 = ~ signal_select_74;
    assign signal_or_19 = signal_not_44 | signal_lt_5;
    assign signal_const_151 = 2'b11;
    assign signal_lt_6 = signal_select_75 < signal_const_151;
    assign signal_and_2 = signal_lt_6 & signal_or_19;
    assign signal_lt_7 = signal_select_50 < signal_const_78;
    assign signal_lt_8 = signal_select_79 < signal_const_151;
    assign signal_lt_9 = signal_const_23 < signal_select_15;
    assign signal_not_45 = ~ signal_lt_9;
    assign signal_select_15 = word[4:0];
    assign signal_lt_10 = signal_select_15 < signal_const_5;
    assign signal_not_46 = ~ signal_lt_10;
    assign signal_and_3 = signal_not_46 & signal_not_45;
    assign signal_eq_11 = signal_select_70 == signal_const;
    assign signal_eq_12 = signal_select_70 == signal_const;
    assign signal_const_158 = 6'b100000;
    assign signal_cat_28 = { gnd,
                             signal_select_70 };
    assign signal_lt_11 = signal_cat_28 < signal_const_158;
    assign signal_cat_29 = { gnd,
                             signal_select_70 };
    assign signal_lt_12 = signal_cat_29 < signal_const_158;
    always @* begin
        case (signal_select_81)
        0:
            signal_mux_182 <= signal_lt_12;
        1:
            signal_mux_182 <= signal_lt_11;
        2:
            signal_mux_182 <= signal_eq_12;
        default:
            signal_mux_182 <= signal_eq_11;
        endcase
    end
    assign signal_const_160 = 4'b1100;
    assign signal_select_16 = word[12:9];
    assign signal_lt_13 = signal_select_16 < signal_const_160;
    always @* begin
        case (signal_select_88)
        0:
            signal_mux_183 <= signal_lt_13;
        1:
            signal_mux_183 <= signal_mux_182;
        2:
            signal_mux_183 <= signal_and_3;
        3:
            signal_mux_183 <= signal_and_3;
        4:
            signal_mux_183 <= signal_lt_8;
        5:
            signal_mux_183 <= signal_lt_7;
        6:
            signal_mux_183 <= signal_and_2;
        default:
            signal_mux_183 <= signal_and_1;
        endcase
    end
    assign signal_not_47 = ~ signal_mux_183;
    assign signal_or_20 = signal_not_47 | signal_and;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class <= signal_const_37;
        else
            word_class <= signal_or_20;
    end
    assign signal_not_48 = ~ word_class;
    assign signal_lt_14 = row$arm_hi < row$arm_lo;
    assign signal_lt_15 = row$y_hi < row$y_lo;
    assign signal_lt_16 = row$x_hi < row$x_lo;
    assign signal_lt_17 = row$period_hi < row$period_lo;
    assign signal_select_17 = row$phase_lo[22:0];
    assign signal_select_18 = row$phase_lo[23:23];
    assign signal_not_49 = ~ signal_select_18;
    assign signal_cat_30 = { signal_not_49,
                             signal_select_17 };
    assign signal_select_19 = row$phase_hi[22:0];
    assign signal_const_161 = 24'b000000000000000000000000;
    assign signal_mux_184 = falls_to_next ? fell$phase_hi : signal_const_161;
    assign signal_mux_185 = stored ? row$phase_hi : signal_mux_184;
    assign signal_mux_186 = target_fails ? row$phase_hi : signal_mux_185;
    assign signal_mux_187 = next_fails ? row$phase_hi : signal_mux_186;
    assign signal_const_162 = 48'b000000000000000000000000000000000000000000000000;
    assign signal_mux_188 = read_done ? shifted : acc;
    assign signal_const_163 = 48'b000000000000000000000000000000001111111111111111;
    assign signal_const_166 = 48'b000000000000000000000000111111111111111111111111;
    assign signal_const_167 = 48'b100000000000000000000000011111111111111111111111;
    always @* begin
        case (field)
        0:
            signal_mux_189 <= signal_const_167;
        1:
            signal_mux_189 <= signal_const_166;
        2:
            signal_mux_189 <= signal_const_163;
        3:
            signal_mux_189 <= signal_const_163;
        default:
            signal_mux_189 <= signal_const_163;
        endcase
    end
    assign signal_cat_31 = { fell$y_lo,
                             fell$y_hi };
    assign signal_cat_32 = { signal_const_103,
                             signal_cat_31 };
    assign signal_cat_33 = { fell$x_lo,
                             fell$x_hi };
    assign signal_cat_34 = { signal_const_103,
                             signal_cat_33 };
    assign signal_cat_35 = { fell$period_lo,
                             fell$period_hi };
    assign signal_cat_36 = { signal_const_103,
                             signal_cat_35 };
    assign signal_cat_37 = { fell$arm_lo,
                             fell$arm_hi };
    assign signal_select_20 = signal_add_23[23:0];
    assign signal_const_171 = 24'b011111111111111111111111;
    assign signal_mux_190 = signal_and_5 ? signal_select_20 : signal_const_171;
    assign fell$phase_hi = signal_and_114 ? signal_mux_190 : signal_const_161;
    assign signal_select_21 = signal_add_25[23:0];
    assign signal_select_22 = signal_add_23[24:0];
    assign signal_select_23 = signal_add_23[25:25];
    assign signal_not_50 = ~ signal_select_23;
    assign signal_cat_38 = { signal_not_50,
                             signal_select_22 };
    assign signal_const_174 = 26'b10011111111111111111111111;
    assign signal_lt_18 = signal_const_174 < signal_cat_38;
    assign signal_not_51 = ~ signal_lt_18;
    assign signal_const_175 = 26'b01100000000000000000000000;
    assign signal_select_24 = signal_add_25[24:0];
    assign signal_select_25 = signal_add_25[25:25];
    assign signal_not_52 = ~ signal_select_25;
    assign signal_cat_39 = { signal_not_52,
                             signal_select_24 };
    assign signal_lt_19 = signal_cat_39 < signal_const_175;
    assign signal_not_53 = ~ signal_lt_19;
    assign signal_and_4 = signal_or_55 & signal_not_53;
    assign signal_and_5 = signal_and_4 & signal_not_51;
    assign signal_mux_191 = signal_and_5 ? signal_select_21 : signal_const_144;
    assign signal_eq_13 = row$x_lo == signal_const_103;
    assign signal_eq_14 = row$y_lo == signal_const_103;
    assign signal_lt_20 = row$x_hi < row$y_lo;
    assign signal_not_54 = ~ signal_lt_20;
    assign signal_const_179 = 16'b0000000000000001;
    assign signal_sub_3 = row$y_hi - signal_const_179;
    assign signal_mux_192 = signal_eq_94 ? signal_sub_3 : signal_const_278;
    assign signal_mux_193 = signal_and_25 ? signal_mux_332 : row$y_hi;
    assign signal_mux_194 = word_class_24 ? signal_mux_192 : signal_mux_193;
    assign signal_mux_195 = word_class_1 ? word_class_5 : signal_mux_194;
    assign signal_mux_196 = signal_not_106 ? signal_mux_195 : signal_const_278;
    assign fell$y_hi = signal_and_114 ? signal_mux_196 : signal_const_103;
    assign signal_mux_197 = falls_to_next ? fell$y_hi : signal_const_103;
    assign signal_mux_198 = stored ? row$y_hi : signal_mux_197;
    always @* begin
        case (field)
        3'b100:
            signal_cases_37 <= signal_const_37;
        default:
            signal_cases_37 <= failed_target$edge_b;
        endcase
    end
    assign signal_mux_199 = signal_eq_95 ? signal_cases_37 : failed_target$edge_b;
    assign signal_mux_200 = signal_eq_115 ? gnd : failed_target$edge_b;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_38 <= signal_mux_200;
        4'b1000:
            signal_cases_38 <= signal_mux_199;
        default:
            signal_cases_38 <= failed_target$edge_b;
        endcase
    end
    assign signal_wire_21 = signal_cases_38;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_target$edge_b <= signal_const_37;
        else
            failed_target$edge_b <= signal_wire_21;
    end
    assign signal_not_55 = ~ failed_target$edge_b;
    always @* begin
        case (field)
        3'b100:
            signal_cases_39 <= signal_const_37;
        default:
            signal_cases_39 <= failed_target$edge_a;
        endcase
    end
    assign signal_mux_201 = signal_eq_95 ? signal_cases_39 : failed_target$edge_a;
    assign signal_mux_202 = signal_eq_115 ? gnd : failed_target$edge_a;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_40 <= signal_mux_202;
        4'b1000:
            signal_cases_40 <= signal_mux_201;
        default:
            signal_cases_40 <= failed_target$edge_a;
        endcase
    end
    assign signal_wire_22 = signal_cases_40;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_target$edge_a <= signal_const_37;
        else
            failed_target$edge_a <= signal_wire_22;
    end
    assign signal_not_56 = ~ failed_target$edge_a;
    assign signal_not_57 = ~ signal_and_24;
    assign signal_or_21 = signal_not_57 | signal_or_22;
    assign held$awaiting = signal_select_92[35:35];
    assign signal_wire_23 = fell$awaiting;
    assign signal_eq_15 = signal_const_270 == source;
    assign signal_and_6 = signal_eq_15 & signal_wire_23;
    assign signal_eq_16 = signal_const_53 == source;
    assign checked_awaiting = signal_eq_16 ? held$awaiting : signal_and_6;
    assign signal_not_58 = ~ checked_awaiting;
    assign signal_or_22 = signal_not_58 | signal_mux_418;
    assign signal_not_59 = ~ signal_and_99;
    assign signal_or_23 = signal_not_59 | signal_or_22;
    assign way$awaiting = signal_or_23 & signal_or_21;
    assign signal_not_60 = ~ way$awaiting;
    always @* begin
        case (field)
        3'b100:
            signal_cases_41 <= signal_not_60;
        default:
            signal_cases_41 <= failed_target$awaiting;
        endcase
    end
    assign signal_mux_203 = signal_eq_95 ? signal_cases_41 : failed_target$awaiting;
    assign signal_mux_204 = signal_eq_115 ? gnd : failed_target$awaiting;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_42 <= signal_mux_204;
        4'b1000:
            signal_cases_42 <= signal_mux_203;
        default:
            signal_cases_42 <= failed_target$awaiting;
        endcase
    end
    assign signal_wire_24 = signal_cases_42;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_target$awaiting <= signal_const_37;
        else
            failed_target$awaiting <= signal_wire_24;
    end
    assign signal_not_61 = ~ failed_target$awaiting;
    assign signal_not_62 = ~ signal_and_24;
    assign signal_or_24 = signal_not_62 | signal_or_25;
    assign held$captured = signal_select_92[36:36];
    assign signal_wire_25 = fell$captured;
    assign signal_eq_17 = signal_const_270 == source;
    assign signal_and_7 = signal_eq_17 & signal_wire_25;
    assign signal_eq_18 = signal_const_53 == source;
    assign checked_captured = signal_eq_18 ? held$captured : signal_and_7;
    assign signal_not_63 = ~ checked_captured;
    assign signal_or_25 = signal_not_63 | signal_mux_427;
    assign signal_not_64 = ~ signal_and_99;
    assign signal_or_26 = signal_not_64 | signal_or_25;
    assign way$captured = signal_or_26 & signal_or_24;
    assign signal_not_65 = ~ way$captured;
    always @* begin
        case (field)
        3'b100:
            signal_cases_43 <= signal_not_65;
        default:
            signal_cases_43 <= failed_target$captured;
        endcase
    end
    assign signal_mux_205 = signal_eq_95 ? signal_cases_43 : failed_target$captured;
    assign signal_mux_206 = signal_eq_115 ? gnd : failed_target$captured;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_44 <= signal_mux_206;
        4'b1000:
            signal_cases_44 <= signal_mux_205;
        default:
            signal_cases_44 <= failed_target$captured;
        endcase
    end
    assign signal_wire_26 = signal_cases_44;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_target$captured <= signal_const_37;
        else
            failed_target$captured <= signal_wire_26;
    end
    assign signal_not_66 = ~ failed_target$captured;
    assign signal_not_67 = ~ signal_and_24;
    assign signal_or_27 = signal_not_67 | signal_or_28;
    assign signal_cat_40 = { signal_const_53,
                             signal_select_82 };
    assign signal_lt_21 = signal_cat_40 < signal_mux_403;
    assign signal_not_68 = ~ signal_lt_21;
    assign signal_cat_41 = { signal_const_53,
                             signal_select_84 };
    assign signal_lt_22 = signal_mux_371 < signal_cat_41;
    assign signal_not_69 = ~ signal_lt_22;
    assign signal_and_8 = signal_or_45 & signal_not_69;
    assign signal_and_9 = signal_and_8 & signal_not_68;
    assign signal_const_190 = 24'b111111111111111111111111;
    assign signal_eq_19 = signal_select_82 == signal_const_190;
    assign signal_eq_20 = signal_select_84 == signal_const_161;
    assign signal_and_10 = signal_eq_20 & signal_eq_19;
    assign signal_or_28 = signal_and_10 | signal_and_9;
    assign signal_not_70 = ~ signal_and_99;
    assign signal_or_29 = signal_not_70 | signal_or_28;
    assign way$arm = signal_or_29 & signal_or_27;
    assign signal_not_71 = ~ way$arm;
    always @* begin
        case (field)
        3'b001:
            signal_cases_45 <= signal_not_71;
        default:
            signal_cases_45 <= failed_target$arm;
        endcase
    end
    assign signal_mux_207 = signal_eq_95 ? signal_cases_45 : failed_target$arm;
    assign signal_mux_208 = signal_eq_115 ? gnd : failed_target$arm;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_46 <= signal_mux_208;
        4'b1000:
            signal_cases_46 <= signal_mux_207;
        default:
            signal_cases_46 <= failed_target$arm;
        endcase
    end
    assign signal_wire_27 = signal_cases_46;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_target$arm <= signal_const_37;
        else
            failed_target$arm <= signal_wire_27;
    end
    assign signal_not_72 = ~ failed_target$arm;
    assign signal_not_73 = ~ signal_and_24;
    assign signal_or_30 = signal_not_73 | signal_mux_218;
    assign signal_eq_21 = signal_select_26 == signal_const_278;
    assign signal_eq_22 = signal_select_27 == signal_const_103;
    assign signal_and_11 = signal_eq_22 & signal_eq_21;
    assign signal_sub_4 = row$y_hi - signal_const_179;
    assign signal_mux_209 = signal_eq_94 ? signal_sub_4 : signal_const_278;
    assign signal_mux_210 = signal_and_12 ? signal_mux_332 : row$y_hi;
    assign signal_mux_211 = word_class_24 ? signal_mux_209 : signal_mux_210;
    assign signal_mux_212 = word_class_1 ? word_class_5 : signal_mux_211;
    assign signal_lt_23 = signal_select_26 < signal_mux_212;
    assign signal_not_74 = ~ signal_lt_23;
    assign signal_sub_5 = row$y_lo - signal_const_179;
    assign signal_eq_23 = row$y_lo == signal_const_103;
    assign signal_mux_213 = signal_eq_23 ? signal_const_103 : signal_sub_5;
    assign signal_mux_214 = signal_eq_94 ? signal_mux_213 : signal_const_278;
    assign signal_not_75 = ~ signal_eq_94;
    assign signal_and_12 = signal_not_75 & word_class_23;
    assign signal_mux_215 = signal_and_12 ? signal_mux_279 : row$y_lo;
    assign signal_mux_216 = word_class_24 ? signal_mux_214 : signal_mux_215;
    assign signal_mux_217 = word_class_1 ? word_class_5 : signal_mux_216;
    assign signal_lt_24 = signal_mux_217 < signal_select_27;
    assign signal_not_76 = ~ signal_lt_24;
    assign signal_and_13 = signal_not_76 & signal_not_74;
    assign signal_mux_218 = word_class_2 ? signal_and_11 : signal_and_13;
    assign signal_not_77 = ~ signal_and_99;
    assign signal_or_31 = signal_not_77 | signal_mux_218;
    assign way$y = signal_or_31 & signal_or_30;
    assign signal_not_78 = ~ way$y;
    always @* begin
        case (field)
        3'b100:
            signal_cases_47 <= signal_not_78;
        default:
            signal_cases_47 <= failed_target$y;
        endcase
    end
    assign signal_mux_219 = signal_eq_95 ? signal_cases_47 : failed_target$y;
    assign signal_mux_220 = signal_eq_115 ? gnd : failed_target$y;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_48 <= signal_mux_220;
        4'b1000:
            signal_cases_48 <= signal_mux_219;
        default:
            signal_cases_48 <= failed_target$y;
        endcase
    end
    assign signal_wire_28 = signal_cases_48;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_target$y <= signal_const_37;
        else
            failed_target$y <= signal_wire_28;
    end
    assign signal_not_79 = ~ failed_target$y;
    assign signal_not_80 = ~ signal_and_24;
    assign signal_or_32 = signal_not_80 | signal_mux_230;
    assign signal_eq_24 = signal_select_26 == signal_const_278;
    assign signal_eq_25 = signal_select_27 == signal_const_103;
    assign signal_and_14 = signal_eq_25 & signal_eq_24;
    assign signal_sub_6 = row$x_hi - signal_const_179;
    assign signal_mux_221 = signal_eq_94 ? signal_sub_6 : signal_const_278;
    assign signal_mux_222 = signal_and_15 ? signal_mux_332 : row$x_hi;
    assign signal_mux_223 = word_class_25 ? signal_mux_221 : signal_mux_222;
    assign signal_mux_224 = word_class_6 ? word_class_5 : signal_mux_223;
    assign signal_lt_25 = signal_select_26 < signal_mux_224;
    assign signal_not_81 = ~ signal_lt_25;
    assign signal_sub_7 = row$x_lo - signal_const_179;
    assign signal_eq_26 = row$x_lo == signal_const_103;
    assign signal_mux_225 = signal_eq_26 ? signal_const_103 : signal_sub_7;
    assign signal_mux_226 = signal_eq_94 ? signal_mux_225 : signal_const_278;
    assign signal_not_82 = ~ signal_eq_94;
    assign signal_and_15 = signal_not_82 & word_class_23;
    assign signal_mux_227 = signal_and_15 ? signal_mux_279 : row$x_lo;
    assign signal_mux_228 = word_class_25 ? signal_mux_226 : signal_mux_227;
    assign signal_mux_229 = word_class_6 ? word_class_5 : signal_mux_228;
    assign signal_lt_26 = signal_mux_229 < signal_select_27;
    assign signal_not_83 = ~ signal_lt_26;
    assign signal_and_16 = signal_not_83 & signal_not_81;
    assign signal_mux_230 = word_class_7 ? signal_and_14 : signal_and_16;
    assign signal_not_84 = ~ signal_and_99;
    assign signal_or_33 = signal_not_84 | signal_mux_230;
    assign way$x = signal_or_33 & signal_or_32;
    assign signal_not_85 = ~ way$x;
    always @* begin
        case (field)
        3'b011:
            signal_cases_49 <= signal_not_85;
        default:
            signal_cases_49 <= failed_target$x;
        endcase
    end
    assign signal_mux_231 = signal_eq_95 ? signal_cases_49 : failed_target$x;
    assign signal_mux_232 = signal_eq_115 ? gnd : failed_target$x;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_50 <= signal_mux_232;
        4'b1000:
            signal_cases_50 <= signal_mux_231;
        default:
            signal_cases_50 <= failed_target$x;
        endcase
    end
    assign signal_wire_29 = signal_cases_50;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_target$x <= signal_const_37;
        else
            failed_target$x <= signal_wire_29;
    end
    assign signal_not_86 = ~ failed_target$x;
    assign signal_not_87 = ~ signal_and_24;
    assign signal_or_34 = signal_not_87 | signal_mux_233;
    assign signal_eq_27 = signal_select_26 == signal_const_278;
    assign signal_eq_28 = signal_select_27 == signal_const_103;
    assign signal_and_17 = signal_eq_28 & signal_eq_27;
    assign signal_select_26 = acc[15:0];
    assign signal_lt_27 = signal_select_26 < signal_mux_316;
    assign signal_not_88 = ~ signal_lt_27;
    assign signal_select_27 = acc[31:16];
    assign signal_lt_28 = signal_mux_243 < signal_select_27;
    assign signal_not_89 = ~ signal_lt_28;
    assign signal_and_18 = signal_not_89 & signal_not_88;
    assign signal_not_90 = ~ setup$loaded$valid_0;
    assign signal_and_19 = word_class_4 & signal_not_90;
    assign signal_mux_233 = signal_and_19 ? signal_and_17 : signal_and_18;
    assign signal_not_91 = ~ signal_and_99;
    assign signal_or_35 = signal_not_91 | signal_mux_233;
    assign way$period = signal_or_35 & signal_or_34;
    assign signal_not_92 = ~ way$period;
    always @* begin
        case (field)
        3'b010:
            signal_cases_51 <= signal_not_92;
        default:
            signal_cases_51 <= failed_target$period;
        endcase
    end
    assign signal_mux_234 = signal_eq_95 ? signal_cases_51 : failed_target$period;
    assign signal_mux_235 = signal_eq_115 ? gnd : failed_target$period;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_52 <= signal_mux_235;
        4'b1000:
            signal_cases_52 <= signal_mux_234;
        default:
            signal_cases_52 <= failed_target$period;
        endcase
    end
    assign signal_wire_30 = signal_cases_52;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_target$period <= signal_const_37;
        else
            failed_target$period <= signal_wire_30;
    end
    assign signal_not_93 = ~ failed_target$period;
    always @* begin
        case (field)
        3'b100:
            signal_cases_53 <= signal_const_37;
        default:
            signal_cases_53 <= failed_target$offset;
        endcase
    end
    assign signal_mux_236 = signal_eq_95 ? signal_cases_53 : failed_target$offset;
    assign signal_mux_237 = signal_eq_115 ? gnd : failed_target$offset;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_54 <= signal_mux_237;
        4'b1000:
            signal_cases_54 <= signal_mux_236;
        default:
            signal_cases_54 <= failed_target$offset;
        endcase
    end
    assign signal_wire_31 = signal_cases_54;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_target$offset <= signal_const_37;
        else
            failed_target$offset <= signal_wire_31;
    end
    assign signal_not_94 = ~ failed_target$offset;
    assign signal_eq_29 = row$x_hi == signal_const_103;
    assign signal_not_95 = ~ signal_eq_29;
    assign signal_eq_30 = row$y_hi == signal_const_103;
    assign signal_not_96 = ~ signal_eq_30;
    assign signal_eq_31 = row$x_lo == row$y_lo;
    assign signal_eq_32 = row$y_lo == row$y_hi;
    assign signal_eq_33 = row$x_lo == row$x_hi;
    assign signal_and_20 = signal_eq_33 & signal_eq_32;
    assign signal_and_21 = signal_and_20 & signal_eq_31;
    assign signal_not_97 = ~ signal_and_21;
    assign signal_mux_238 = word_class_23 ? signal_not_97 : vdd;
    assign signal_mux_239 = word_class_24 ? signal_not_96 : signal_mux_238;
    assign signal_mux_240 = word_class_25 ? signal_not_95 : signal_mux_239;
    assign signal_mux_241 = word_class_26 ? vdd : signal_mux_240;
    assign signal_and_22 = signal_and_115 & word_class_27;
    assign signal_and_23 = signal_and_22 & signal_mux_241;
    assign signal_and_24 = signal_and_23 & signal_eq_94;
    assign signal_not_98 = ~ signal_and_24;
    assign signal_or_36 = signal_not_98 | signal_or_56;
    assign signal_select_28 = signal_add_23[24:0];
    assign signal_select_29 = signal_add_23[25:25];
    assign signal_not_99 = ~ signal_select_29;
    assign signal_cat_42 = { signal_not_99,
                             signal_select_28 };
    assign signal_select_30 = signal_cat_44[24:0];
    assign signal_select_31 = signal_select_82[23:23];
    assign signal_cat_43 = { signal_select_31,
                             signal_select_31 };
    assign signal_cat_44 = { signal_cat_43,
                             signal_select_82 };
    assign signal_select_32 = signal_cat_44[25:25];
    assign signal_not_100 = ~ signal_select_32;
    assign signal_cat_45 = { signal_not_100,
                             signal_select_30 };
    assign signal_lt_29 = signal_cat_45 < signal_cat_42;
    assign signal_not_101 = ~ signal_lt_29;
    assign signal_select_33 = signal_cat_47[24:0];
    assign signal_select_34 = signal_select_84[23:23];
    assign signal_cat_46 = { signal_select_34,
                             signal_select_34 };
    assign signal_cat_47 = { signal_cat_46,
                             signal_select_84 };
    assign signal_select_35 = signal_cat_47[25:25];
    assign signal_not_102 = ~ signal_select_35;
    assign signal_cat_48 = { signal_not_102,
                             signal_select_33 };
    assign signal_select_36 = signal_add_25[24:0];
    assign signal_select_37 = signal_add_25[25:25];
    assign signal_not_103 = ~ signal_select_37;
    assign signal_cat_49 = { signal_not_103,
                             signal_select_36 };
    assign signal_lt_30 = signal_cat_49 < signal_cat_48;
    assign signal_not_104 = ~ signal_lt_30;
    assign signal_select_38 = signal_add_23[24:0];
    assign signal_mux_242 = word_class_4 ? setup$loaded$value_0 : row$period_lo;
    assign signal_mux_243 = word_class_3 ? word_class_5 : signal_mux_242;
    assign signal_mux_244 = signal_not_114 ? signal_mux_243 : signal_const_103;
    assign fell$period_lo = signal_and_114 ? signal_mux_244 : signal_const_103;
    assign signal_mux_245 = falls_to_next ? fell$period_lo : signal_const_103;
    assign signal_mux_246 = stored ? row$period_lo : signal_mux_245;
    assign signal_mux_247 = target_fails ? row$period_lo : signal_mux_246;
    assign signal_mux_248 = next_fails ? row$period_lo : signal_mux_247;
    always @* begin
        case (field)
        3'b010:
            signal_cases_55 <= signal_select_39;
        default:
            signal_cases_55 <= row$period_lo;
        endcase
    end
    assign signal_mux_249 = signal_eq_104 ? signal_cases_55 : row$period_lo;
    assign signal_mux_250 = last_word ? signal_mux_249 : row$period_lo;
    assign signal_mux_251 = read_done ? signal_mux_250 : row$period_lo;
    assign signal_mux_252 = from_dictionary ? signal_mux_251 : row$period_lo;
    assign signal_mux_253 = signal_eq_116 ? row$period_lo : signal_mux_252;
    assign signal_mux_254 = signal_eq_109 ? signal_const_103 : row$period_lo;
    assign signal_mux_255 = signal_eq_110 ? signal_mux_254 : row$period_lo;
    assign signal_mux_256 = read_done ? signal_mux_255 : row$period_lo;
    assign signal_mux_257 = signal_wire_70 ? signal_const_103 : row$period_lo;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_56 <= signal_mux_257;
        4'b0110:
            signal_cases_56 <= signal_mux_256;
        4'b0111:
            signal_cases_56 <= signal_mux_253;
        4'b1010:
            signal_cases_56 <= signal_mux_248;
        default:
            signal_cases_56 <= row$period_lo;
        endcase
    end
    assign signal_wire_32 = signal_cases_56;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$period_lo <= signal_const_103;
        else
            row$period_lo <= signal_wire_32;
    end
    assign signal_cat_50 = { signal_const_33,
                             row$period_lo };
    assign signal_cat_51 = { signal_const_33,
                             row$x_lo };
    assign signal_sub_8 = row$y_lo - signal_const_179;
    assign signal_eq_34 = row$y_lo == signal_const_103;
    assign signal_mux_258 = signal_eq_34 ? signal_const_103 : signal_sub_8;
    assign signal_mux_259 = signal_eq_94 ? signal_mux_258 : signal_const_278;
    assign signal_sub_9 = row$x_lo - signal_const_179;
    assign signal_eq_35 = row$x_lo == signal_const_103;
    assign signal_mux_260 = signal_eq_35 ? signal_const_103 : signal_sub_9;
    assign signal_mux_261 = signal_eq_94 ? signal_mux_260 : signal_const_278;
    assign signal_mux_262 = signal_and_36 ? signal_mux_279 : row$x_lo;
    assign signal_mux_263 = word_class_25 ? signal_mux_261 : signal_mux_262;
    assign signal_mux_264 = word_class_6 ? word_class_5 : signal_mux_263;
    assign signal_mux_265 = signal_not_116 ? signal_mux_264 : signal_const_103;
    assign fell$x_lo = signal_and_114 ? signal_mux_265 : signal_const_103;
    assign signal_mux_266 = falls_to_next ? fell$x_lo : signal_const_103;
    assign signal_mux_267 = stored ? row$x_lo : signal_mux_266;
    assign signal_mux_268 = target_fails ? row$x_lo : signal_mux_267;
    assign signal_mux_269 = next_fails ? row$x_lo : signal_mux_268;
    always @* begin
        case (field)
        3'b011:
            signal_cases_57 <= signal_select_39;
        default:
            signal_cases_57 <= row$x_lo;
        endcase
    end
    assign signal_mux_270 = signal_eq_104 ? signal_cases_57 : row$x_lo;
    assign signal_mux_271 = last_word ? signal_mux_270 : row$x_lo;
    assign signal_mux_272 = read_done ? signal_mux_271 : row$x_lo;
    assign signal_mux_273 = from_dictionary ? signal_mux_272 : row$x_lo;
    assign signal_mux_274 = signal_eq_116 ? row$x_lo : signal_mux_273;
    assign signal_mux_275 = signal_eq_109 ? signal_const_103 : row$x_lo;
    assign signal_mux_276 = signal_eq_110 ? signal_mux_275 : row$x_lo;
    assign signal_mux_277 = read_done ? signal_mux_276 : row$x_lo;
    assign signal_mux_278 = signal_wire_70 ? signal_const_103 : row$x_lo;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_58 <= signal_mux_278;
        4'b0110:
            signal_cases_58 <= signal_mux_277;
        4'b0111:
            signal_cases_58 <= signal_mux_274;
        4'b1010:
            signal_cases_58 <= signal_mux_269;
        default:
            signal_cases_58 <= row$x_lo;
        endcase
    end
    assign signal_wire_33 = signal_cases_58;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$x_lo <= signal_const_103;
        else
            row$x_lo <= signal_wire_33;
    end
    assign signal_lt_31 = row$y_lo < row$x_lo;
    assign signal_mux_279 = signal_lt_31 ? row$x_lo : row$y_lo;
    assign signal_not_105 = ~ signal_eq_94;
    assign signal_and_25 = signal_not_105 & word_class_23;
    assign signal_mux_280 = signal_and_25 ? signal_mux_279 : row$y_lo;
    assign signal_mux_281 = word_class_24 ? signal_mux_259 : signal_mux_280;
    assign signal_const_233 = 3'b010;
    assign signal_eq_36 = signal_select_50 == signal_const_233;
    assign signal_eq_37 = signal_select_88 == signal_const_78;
    assign signal_and_26 = signal_eq_37 & signal_eq_36;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_1 <= signal_const_37;
        else
            word_class_1 <= signal_and_26;
    end
    assign signal_mux_282 = word_class_1 ? word_class_5 : signal_mux_281;
    assign signal_eq_38 = signal_select_76 == signal_const_104;
    assign signal_const_238 = 3'b110;
    assign signal_eq_39 = signal_select_88 == signal_const_238;
    assign signal_and_27 = signal_eq_39 & signal_eq_38;
    assign signal_eq_40 = signal_select_77 == signal_const_233;
    assign signal_const_240 = 3'b011;
    assign signal_eq_41 = signal_select_88 == signal_const_240;
    assign signal_and_28 = signal_eq_41 & signal_eq_40;
    assign signal_eq_42 = signal_select_80 == signal_const_233;
    assign signal_eq_43 = signal_select_88 == signal_const_122;
    assign signal_and_29 = signal_eq_43 & signal_eq_42;
    assign signal_or_37 = signal_and_29 | signal_and_28;
    assign signal_or_38 = signal_or_37 | signal_and_27;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_2 <= signal_const_37;
        else
            word_class_2 <= signal_or_38;
    end
    assign signal_not_106 = ~ word_class_2;
    assign signal_mux_283 = signal_not_106 ? signal_mux_282 : signal_const_103;
    assign fell$y_lo = signal_and_114 ? signal_mux_283 : signal_const_103;
    assign signal_mux_284 = falls_to_next ? fell$y_lo : signal_const_103;
    assign signal_mux_285 = stored ? row$y_lo : signal_mux_284;
    assign signal_mux_286 = target_fails ? row$y_lo : signal_mux_285;
    assign signal_mux_287 = next_fails ? row$y_lo : signal_mux_286;
    assign signal_select_39 = shifted[31:16];
    always @* begin
        case (field)
        3'b100:
            signal_cases_59 <= signal_select_39;
        default:
            signal_cases_59 <= row$y_lo;
        endcase
    end
    assign signal_mux_288 = signal_eq_104 ? signal_cases_59 : row$y_lo;
    assign signal_mux_289 = last_word ? signal_mux_288 : row$y_lo;
    assign signal_mux_290 = read_done ? signal_mux_289 : row$y_lo;
    assign signal_mux_291 = from_dictionary ? signal_mux_290 : row$y_lo;
    assign signal_mux_292 = signal_eq_116 ? row$y_lo : signal_mux_291;
    assign signal_mux_293 = signal_eq_109 ? signal_const_103 : row$y_lo;
    assign signal_mux_294 = signal_eq_110 ? signal_mux_293 : row$y_lo;
    assign signal_mux_295 = read_done ? signal_mux_294 : row$y_lo;
    assign signal_mux_296 = signal_wire_70 ? signal_const_103 : row$y_lo;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_60 <= signal_mux_296;
        4'b0110:
            signal_cases_60 <= signal_mux_295;
        4'b0111:
            signal_cases_60 <= signal_mux_292;
        4'b1010:
            signal_cases_60 <= signal_mux_287;
        default:
            signal_cases_60 <= row$y_lo;
        endcase
    end
    assign signal_wire_34 = signal_cases_60;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$y_lo <= signal_const_103;
        else
            row$y_lo <= signal_wire_34;
    end
    assign signal_cat_52 = { signal_const_33,
                             row$y_lo };
    assign signal_mux_297 = word_class_11 ? signal_cat_52 : signal_mux_351;
    assign signal_mux_298 = word_class_12 ? signal_cat_51 : signal_mux_297;
    assign signal_or_39 = word_class_14 | word_class_13;
    assign signal_mux_299 = signal_or_39 ? signal_cat_50 : signal_mux_298;
    assign signal_sub_10 = signal_cat_67 - signal_mux_299;
    assign signal_const_246 = 26'b00000000000000000000000000;
    assign signal_const_247 = 26'b00000000000000000000000001;
    assign signal_cat_53 = { signal_const_53,
                             row$arm_hi };
    assign signal_sub_11 = signal_cat_53 - signal_const_247;
    assign signal_const_250 = 26'b10000000000000000000000000;
    assign signal_select_40 = signal_mux_310[24:0];
    assign signal_select_41 = signal_mux_310[25:25];
    assign signal_not_107 = ~ signal_select_41;
    assign signal_cat_54 = { signal_not_107,
                             signal_select_40 };
    assign signal_lt_32 = signal_cat_54 < signal_const_250;
    assign signal_mux_300 = signal_lt_32 ? signal_const_246 : signal_mux_310;
    assign signal_select_42 = signal_cat_56[24:0];
    assign fell$offset_hi = signal_and_114 ? signal_const_171 : signal_const_171;
    assign signal_mux_301 = falls_to_next ? fell$offset_hi : signal_const_171;
    assign signal_mux_302 = stored ? row$offset_hi : signal_mux_301;
    assign signal_mux_303 = target_fails ? row$offset_hi : signal_mux_302;
    assign signal_mux_304 = next_fails ? row$offset_hi : signal_mux_303;
    assign signal_mux_305 = signal_eq_109 ? signal_const_171 : row$offset_hi;
    assign signal_mux_306 = signal_eq_110 ? signal_mux_305 : row$offset_hi;
    assign signal_mux_307 = read_done ? signal_mux_306 : row$offset_hi;
    assign signal_mux_308 = signal_wire_70 ? signal_const_171 : row$offset_hi;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_61 <= signal_mux_308;
        4'b0110:
            signal_cases_61 <= signal_mux_307;
        4'b1010:
            signal_cases_61 <= signal_mux_304;
        default:
            signal_cases_61 <= row$offset_hi;
        endcase
    end
    assign signal_wire_35 = signal_cases_61;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$offset_hi <= signal_const_161;
        else
            row$offset_hi <= signal_wire_35;
    end
    assign signal_select_43 = row$offset_hi[23:23];
    assign signal_cat_55 = { signal_select_43,
                             signal_select_43 };
    assign signal_cat_56 = { signal_cat_55,
                             row$offset_hi };
    assign signal_select_44 = signal_cat_56[25:25];
    assign signal_not_108 = ~ signal_select_44;
    assign signal_cat_57 = { signal_not_108,
                             signal_select_42 };
    assign signal_select_45 = signal_cat_75[24:0];
    assign signal_select_46 = signal_cat_75[25:25];
    assign signal_not_109 = ~ signal_select_46;
    assign signal_cat_58 = { signal_not_109,
                             signal_select_45 };
    assign signal_lt_33 = signal_cat_58 < signal_cat_57;
    assign signal_mux_309 = signal_lt_33 ? signal_cat_75 : signal_cat_56;
    assign signal_mux_310 = signal_and_51 ? signal_mux_309 : signal_cat_75;
    assign signal_mux_311 = word_class_17 ? signal_mux_300 : signal_mux_310;
    assign signal_mux_312 = signal_and_72 ? signal_sub_11 : signal_mux_311;
    assign signal_mux_313 = word_class_15 ? signal_const_246 : signal_mux_312;
    assign signal_add_23 = signal_mux_313 + signal_sub_10;
    assign signal_select_47 = signal_add_23[25:25];
    assign signal_not_110 = ~ signal_select_47;
    assign signal_cat_59 = { signal_not_110,
                             signal_select_38 };
    assign signal_lt_34 = signal_const_174 < signal_cat_59;
    assign signal_not_111 = ~ signal_lt_34;
    assign signal_select_48 = signal_add_25[24:0];
    assign signal_wire_36 = config$period_fraction;
    assign signal_eq_44 = signal_wire_36 == signal_const_103;
    assign signal_not_112 = ~ signal_eq_44;
    assign signal_and_30 = word_class_14 & signal_not_112;
    assign signal_const_258 = 25'b0000000000000000000000000;
    assign signal_cat_60 = { signal_const_258,
                             signal_and_30 };
    assign signal_wire_37 = setup$loaded$value;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            setup$loaded$value_0 <= signal_const_103;
        else
            if (signal_wire_71)
                setup$loaded$value_0 <= signal_const_103;
            else
                if (signal_and_128)
                    setup$loaded$value_0 <= signal_wire_37;
    end
    assign signal_wire_38 = setup$floor;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            setup$floor_0 <= signal_const_37;
        else
            if (signal_wire_71)
                setup$floor_0 <= signal_const_37;
            else
                if (signal_and_128)
                    setup$floor_0 <= signal_wire_38;
    end
    assign signal_mux_314 = setup$floor_0 ? signal_const_278 : setup$loaded$value_0;
    assign signal_mux_315 = word_class_4 ? signal_mux_314 : row$period_hi;
    assign signal_eq_45 = signal_select_50 == signal_const_122;
    assign signal_eq_46 = signal_select_88 == signal_const_78;
    assign signal_and_31 = signal_eq_46 & signal_eq_45;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_3 <= signal_const_37;
        else
            word_class_3 <= signal_and_31;
    end
    assign signal_mux_316 = word_class_3 ? word_class_5 : signal_mux_315;
    assign signal_wire_39 = setup$loaded$valid;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            setup$loaded$valid_0 <= signal_const_37;
        else
            if (signal_wire_71)
                setup$loaded$valid_0 <= signal_const_37;
            else
                if (signal_and_128)
                    setup$loaded$valid_0 <= signal_wire_39;
    end
    assign signal_not_113 = ~ setup$loaded$valid_0;
    assign signal_const_270 = 2'b10;
    assign signal_eq_47 = signal_select_76 == signal_const_270;
    assign signal_eq_48 = signal_select_88 == signal_const_238;
    assign signal_and_32 = signal_eq_48 & signal_eq_47;
    assign signal_eq_49 = signal_select_77 == signal_const_238;
    assign signal_eq_50 = signal_select_88 == signal_const_240;
    assign signal_and_33 = signal_eq_50 & signal_eq_49;
    assign signal_eq_51 = signal_select_80 == signal_const_238;
    assign signal_eq_52 = signal_select_88 == signal_const_122;
    assign signal_and_34 = signal_eq_52 & signal_eq_51;
    assign signal_or_40 = signal_and_34 | signal_and_33;
    assign signal_or_41 = signal_or_40 | signal_and_32;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_4 <= signal_const_37;
        else
            word_class_4 <= signal_or_41;
    end
    assign signal_and_35 = word_class_4 & signal_not_113;
    assign signal_not_114 = ~ signal_and_35;
    assign signal_mux_317 = signal_not_114 ? signal_mux_316 : signal_const_278;
    assign fell$period_hi = signal_and_114 ? signal_mux_317 : signal_const_103;
    assign signal_mux_318 = falls_to_next ? fell$period_hi : signal_const_103;
    assign signal_mux_319 = stored ? row$period_hi : signal_mux_318;
    assign signal_mux_320 = target_fails ? row$period_hi : signal_mux_319;
    assign signal_mux_321 = next_fails ? row$period_hi : signal_mux_320;
    always @* begin
        case (field)
        3'b010:
            signal_cases_62 <= signal_select_86;
        default:
            signal_cases_62 <= row$period_hi;
        endcase
    end
    assign signal_mux_322 = signal_eq_104 ? signal_cases_62 : row$period_hi;
    assign signal_mux_323 = last_word ? signal_mux_322 : row$period_hi;
    assign signal_mux_324 = read_done ? signal_mux_323 : row$period_hi;
    assign signal_mux_325 = from_dictionary ? signal_mux_324 : row$period_hi;
    assign signal_mux_326 = signal_eq_116 ? row$period_hi : signal_mux_325;
    assign signal_mux_327 = signal_eq_109 ? signal_const_278 : row$period_hi;
    assign signal_mux_328 = signal_eq_110 ? signal_mux_327 : row$period_hi;
    assign signal_mux_329 = read_done ? signal_mux_328 : row$period_hi;
    assign signal_const_278 = 16'b1111111111111111;
    assign signal_mux_330 = signal_wire_70 ? signal_const_278 : row$period_hi;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_63 <= signal_mux_330;
        4'b0110:
            signal_cases_63 <= signal_mux_329;
        4'b0111:
            signal_cases_63 <= signal_mux_326;
        4'b1010:
            signal_cases_63 <= signal_mux_321;
        default:
            signal_cases_63 <= row$period_hi;
        endcase
    end
    assign signal_wire_40 = signal_cases_63;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$period_hi <= signal_const_103;
        else
            row$period_hi <= signal_wire_40;
    end
    assign signal_cat_61 = { signal_const_33,
                             row$period_hi };
    assign signal_add_24 = signal_cat_61 + signal_cat_60;
    assign signal_select_49 = word[4:0];
    assign signal_const_282 = 11'b00000000000;
    assign signal_cat_62 = { signal_const_282,
                             signal_select_49 };
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_5 <= signal_const_103;
        else
            word_class_5 <= signal_cat_62;
    end
    assign signal_sub_12 = row$x_hi - signal_const_179;
    assign signal_mux_331 = signal_eq_94 ? signal_sub_12 : signal_const_278;
    assign signal_lt_35 = row$x_hi < row$y_hi;
    assign signal_mux_332 = signal_lt_35 ? row$x_hi : row$y_hi;
    assign signal_not_115 = ~ signal_eq_94;
    assign signal_and_36 = signal_not_115 & word_class_23;
    assign signal_mux_333 = signal_and_36 ? signal_mux_332 : row$x_hi;
    assign signal_mux_334 = word_class_25 ? signal_mux_331 : signal_mux_333;
    assign signal_select_50 = word[7:5];
    assign signal_eq_53 = signal_select_50 == signal_const_82;
    assign signal_eq_54 = signal_select_88 == signal_const_78;
    assign signal_and_37 = signal_eq_54 & signal_eq_53;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_6 <= signal_const_37;
        else
            word_class_6 <= signal_and_37;
    end
    assign signal_mux_335 = word_class_6 ? word_class_5 : signal_mux_334;
    assign signal_eq_55 = signal_select_76 == signal_const_53;
    assign signal_eq_56 = signal_select_88 == signal_const_238;
    assign signal_and_38 = signal_eq_56 & signal_eq_55;
    assign signal_eq_57 = signal_select_77 == signal_const_82;
    assign signal_eq_58 = signal_select_88 == signal_const_240;
    assign signal_and_39 = signal_eq_58 & signal_eq_57;
    assign signal_eq_59 = signal_select_80 == signal_const_82;
    assign signal_eq_60 = signal_select_88 == signal_const_122;
    assign signal_and_40 = signal_eq_60 & signal_eq_59;
    assign signal_or_42 = signal_and_40 | signal_and_39;
    assign signal_or_43 = signal_or_42 | signal_and_38;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_7 <= signal_const_37;
        else
            word_class_7 <= signal_or_43;
    end
    assign signal_not_116 = ~ word_class_7;
    assign signal_mux_336 = signal_not_116 ? signal_mux_335 : signal_const_278;
    assign fell$x_hi = signal_and_114 ? signal_mux_336 : signal_const_103;
    assign signal_mux_337 = falls_to_next ? fell$x_hi : signal_const_103;
    assign signal_mux_338 = stored ? row$x_hi : signal_mux_337;
    assign signal_mux_339 = target_fails ? row$x_hi : signal_mux_338;
    assign signal_mux_340 = next_fails ? row$x_hi : signal_mux_339;
    always @* begin
        case (field)
        3'b011:
            signal_cases_64 <= signal_select_86;
        default:
            signal_cases_64 <= row$x_hi;
        endcase
    end
    assign signal_mux_341 = signal_eq_104 ? signal_cases_64 : row$x_hi;
    assign signal_mux_342 = last_word ? signal_mux_341 : row$x_hi;
    assign signal_mux_343 = read_done ? signal_mux_342 : row$x_hi;
    assign signal_mux_344 = from_dictionary ? signal_mux_343 : row$x_hi;
    assign signal_mux_345 = signal_eq_116 ? row$x_hi : signal_mux_344;
    assign signal_mux_346 = signal_eq_109 ? signal_const_278 : row$x_hi;
    assign signal_mux_347 = signal_eq_110 ? signal_mux_346 : row$x_hi;
    assign signal_mux_348 = read_done ? signal_mux_347 : row$x_hi;
    assign signal_mux_349 = signal_wire_70 ? signal_const_278 : row$x_hi;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_65 <= signal_mux_349;
        4'b0110:
            signal_cases_65 <= signal_mux_348;
        4'b0111:
            signal_cases_65 <= signal_mux_345;
        4'b1010:
            signal_cases_65 <= signal_mux_340;
        default:
            signal_cases_65 <= row$x_hi;
        endcase
    end
    assign signal_wire_41 = signal_cases_65;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$x_hi <= signal_const_103;
        else
            row$x_hi <= signal_wire_41;
    end
    assign signal_cat_63 = { signal_const_33,
                             row$x_hi };
    assign signal_cat_64 = { signal_const_33,
                             row$y_hi };
    assign signal_const_301 = 21'b000000000000000000000;
    assign signal_cat_65 = { signal_const_301,
                             signal_select_73 };
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_8 <= signal_const_161;
        else
            word_class_8 <= signal_cat_65;
    end
    assign signal_cat_66 = { signal_const_53,
                             word_class_8 };
    assign signal_sub_13 = signal_const_246 - signal_cat_66;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_9 <= signal_const_37;
        else
            word_class_9 <= signal_and_74;
    end
    assign signal_mux_350 = word_class_9 ? signal_sub_13 : signal_const_246;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_10 <= signal_const_37;
        else
            word_class_10 <= signal_and_85;
    end
    assign signal_mux_351 = word_class_10 ? signal_cat_66 : signal_mux_350;
    assign signal_eq_61 = signal_select_73 == signal_const_82;
    assign signal_and_41 = signal_and_86 & signal_eq_80;
    assign signal_and_42 = signal_and_41 & signal_select_74;
    assign signal_and_43 = signal_and_42 & signal_eq_61;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_11 <= signal_const_37;
        else
            word_class_11 <= signal_and_43;
    end
    assign signal_mux_352 = word_class_11 ? signal_cat_64 : signal_mux_351;
    assign signal_eq_62 = signal_select_73 == signal_const_79;
    assign signal_and_44 = signal_and_86 & signal_eq_80;
    assign signal_and_45 = signal_and_44 & signal_select_74;
    assign signal_and_46 = signal_and_45 & signal_eq_62;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_12 <= signal_const_37;
        else
            word_class_12 <= signal_and_46;
    end
    assign signal_mux_353 = word_class_12 ? signal_cat_63 : signal_mux_352;
    assign signal_eq_63 = signal_select_73 == signal_const_233;
    assign signal_and_47 = signal_and_86 & signal_eq_80;
    assign signal_and_48 = signal_and_47 & signal_select_74;
    assign signal_and_49 = signal_and_48 & signal_eq_63;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_13 <= signal_const_37;
        else
            word_class_13 <= signal_and_49;
    end
    assign signal_and_50 = signal_and_93 & signal_select_69;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_14 <= signal_const_37;
        else
            word_class_14 <= signal_and_50;
    end
    assign signal_or_44 = word_class_14 | word_class_13;
    assign signal_mux_354 = signal_or_44 ? signal_add_24 : signal_mux_353;
    assign signal_cat_67 = { signal_const_53,
                             word_class_16 };
    assign signal_sub_14 = signal_cat_67 - signal_mux_354;
    assign signal_select_51 = signal_mux_365[24:0];
    assign signal_select_52 = signal_mux_365[25:25];
    assign signal_not_117 = ~ signal_select_52;
    assign signal_cat_68 = { signal_not_117,
                             signal_select_51 };
    assign signal_lt_36 = signal_cat_68 < signal_const_250;
    assign signal_mux_355 = signal_lt_36 ? signal_const_246 : signal_mux_365;
    assign signal_select_53 = signal_cat_80[24:0];
    assign signal_select_54 = signal_cat_80[25:25];
    assign signal_not_118 = ~ signal_select_54;
    assign signal_cat_69 = { signal_not_118,
                             signal_select_53 };
    assign signal_select_55 = signal_cat_71[24:0];
    assign fell$offset_lo = signal_and_114 ? signal_const_144 : signal_const_144;
    assign signal_mux_356 = falls_to_next ? fell$offset_lo : signal_const_144;
    assign signal_mux_357 = stored ? row$offset_lo : signal_mux_356;
    assign signal_mux_358 = target_fails ? row$offset_lo : signal_mux_357;
    assign signal_mux_359 = next_fails ? row$offset_lo : signal_mux_358;
    assign signal_mux_360 = signal_eq_109 ? signal_const_144 : row$offset_lo;
    assign signal_mux_361 = signal_eq_110 ? signal_mux_360 : row$offset_lo;
    assign signal_mux_362 = read_done ? signal_mux_361 : row$offset_lo;
    assign signal_mux_363 = signal_wire_70 ? signal_const_144 : row$offset_lo;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_66 <= signal_mux_363;
        4'b0110:
            signal_cases_66 <= signal_mux_362;
        4'b1010:
            signal_cases_66 <= signal_mux_359;
        default:
            signal_cases_66 <= row$offset_lo;
        endcase
    end
    assign signal_wire_42 = signal_cases_66;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$offset_lo <= signal_const_161;
        else
            row$offset_lo <= signal_wire_42;
    end
    assign signal_select_56 = row$offset_lo[23:23];
    assign signal_cat_70 = { signal_select_56,
                             signal_select_56 };
    assign signal_cat_71 = { signal_cat_70,
                             row$offset_lo };
    assign signal_select_57 = signal_cat_71[25:25];
    assign signal_not_119 = ~ signal_select_57;
    assign signal_cat_72 = { signal_not_119,
                             signal_select_55 };
    assign signal_lt_37 = signal_cat_72 < signal_cat_69;
    assign signal_mux_364 = signal_lt_37 ? signal_cat_80 : signal_cat_71;
    assign signal_not_120 = ~ signal_eq_94;
    assign signal_and_51 = word_class_25 & signal_not_120;
    assign signal_mux_365 = signal_and_51 ? signal_mux_364 : signal_cat_80;
    assign signal_mux_366 = word_class_17 ? signal_mux_355 : signal_mux_365;
    assign signal_mux_367 = signal_and_72 ? signal_const_247 : signal_mux_366;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_15 <= signal_const_37;
        else
            word_class_15 <= signal_and_90;
    end
    assign signal_mux_368 = word_class_15 ? signal_const_246 : signal_mux_367;
    assign signal_add_25 = signal_mux_368 + signal_sub_14;
    assign signal_select_58 = signal_add_25[25:25];
    assign signal_not_121 = ~ signal_select_58;
    assign signal_cat_73 = { signal_not_121,
                             signal_select_48 };
    assign signal_lt_38 = signal_cat_73 < signal_const_175;
    assign signal_not_122 = ~ signal_lt_38;
    assign signal_and_52 = signal_not_122 & signal_not_111;
    assign signal_eq_64 = row$arm_hi == signal_const_190;
    assign signal_select_59 = signal_sub_15[24:0];
    assign signal_select_60 = row$phase_hi[23:23];
    assign signal_cat_74 = { signal_select_60,
                             signal_select_60 };
    assign signal_cat_75 = { signal_cat_74,
                             row$phase_hi };
    assign signal_sub_15 = signal_const_246 - signal_cat_75;
    assign signal_select_61 = signal_sub_15[25:25];
    assign signal_not_123 = ~ signal_select_61;
    assign signal_cat_76 = { signal_not_123,
                             signal_select_59 };
    assign signal_lt_39 = signal_cat_76 < signal_const_250;
    assign signal_mux_369 = signal_lt_39 ? signal_const_246 : signal_sub_15;
    assign signal_cat_77 = { signal_const_53,
                             row$arm_lo };
    assign signal_add_26 = signal_cat_77 + signal_mux_369;
    assign signal_add_27 = signal_add_26 + signal_cat_84;
    assign signal_cat_78 = { signal_const_53,
                             row$arm_lo };
    assign signal_add_28 = signal_cat_78 + signal_cat_84;
    assign signal_mux_370 = word_class_17 ? signal_add_27 : signal_add_28;
    assign signal_mux_371 = word_class_20 ? signal_cat_84 : signal_mux_370;
    assign signal_select_62 = signal_mux_371[23:0];
    assign signal_const_334 = 26'b00100000000000000000000000;
    assign signal_select_63 = signal_sub_16[24:0];
    assign signal_const_338 = 24'b000000000000000000000001;
    assign signal_mux_372 = falls_to_next ? fell$phase_lo : signal_const_338;
    assign signal_mux_373 = stored ? row$phase_lo : signal_mux_372;
    assign signal_mux_374 = target_fails ? row$phase_lo : signal_mux_373;
    assign signal_mux_375 = next_fails ? row$phase_lo : signal_mux_374;
    always @* begin
        case (field)
        3'b000:
            signal_cases_67 <= signal_select_68;
        default:
            signal_cases_67 <= row$phase_lo;
        endcase
    end
    assign signal_mux_376 = signal_eq_104 ? signal_cases_67 : row$phase_lo;
    assign signal_mux_377 = last_word ? signal_mux_376 : row$phase_lo;
    assign signal_mux_378 = read_done ? signal_mux_377 : row$phase_lo;
    assign signal_mux_379 = from_dictionary ? signal_mux_378 : row$phase_lo;
    assign signal_mux_380 = signal_eq_116 ? row$phase_lo : signal_mux_379;
    assign signal_mux_381 = signal_eq_109 ? signal_const_144 : row$phase_lo;
    assign signal_mux_382 = signal_eq_110 ? signal_mux_381 : row$phase_lo;
    assign signal_mux_383 = read_done ? signal_mux_382 : row$phase_lo;
    assign signal_mux_384 = signal_wire_70 ? signal_const_144 : row$phase_lo;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_68 <= signal_mux_384;
        4'b0110:
            signal_cases_68 <= signal_mux_383;
        4'b0111:
            signal_cases_68 <= signal_mux_380;
        4'b1010:
            signal_cases_68 <= signal_mux_375;
        default:
            signal_cases_68 <= row$phase_lo;
        endcase
    end
    assign signal_wire_43 = signal_cases_68;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$phase_lo <= signal_const_161;
        else
            row$phase_lo <= signal_wire_43;
    end
    assign signal_select_64 = row$phase_lo[23:23];
    assign signal_cat_79 = { signal_select_64,
                             signal_select_64 };
    assign signal_cat_80 = { signal_cat_79,
                             row$phase_lo };
    assign signal_sub_16 = signal_const_246 - signal_cat_80;
    assign signal_select_65 = signal_sub_16[25:25];
    assign signal_not_124 = ~ signal_select_65;
    assign signal_cat_81 = { signal_not_124,
                             signal_select_63 };
    assign signal_lt_40 = signal_cat_81 < signal_const_250;
    assign signal_mux_385 = signal_lt_40 ? signal_const_246 : signal_sub_16;
    assign signal_cat_82 = { signal_const_53,
                             row$arm_hi };
    assign signal_add_29 = signal_cat_82 + signal_mux_385;
    assign signal_add_30 = signal_add_29 + signal_cat_84;
    assign signal_const_343 = 24'b000000000000000000000010;
    assign signal_and_53 = signal_select_66 & signal_const_10;
    assign signal_and_54 = signal_select_66 & signal_const_10;
    assign signal_and_55 = signal_select_66 & signal_const_17;
    assign signal_select_66 = word[12:8];
    assign signal_wire_44 = config$side_set_count;
    always @* begin
        case (signal_wire_44)
        0:
            signal_mux_386 <= signal_select_66;
        1:
            signal_mux_386 <= signal_and_55;
        2:
            signal_mux_386 <= signal_and_54;
        default:
            signal_mux_386 <= signal_and_53;
        endcase
    end
    assign signal_const_348 = 19'b0000000000000000000;
    assign signal_cat_83 = { signal_const_348,
                             signal_mux_386 };
    assign signal_add_31 = signal_cat_83 + signal_const_338;
    assign signal_mux_387 = signal_eq_100 ? signal_const_343 : signal_add_31;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_16 <= signal_const_161;
        else
            word_class_16 <= signal_mux_387;
    end
    assign signal_cat_84 = { signal_const_53,
                             word_class_16 };
    assign signal_select_67 = signal_mux_403[23:0];
    assign signal_mux_388 = signal_or_45 ? signal_select_67 : signal_const_190;
    assign fell$arm_hi = signal_and_114 ? signal_mux_388 : signal_const_161;
    assign signal_mux_389 = falls_to_next ? fell$arm_hi : signal_const_161;
    assign signal_mux_390 = stored ? row$arm_hi : signal_mux_389;
    assign signal_mux_391 = target_fails ? row$arm_hi : signal_mux_390;
    assign signal_mux_392 = next_fails ? row$arm_hi : signal_mux_391;
    always @* begin
        case (field)
        3'b001:
            signal_cases_69 <= signal_select_90;
        default:
            signal_cases_69 <= row$arm_hi;
        endcase
    end
    assign signal_mux_393 = signal_eq_104 ? signal_cases_69 : row$arm_hi;
    assign signal_mux_394 = last_word ? signal_mux_393 : row$arm_hi;
    assign signal_mux_395 = read_done ? signal_mux_394 : row$arm_hi;
    assign signal_mux_396 = from_dictionary ? signal_mux_395 : row$arm_hi;
    assign signal_mux_397 = signal_eq_116 ? row$arm_hi : signal_mux_396;
    assign signal_mux_398 = signal_eq_109 ? signal_const_190 : row$arm_hi;
    assign signal_mux_399 = signal_eq_110 ? signal_mux_398 : row$arm_hi;
    assign signal_mux_400 = read_done ? signal_mux_399 : row$arm_hi;
    assign signal_mux_401 = signal_wire_70 ? signal_const_190 : row$arm_hi;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_70 <= signal_mux_401;
        4'b0110:
            signal_cases_70 <= signal_mux_400;
        4'b0111:
            signal_cases_70 <= signal_mux_397;
        4'b1010:
            signal_cases_70 <= signal_mux_392;
        default:
            signal_cases_70 <= row$arm_hi;
        endcase
    end
    assign signal_wire_45 = signal_cases_70;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$arm_hi <= signal_const_161;
        else
            row$arm_hi <= signal_wire_45;
    end
    assign signal_cat_85 = { signal_const_53,
                             row$arm_hi };
    assign signal_add_32 = signal_cat_85 + signal_cat_84;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_17 <= signal_const_37;
        else
            word_class_17 <= signal_and_93;
    end
    assign signal_mux_402 = word_class_17 ? signal_add_30 : signal_add_32;
    assign signal_mux_403 = word_class_20 ? signal_cat_84 : signal_mux_402;
    assign signal_lt_41 = signal_mux_403 < signal_const_334;
    assign signal_not_125 = ~ signal_and_66;
    assign signal_not_126 = ~ signal_and_93;
    assign signal_eq_65 = signal_select_88 == signal_const_82;
    assign signal_and_56 = signal_eq_65 & signal_not_126;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_18 <= signal_const_37;
        else
            word_class_18 <= signal_and_56;
    end
    assign signal_and_57 = word_class_18 & signal_not_125;
    assign signal_not_127 = ~ signal_and_57;
    assign signal_and_58 = signal_not_128 & signal_not_127;
    assign signal_and_59 = signal_and_58 & signal_lt_41;
    assign signal_or_45 = word_class_20 | signal_and_59;
    assign signal_mux_404 = signal_or_45 ? signal_select_62 : signal_const_161;
    assign fell$arm_lo = signal_and_114 ? signal_mux_404 : signal_const_161;
    assign signal_mux_405 = falls_to_next ? fell$arm_lo : signal_const_161;
    assign signal_mux_406 = stored ? row$arm_lo : signal_mux_405;
    assign signal_mux_407 = target_fails ? row$arm_lo : signal_mux_406;
    assign signal_mux_408 = next_fails ? row$arm_lo : signal_mux_407;
    assign signal_select_68 = shifted[47:24];
    always @* begin
        case (field)
        3'b001:
            signal_cases_71 <= signal_select_68;
        default:
            signal_cases_71 <= row$arm_lo;
        endcase
    end
    assign signal_mux_409 = signal_eq_104 ? signal_cases_71 : row$arm_lo;
    assign signal_mux_410 = last_word ? signal_mux_409 : row$arm_lo;
    assign signal_mux_411 = read_done ? signal_mux_410 : row$arm_lo;
    assign signal_mux_412 = from_dictionary ? signal_mux_411 : row$arm_lo;
    assign signal_mux_413 = signal_eq_116 ? row$arm_lo : signal_mux_412;
    assign signal_mux_414 = signal_eq_109 ? signal_const_161 : row$arm_lo;
    assign signal_mux_415 = signal_eq_110 ? signal_mux_414 : row$arm_lo;
    assign signal_mux_416 = read_done ? signal_mux_415 : row$arm_lo;
    assign signal_mux_417 = signal_wire_70 ? signal_const_161 : row$arm_lo;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_72 <= signal_mux_417;
        4'b0110:
            signal_cases_72 <= signal_mux_416;
        4'b0111:
            signal_cases_72 <= signal_mux_413;
        4'b1010:
            signal_cases_72 <= signal_mux_408;
        default:
            signal_cases_72 <= row$arm_lo;
        endcase
    end
    assign signal_wire_46 = signal_cases_72;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$arm_lo <= signal_const_161;
        else
            row$arm_lo <= signal_wire_46;
    end
    assign signal_eq_66 = row$arm_lo == signal_const_161;
    assign signal_and_60 = signal_eq_66 & signal_eq_64;
    assign signal_not_128 = ~ signal_and_60;
    assign signal_not_129 = ~ word_class_19;
    assign signal_and_61 = row$awaiting & signal_not_129;
    assign signal_mux_418 = word_class_20 ? vdd : signal_and_61;
    assign fell$awaiting = signal_and_114 ? signal_mux_418 : signal_const_37;
    assign signal_mux_419 = falls_to_next ? fell$awaiting : signal_const_37;
    assign signal_mux_420 = stored ? row$awaiting : signal_mux_419;
    assign signal_mux_421 = target_fails ? row$awaiting : signal_mux_420;
    assign signal_mux_422 = next_fails ? row$awaiting : signal_mux_421;
    assign arriving$awaiting = signal_select_72[35:35];
    assign signal_mux_423 = signal_eq_109 ? arriving$awaiting : row$awaiting;
    assign signal_mux_424 = signal_eq_110 ? signal_mux_423 : row$awaiting;
    assign signal_mux_425 = read_done ? signal_mux_424 : row$awaiting;
    assign signal_mux_426 = signal_wire_70 ? signal_const_37 : row$awaiting;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_73 <= signal_mux_426;
        4'b0110:
            signal_cases_73 <= signal_mux_425;
        4'b1010:
            signal_cases_73 <= signal_mux_422;
        default:
            signal_cases_73 <= row$awaiting;
        endcase
    end
    assign signal_wire_47 = signal_cases_73;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$awaiting <= signal_const_37;
        else
            row$awaiting <= signal_wire_47;
    end
    assign signal_wire_48 = config$capture_rising;
    assign signal_select_69 = word[7:7];
    assign signal_eq_67 = signal_select_69 == signal_wire_48;
    assign signal_wire_49 = config$capture_pin;
    assign signal_select_70 = word[4:0];
    assign signal_eq_68 = signal_select_70 == signal_wire_49;
    assign signal_wire_50 = setup$single_edge;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            setup$single_edge_0 <= signal_const_37;
        else
            if (signal_wire_71)
                setup$single_edge_0 <= signal_const_37;
            else
                if (signal_and_128)
                    setup$single_edge_0 <= signal_wire_50;
    end
    assign signal_eq_69 = signal_select_81 == signal_const_104;
    assign signal_eq_70 = signal_select_81 == signal_const_53;
    assign signal_or_46 = signal_eq_70 | signal_eq_69;
    assign signal_eq_71 = signal_select_88 == signal_const_82;
    assign signal_and_62 = signal_eq_71 & signal_or_46;
    assign signal_and_63 = signal_and_62 & setup$single_edge_0;
    assign signal_and_64 = signal_and_63 & signal_eq_68;
    assign signal_and_65 = signal_and_64 & signal_eq_67;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_19 <= signal_const_37;
        else
            word_class_19 <= signal_and_65;
    end
    assign signal_and_66 = word_class_19 & row$awaiting;
    assign signal_and_67 = signal_and_66 & signal_not_128;
    assign signal_or_47 = row$captured | signal_and_67;
    assign signal_select_71 = word[3:0];
    assign signal_eq_72 = signal_select_71 == signal_const_457;
    assign signal_eq_73 = signal_select_88 == signal_const_147;
    assign signal_and_68 = signal_eq_73 & signal_eq_72;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_20 <= signal_const_37;
        else
            word_class_20 <= signal_and_68;
    end
    assign signal_mux_427 = word_class_20 ? gnd : signal_or_47;
    assign fell$captured = signal_and_114 ? signal_mux_427 : signal_const_37;
    assign signal_mux_428 = falls_to_next ? fell$captured : signal_const_37;
    assign signal_mux_429 = stored ? row$captured : signal_mux_428;
    assign signal_mux_430 = target_fails ? row$captured : signal_mux_429;
    assign signal_mux_431 = next_fails ? row$captured : signal_mux_430;
    assign signal_select_72 = entry_shifted[47:2];
    assign arriving$captured = signal_select_72[36:36];
    assign signal_mux_432 = signal_eq_109 ? arriving$captured : row$captured;
    assign signal_mux_433 = signal_eq_110 ? signal_mux_432 : row$captured;
    assign signal_mux_434 = read_done ? signal_mux_433 : row$captured;
    assign signal_mux_435 = signal_wire_70 ? signal_const_37 : row$captured;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_74 <= signal_mux_435;
        4'b0110:
            signal_cases_74 <= signal_mux_434;
        4'b1010:
            signal_cases_74 <= signal_mux_431;
        default:
            signal_cases_74 <= row$captured;
        endcase
    end
    assign signal_wire_51 = signal_cases_74;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$captured <= signal_const_37;
        else
            row$captured <= signal_wire_51;
    end
    assign signal_eq_74 = signal_select_78 == signal_const_147;
    assign signal_eq_75 = signal_select_79 == signal_const_53;
    assign signal_and_69 = signal_and_91 & signal_eq_75;
    assign signal_and_70 = signal_and_69 & signal_eq_74;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_21 <= signal_const_37;
        else
            word_class_21 <= signal_and_70;
    end
    assign signal_and_71 = word_class_21 & row$captured;
    assign signal_and_72 = signal_and_71 & signal_not_128;
    assign signal_not_130 = ~ signal_select_74;
    assign signal_eq_76 = signal_select_75 == signal_const_104;
    assign signal_and_73 = signal_and_86 & signal_eq_76;
    assign signal_and_74 = signal_and_73 & signal_not_130;
    assign signal_eq_77 = signal_select_73 == signal_const_82;
    assign signal_and_75 = signal_and_86 & signal_eq_80;
    assign signal_and_76 = signal_and_75 & signal_select_74;
    assign signal_and_77 = signal_and_76 & signal_eq_77;
    assign signal_eq_78 = signal_select_73 == signal_const_79;
    assign signal_and_78 = signal_and_86 & signal_eq_80;
    assign signal_and_79 = signal_and_78 & signal_select_74;
    assign signal_and_80 = signal_and_79 & signal_eq_78;
    assign signal_select_73 = word[2:0];
    assign signal_eq_79 = signal_select_73 == signal_const_233;
    assign signal_and_81 = signal_and_86 & signal_eq_80;
    assign signal_and_82 = signal_and_81 & signal_select_74;
    assign signal_and_83 = signal_and_82 & signal_eq_79;
    assign signal_select_74 = word[3:3];
    assign signal_not_131 = ~ signal_select_74;
    assign signal_select_75 = word[5:4];
    assign signal_eq_80 = signal_select_75 == signal_const_53;
    assign signal_and_84 = signal_and_86 & signal_eq_80;
    assign signal_and_85 = signal_and_84 & signal_not_131;
    assign signal_or_48 = signal_and_85 | signal_and_83;
    assign signal_or_49 = signal_or_48 | signal_and_80;
    assign signal_or_50 = signal_or_49 | signal_and_77;
    assign signal_or_51 = signal_or_50 | signal_and_74;
    assign signal_not_132 = ~ signal_or_51;
    assign signal_select_76 = word[7:6];
    assign signal_eq_81 = signal_select_76 == signal_const_151;
    assign signal_eq_82 = signal_select_88 == signal_const_238;
    assign signal_and_86 = signal_eq_82 & signal_eq_81;
    assign signal_and_87 = signal_and_86 & signal_not_132;
    assign signal_select_77 = word[7:5];
    assign signal_eq_83 = signal_select_77 == signal_const_147;
    assign signal_eq_84 = signal_select_88 == signal_const_240;
    assign signal_and_88 = signal_eq_84 & signal_eq_83;
    assign signal_select_78 = word[2:0];
    assign signal_eq_85 = signal_select_78 == signal_const_238;
    assign signal_select_79 = word[4:3];
    assign signal_eq_86 = signal_select_79 == signal_const_53;
    assign signal_and_89 = signal_and_91 & signal_eq_86;
    assign signal_and_90 = signal_and_89 & signal_eq_85;
    assign signal_not_133 = ~ signal_and_90;
    assign signal_select_80 = word[7:5];
    assign signal_eq_87 = signal_select_80 == signal_const_147;
    assign signal_eq_88 = signal_select_88 == signal_const_122;
    assign signal_and_91 = signal_eq_88 & signal_eq_87;
    assign signal_and_92 = signal_and_91 & signal_not_133;
    assign signal_select_81 = word[6:5];
    assign signal_eq_89 = signal_select_81 == signal_const_270;
    assign signal_eq_90 = signal_select_88 == signal_const_82;
    assign signal_and_93 = signal_eq_90 & signal_eq_89;
    assign signal_not_134 = ~ signal_and_93;
    assign signal_eq_91 = signal_select_88 == signal_const_82;
    assign signal_and_94 = signal_eq_91 & signal_not_134;
    assign signal_or_52 = signal_and_94 | signal_and_92;
    assign signal_or_53 = signal_or_52 | signal_and_88;
    assign signal_or_54 = signal_or_53 | signal_and_87;
    assign signal_not_135 = ~ signal_or_54;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_22 <= signal_const_37;
        else
            word_class_22 <= signal_not_135;
    end
    assign signal_or_55 = word_class_22 | signal_and_72;
    assign signal_and_95 = signal_or_55 & signal_and_52;
    assign signal_and_96 = signal_and_95 & signal_not_104;
    assign signal_and_97 = signal_and_96 & signal_not_101;
    assign signal_const_395 = 26'b00011111111111111111111111;
    assign signal_select_82 = acc[23:0];
    assign signal_select_83 = signal_select_82[23:23];
    assign signal_cat_86 = { signal_select_83,
                             signal_select_83 };
    assign signal_cat_87 = { signal_cat_86,
                             signal_select_82 };
    assign signal_eq_92 = signal_cat_87 == signal_const_395;
    assign signal_const_396 = 26'b11100000000000000000000000;
    assign signal_select_84 = acc[47:24];
    assign signal_select_85 = signal_select_84[23:23];
    assign signal_cat_88 = { signal_select_85,
                             signal_select_85 };
    assign signal_cat_89 = { signal_cat_88,
                             signal_select_84 };
    assign signal_eq_93 = signal_cat_89 == signal_const_396;
    assign signal_and_98 = signal_eq_93 & signal_eq_92;
    assign signal_or_56 = signal_and_98 | signal_and_97;
    assign signal_eq_94 = signal_const_79 == purpose;
    assign signal_not_136 = ~ signal_eq_94;
    assign signal_and_99 = signal_and_114 & signal_not_136;
    assign signal_not_137 = ~ signal_and_99;
    assign signal_or_57 = signal_not_137 | signal_or_56;
    assign way$phase = signal_or_57 & signal_or_36;
    assign signal_not_138 = ~ way$phase;
    always @* begin
        case (field)
        3'b000:
            signal_cases_75 <= signal_not_138;
        default:
            signal_cases_75 <= failed_target$phase;
        endcase
    end
    assign signal_eq_95 = signal_const_79 == purpose;
    assign signal_mux_436 = signal_eq_95 ? signal_cases_75 : failed_target$phase;
    assign signal_mux_437 = signal_eq_115 ? gnd : failed_target$phase;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_76 <= signal_mux_437;
        4'b1000:
            signal_cases_76 <= signal_mux_436;
        default:
            signal_cases_76 <= failed_target$phase;
        endcase
    end
    assign signal_wire_52 = signal_cases_76;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            failed_target$phase <= signal_const_37;
        else
            failed_target$phase <= signal_wire_52;
    end
    assign signal_not_139 = ~ failed_target$phase;
    assign signal_and_100 = signal_not_139 & signal_not_94;
    assign signal_and_101 = signal_and_100 & signal_not_93;
    assign signal_and_102 = signal_and_101 & signal_not_86;
    assign signal_and_103 = signal_and_102 & signal_not_79;
    assign signal_and_104 = signal_and_103 & signal_not_72;
    assign signal_and_105 = signal_and_104 & signal_not_66;
    assign signal_and_106 = signal_and_105 & signal_not_61;
    assign signal_and_107 = signal_and_106 & signal_not_56;
    assign signal_and_108 = signal_and_107 & signal_not_55;
    assign target_fails = ~ signal_and_108;
    assign signal_mux_438 = target_fails ? row$y_hi : signal_mux_198;
    assign signal_mux_439 = next_fails ? row$y_hi : signal_mux_438;
    assign signal_select_86 = shifted[15:0];
    always @* begin
        case (field)
        3'b100:
            signal_cases_77 <= signal_select_86;
        default:
            signal_cases_77 <= row$y_hi;
        endcase
    end
    assign signal_mux_440 = signal_eq_104 ? signal_cases_77 : row$y_hi;
    assign signal_mux_441 = last_word ? signal_mux_440 : row$y_hi;
    assign signal_mux_442 = read_done ? signal_mux_441 : row$y_hi;
    assign signal_mux_443 = from_dictionary ? signal_mux_442 : row$y_hi;
    assign signal_mux_444 = signal_eq_116 ? row$y_hi : signal_mux_443;
    assign signal_mux_445 = signal_eq_109 ? signal_const_278 : row$y_hi;
    assign signal_mux_446 = signal_eq_110 ? signal_mux_445 : row$y_hi;
    assign signal_mux_447 = read_done ? signal_mux_446 : row$y_hi;
    assign signal_mux_448 = signal_wire_70 ? signal_const_278 : row$y_hi;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_78 <= signal_mux_448;
        4'b0110:
            signal_cases_78 <= signal_mux_447;
        4'b0111:
            signal_cases_78 <= signal_mux_444;
        4'b1010:
            signal_cases_78 <= signal_mux_439;
        default:
            signal_cases_78 <= row$y_hi;
        endcase
    end
    assign signal_wire_53 = signal_cases_78;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$y_hi <= signal_const_103;
        else
            row$y_hi <= signal_wire_53;
    end
    assign signal_lt_42 = row$y_hi < row$x_lo;
    assign signal_not_140 = ~ signal_lt_42;
    assign signal_and_109 = signal_not_140 & signal_not_54;
    assign signal_eq_96 = signal_select_87 == signal_const_459;
    assign signal_and_110 = signal_eq_100 & signal_eq_96;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_23 <= signal_const_37;
        else
            word_class_23 <= signal_and_110;
    end
    assign signal_mux_449 = word_class_23 ? signal_and_109 : vdd;
    assign signal_const_404 = 4'b0010;
    assign signal_eq_97 = signal_select_87 == signal_const_404;
    assign signal_and_111 = signal_eq_100 & signal_eq_97;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_24 <= signal_const_37;
        else
            word_class_24 <= signal_and_111;
    end
    assign signal_mux_450 = word_class_24 ? signal_eq_14 : signal_mux_449;
    assign signal_eq_98 = signal_select_87 == signal_const_460;
    assign signal_and_112 = signal_eq_100 & signal_eq_98;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_25 <= signal_const_37;
        else
            word_class_25 <= signal_and_112;
    end
    assign signal_mux_451 = word_class_25 ? signal_eq_13 : signal_mux_450;
    assign signal_select_87 = word[12:9];
    assign signal_eq_99 = signal_select_87 == signal_const_41;
    assign signal_and_113 = signal_eq_100 & signal_eq_99;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_26 <= signal_const_37;
        else
            word_class_26 <= signal_and_113;
    end
    assign signal_mux_452 = word_class_26 ? gnd : signal_mux_451;
    assign signal_select_88 = word[15:13];
    assign signal_eq_100 = signal_select_88 == signal_const_79;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word_class_27 <= signal_const_37;
        else
            word_class_27 <= signal_eq_100;
    end
    assign signal_not_141 = ~ word_class_27;
    assign signal_or_58 = signal_not_141 | signal_mux_452;
    assign signal_and_114 = signal_and_115 & signal_or_58;
    assign fell$phase_lo = signal_and_114 ? signal_mux_191 : signal_const_338;
    assign signal_cat_90 = { fell$phase_lo,
                             fell$phase_hi };
    always @* begin
        case (field)
        0:
            signal_mux_453 <= signal_cat_90;
        1:
            signal_mux_453 <= signal_cat_37;
        2:
            signal_mux_453 <= signal_cat_36;
        3:
            signal_mux_453 <= signal_cat_34;
        default:
            signal_mux_453 <= signal_cat_32;
        endcase
    end
    assign signal_const_415 = 48'b000000000000000000000001000000000000000000000000;
    always @* begin
        case (field)
        0:
            signal_mux_454 <= signal_const_415;
        1:
            signal_mux_454 <= signal_const_162;
        2:
            signal_mux_454 <= signal_const_162;
        3:
            signal_mux_454 <= signal_const_162;
        default:
            signal_mux_454 <= signal_const_162;
        endcase
    end
    assign signal_eq_101 = signal_const_270 == source;
    assign signal_mux_455 = signal_eq_101 ? signal_mux_453 : signal_mux_454;
    assign signal_eq_102 = signal_const_53 == source;
    assign stand_in = signal_eq_102 ? signal_mux_189 : signal_mux_455;
    assign signal_eq_103 = signal_const_122 == purpose;
    assign signal_mux_456 = signal_eq_103 ? acc : stand_in;
    assign signal_mux_457 = from_dictionary ? signal_mux_188 : signal_mux_456;
    assign signal_mux_458 = signal_eq_116 ? acc : signal_mux_457;
    always @* begin
        case (sm)
        4'b0111:
            signal_cases_79 <= signal_mux_458;
        default:
            signal_cases_79 <= acc;
        endcase
    end
    assign signal_wire_54 = signal_cases_79;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            acc <= signal_const_162;
        else
            acc <= signal_wire_54;
    end
    assign signal_select_89 = acc[31:0];
    assign shifted = { signal_select_89,
                       signal_wire_62 };
    assign signal_select_90 = shifted[23:0];
    always @* begin
        case (field)
        3'b000:
            signal_cases_80 <= signal_select_90;
        default:
            signal_cases_80 <= row$phase_hi;
        endcase
    end
    assign signal_eq_104 = signal_const_122 == purpose;
    assign signal_mux_459 = signal_eq_104 ? signal_cases_80 : row$phase_hi;
    assign signal_eq_105 = k == signal_const_270;
    assign signal_eq_106 = k == signal_const_104;
    assign wide = field < signal_const_233;
    assign last_word = wide ? signal_eq_105 : signal_eq_106;
    assign signal_mux_460 = last_word ? signal_mux_459 : row$phase_hi;
    assign signal_mux_461 = read_done ? signal_mux_460 : row$phase_hi;
    assign held$y = signal_select_92[6:0];
    assign held$x = signal_select_92[13:7];
    assign held$period = signal_select_92[20:14];
    assign held$arm = signal_select_92[27:21];
    assign signal_select_91 = entry[31:0];
    assign entry_shifted = { signal_select_91,
                             signal_wire_62 };
    assign signal_mux_462 = read_done ? entry_shifted : entry;
    always @* begin
        case (sm)
        4'b0110:
            signal_cases_81 <= signal_mux_462;
        default:
            signal_cases_81 <= entry;
        endcase
    end
    assign signal_wire_55 = signal_cases_81;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            entry <= signal_const_162;
        else
            entry <= signal_wire_55;
    end
    assign signal_select_92 = entry[47:2];
    assign held$phase = signal_select_92[34:28];
    always @* begin
        case (field)
        0:
            index <= held$phase;
        1:
            index <= held$arm;
        2:
            index <= held$period;
        3:
            index <= held$x;
        default:
            index <= held$y;
        endcase
    end
    assign signal_eq_107 = index == signal_const_50;
    assign signal_not_142 = ~ signal_eq_107;
    assign signal_mux_463 = stored ? source : signal_const_270;
    assign signal_mux_464 = falls_to_next ? signal_mux_463 : source;
    assign signal_mux_465 = signal_eq_110 ? signal_const_53 : source;
    assign signal_mux_466 = read_done ? signal_mux_465 : source;
    assign signal_mux_467 = signal_not_147 ? signal_const_104 : source;
    assign signal_mux_468 = signal_wire_70 ? signal_const_53 : source;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_82 <= signal_mux_468;
        4'b0101:
            signal_cases_82 <= signal_mux_467;
        4'b0110:
            signal_cases_82 <= signal_mux_466;
        4'b1001:
            signal_cases_82 <= signal_mux_464;
        default:
            signal_cases_82 <= source;
        endcase
    end
    assign signal_wire_56 = signal_cases_82;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            source <= signal_const_53;
        else
            if (signal_wire_71)
                source <= signal_const_53;
            else
                source <= signal_wire_56;
    end
    assign signal_eq_108 = signal_const_53 == source;
    assign from_dictionary = signal_eq_108 & signal_not_142;
    assign signal_mux_469 = from_dictionary ? signal_mux_461 : row$phase_hi;
    assign signal_mux_470 = signal_eq_116 ? row$phase_hi : signal_mux_469;
    assign signal_eq_109 = signal_const_122 == purpose;
    assign signal_mux_471 = signal_eq_109 ? signal_const_171 : row$phase_hi;
    assign signal_eq_110 = k == signal_const_270;
    assign signal_mux_472 = signal_eq_110 ? signal_mux_471 : row$phase_hi;
    assign signal_mux_473 = read_done ? signal_mux_472 : row$phase_hi;
    assign signal_mux_474 = signal_wire_70 ? signal_const_171 : row$phase_hi;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_83 <= signal_mux_474;
        4'b0110:
            signal_cases_83 <= signal_mux_473;
        4'b0111:
            signal_cases_83 <= signal_mux_470;
        4'b1010:
            signal_cases_83 <= signal_mux_187;
        default:
            signal_cases_83 <= row$phase_hi;
        endcase
    end
    assign signal_wire_57 = signal_cases_83;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            row$phase_hi <= signal_const_161;
        else
            row$phase_hi <= signal_wire_57;
    end
    assign signal_select_93 = row$phase_hi[23:23];
    assign signal_not_143 = ~ signal_select_93;
    assign signal_cat_91 = { signal_not_143,
                             signal_select_19 };
    assign signal_lt_43 = signal_cat_91 < signal_cat_30;
    assign signal_or_59 = signal_lt_43 | signal_lt_17;
    assign signal_or_60 = signal_or_59 | signal_lt_16;
    assign signal_or_61 = signal_or_60 | signal_lt_15;
    assign signal_or_62 = signal_or_61 | signal_lt_14;
    assign signal_not_144 = ~ signal_or_62;
    assign signal_and_115 = signal_not_144 & signal_not_48;
    assign signal_not_145 = ~ signal_and_115;
    assign signal_or_63 = signal_not_145 | signal_not_43;
    assign signal_or_64 = signal_or_63 | signal_not_42;
    assign signal_and_116 = signal_or_64 & signal_not_40;
    assign signal_and_117 = signal_and_116 & signal_not_38;
    assign signal_and_118 = signal_and_117 & signal_not_37;
    assign signal_and_119 = signal_and_118 & signal_not_35;
    assign signal_and_120 = signal_and_119 & signal_not_33;
    assign signal_and_121 = signal_and_120 & signal_not_31;
    assign signal_and_122 = signal_and_121 & signal_not_29;
    assign signal_and_123 = signal_and_122 & signal_not_27;
    assign signal_and_124 = signal_and_123 & signal_not_25;
    assign signal_and_125 = signal_and_124 & signal_not_24;
    assign next_fails = ~ signal_and_125;
    assign signal_mux_475 = next_fails ? purpose : signal_mux_161;
    assign signal_cat_92 = { gnd,
                             pc };
    assign next_pc = signal_cat_92 + signal_const_47;
    assign signal_cat_93 = { gnd,
                             entry_tag };
    assign signal_eq_111 = signal_cat_93 == next_pc;
    assign signal_mux_476 = read_done ? signal_eq_111 : stored;
    assign signal_mux_477 = signal_lt_45 ? signal_mux_476 : gnd;
    assign signal_mux_478 = signal_wire_70 ? gnd : stored;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_84 <= signal_mux_478;
        4'b0011:
            signal_cases_84 <= signal_mux_477;
        default:
            signal_cases_84 <= stored;
        endcase
    end
    assign signal_wire_58 = signal_cases_84;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            stored <= signal_const_37;
        else
            if (signal_wire_71)
                stored <= signal_const_37;
            else
                stored <= signal_wire_58;
    end
    assign signal_mux_479 = stored ? signal_const_233 : signal_const_240;
    assign signal_mux_480 = falls_to_next ? signal_mux_479 : signal_const_82;
    assign signal_mux_481 = is_jump ? signal_const_79 : purpose;
    assign signal_mux_482 = signal_wire_70 ? signal_const_79 : purpose;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_85 <= signal_mux_482;
        4'b0100:
            signal_cases_85 <= signal_mux_481;
        4'b1001:
            signal_cases_85 <= signal_mux_480;
        4'b1010:
            signal_cases_85 <= signal_mux_475;
        default:
            signal_cases_85 <= purpose;
        endcase
    end
    assign signal_wire_59 = signal_cases_85;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            purpose <= signal_const_79;
        else
            if (signal_wire_71)
                purpose <= signal_const_79;
            else
                purpose <= signal_wire_59;
    end
    always @* begin
        case (purpose)
        3'b100:
            signal_cases_86 <= signal_mux_159;
        default:
            signal_cases_86 <= pc;
        endcase
    end
    assign signal_mux_483 = signal_eq_116 ? signal_cases_86 : pc;
    assign signal_mux_484 = signal_wire_70 ? signal_const_48 : pc;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_87 <= signal_mux_484;
        4'b0111:
            signal_cases_87 <= signal_mux_483;
        4'b1000:
            signal_cases_87 <= signal_mux_158;
        4'b1010:
            signal_cases_87 <= signal_mux_156;
        default:
            signal_cases_87 <= pc;
        endcase
    end
    assign signal_wire_60 = signal_cases_87;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            pc <= signal_const_48;
        else
            if (signal_wire_71)
                pc <= signal_const_48;
            else
                pc <= signal_wire_60;
    end
    assign signal_eq_112 = pc == signal_wire_10;
    assign following = signal_eq_112 ? signal_wire_9 : signal_add_22;
    assign signal_cat_94 = { gnd,
                             following };
    assign falls_to_next = signal_cat_94 == next_pc;
    assign signal_mux_485 = falls_to_next ? key : following;
    assign jump_target = word[8:0];
    assign signal_mux_486 = is_jump ? jump_target : key;
    assign signal_mux_487 = signal_wire_70 ? signal_const_48 : key;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_88 <= signal_mux_487;
        4'b0100:
            signal_cases_88 <= signal_mux_486;
        4'b1001:
            signal_cases_88 <= signal_mux_485;
        default:
            signal_cases_88 <= key;
        endcase
    end
    assign signal_wire_61 = signal_cases_88;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            key <= signal_const_48;
        else
            if (signal_wire_71)
                key <= signal_const_48;
            else
                key <= signal_wire_61;
    end
    assign signal_wire_62 = data_word;
    assign entry_tag = signal_wire_62[15:7];
    assign signal_eq_113 = entry_tag == key;
    assign signal_mux_488 = signal_eq_113 ? signal_const_53 : k;
    assign signal_mux_489 = read_done ? signal_mux_488 : k;
    assign signal_mux_490 = signal_not_147 ? signal_const_53 : signal_mux_489;
    assign signal_add_33 = k + signal_const_104;
    assign signal_mux_491 = signal_eq_115 ? signal_const_53 : signal_add_33;
    assign signal_add_34 = k + signal_const_104;
    assign signal_eq_114 = k == signal_const_104;
    assign signal_mux_492 = signal_eq_114 ? signal_const_53 : signal_add_34;
    assign signal_add_35 = read_wait + signal_const_104;
    assign signal_not_146 = ~ read_done;
    assign signal_and_126 = reading & signal_not_146;
    assign signal_mux_493 = signal_and_126 ? signal_add_35 : signal_const_53;
    assign signal_wire_63 = signal_mux_493;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            read_wait <= signal_const_53;
        else
            if (signal_wire_71)
                read_wait <= signal_const_53;
            else
                read_wait <= signal_wire_63;
    end
    assign read_done = read_wait == signal_const_151;
    assign signal_mux_494 = read_done ? signal_mux_492 : k;
    assign signal_mux_495 = signal_wire_70 ? signal_const_53 : k;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_89 <= signal_mux_495;
        4'b0001:
            signal_cases_89 <= signal_mux_494;
        4'b0010:
            signal_cases_89 <= signal_mux_491;
        4'b0101:
            signal_cases_89 <= signal_mux_490;
        4'b0110:
            signal_cases_89 <= signal_mux_152;
        4'b0111:
            signal_cases_89 <= signal_mux_150;
        4'b1000:
            signal_cases_89 <= signal_mux_145;
        4'b1001:
            signal_cases_89 <= signal_mux_143;
        4'b1010:
            signal_cases_89 <= signal_mux_141;
        default:
            signal_cases_89 <= k;
        endcase
    end
    assign signal_wire_64 = signal_cases_89;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            k <= signal_const_53;
        else
            if (signal_wire_71)
                k <= signal_const_53;
            else
                k <= signal_wire_64;
    end
    assign signal_eq_115 = k == signal_const_104;
    assign signal_mux_496 = signal_eq_115 ? signal_wire_8 : word;
    always @* begin
        case (sm)
        4'b0010:
            signal_cases_90 <= signal_mux_496;
        default:
            signal_cases_90 <= word;
        endcase
    end
    assign signal_wire_65 = signal_cases_90;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            word <= signal_const_103;
        else
            word <= signal_wire_65;
    end
    assign signal_select_94 = word[15:13];
    assign is_jump = signal_select_94 == signal_const_79;
    assign signal_mux_497 = is_jump ? signal_mux_137 : lo;
    assign signal_mux_498 = signal_wire_70 ? signal_const_58 : lo;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_91 <= signal_mux_498;
        4'b0100:
            signal_cases_91 <= signal_mux_497;
        4'b0101:
            signal_cases_91 <= signal_mux_136;
        4'b1001:
            signal_cases_91 <= signal_mux_120;
        default:
            signal_cases_91 <= lo;
        endcase
    end
    assign signal_wire_66 = signal_cases_91;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            lo <= signal_const_58;
        else
            if (signal_wire_71)
                lo <= signal_const_58;
            else
                lo <= signal_wire_66;
    end
    assign signal_lt_44 = lo < hi;
    assign signal_not_147 = ~ signal_lt_44;
    assign signal_mux_499 = signal_not_147 ? signal_const_79 : field;
    assign signal_mux_500 = signal_wire_70 ? signal_const_79 : field;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_92 <= signal_mux_500;
        4'b0101:
            signal_cases_92 <= signal_mux_499;
        4'b0110:
            signal_cases_92 <= signal_mux_118;
        4'b0111:
            signal_cases_92 <= signal_mux_116;
        4'b1000:
            signal_cases_92 <= signal_add_15;
        4'b1001:
            signal_cases_92 <= signal_mux_110;
        default:
            signal_cases_92 <= field;
        endcase
    end
    assign signal_wire_67 = signal_cases_92;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            field <= signal_const_79;
        else
            if (signal_wire_71)
                field <= signal_const_79;
            else
                field <= signal_wire_67;
    end
    assign signal_eq_116 = field == signal_const_78;
    assign signal_mux_501 = signal_eq_116 ? signal_cases_11 : ptr;
    assign signal_mux_502 = signal_wire_70 ? signal_const_58 : ptr;
    always @* begin
        case (sm)
        4'b0000:
            signal_cases_93 <= signal_mux_502;
        4'b0111:
            signal_cases_93 <= signal_mux_501;
        4'b1000:
            signal_cases_93 <= signal_mux_108;
        4'b1010:
            signal_cases_93 <= signal_mux_107;
        default:
            signal_cases_93 <= ptr;
        endcase
    end
    assign signal_wire_68 = signal_cases_93;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            ptr <= signal_const_58;
        else
            if (signal_wire_71)
                ptr <= signal_const_58;
            else
                ptr <= signal_wire_68;
    end
    assign signal_lt_45 = ptr < count;
    assign signal_mux_503 = signal_lt_45 ? vdd : gnd;
    assign vdd = 1'b1;
    always @* begin
        case (sm)
        4'b0001:
            signal_cases_94 <= vdd;
        4'b0011:
            signal_cases_94 <= signal_mux_503;
        4'b0101:
            signal_cases_94 <= signal_mux_104;
        4'b0110:
            signal_cases_94 <= vdd;
        4'b0111:
            signal_cases_94 <= signal_mux_103;
        default:
            signal_cases_94 <= gnd;
        endcase
    end
    assign reading = signal_cases_94;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            read_valid <= signal_const_37;
        else
            if (signal_wire_71)
                read_valid <= signal_const_37;
            else
                read_valid <= reading;
    end
    assign signal_and_127 = read_valid & signal_lt_1;
    assign signal_mux_504 = signal_and_127 ? reach : span;
    assign signal_eq_117 = signal_const_41 == sm;
    assign signal_mux_505 = signal_eq_117 ? signal_const_33 : signal_mux_504;
    assign signal_wire_69 = signal_mux_505;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            span <= signal_const_33;
        else
            if (signal_wire_71)
                span <= signal_const_33;
            else
                span <= signal_wire_69;
    end
    assign signal_wire_70 = check;
    assign signal_eq_118 = signal_const_41 == sm;
    assign signal_and_128 = signal_eq_118 & signal_wire_70;
    assign signal_wire_71 = clear;
    assign signal_wire_72 = clock;
    assign signal_wire_73 = setup$base;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            setup$base_0 <= signal_const_48;
        else
            if (signal_wire_71)
                setup$base_0 <= signal_const_48;
            else
                if (signal_and_128)
                    setup$base_0 <= signal_wire_73;
    end
    assign signal_wire_74 = written$value;
    assign signal_sub_17 = signal_wire_74 - setup$base_0;
    assign gnd = 1'b0;
    assign signal_cat_95 = { gnd,
                             signal_sub_17 };
    assign signal_lt_46 = signal_cat_95 < span;
    assign signal_wire_75 = written$valid;
    assign overwritten = signal_wire_75 & signal_lt_46;
    assign signal_wire_76 = abort;
    assign signal_or_65 = signal_wire_76 | overwritten;
    assign signal_and_129 = signal_or_65 & signal_not_23;
    assign signal_mux_506 = signal_and_129 ? signal_const_41 : signal_cases_6;
    assign signal_wire_77 = signal_mux_506;
    always @(posedge signal_wire_72 or posedge signal_wire_71) begin
        if (signal_wire_71)
            sm <= signal_const_41;
        else
            if (signal_wire_71)
                sm <= signal_const_41;
            else
                sm <= signal_wire_77;
    end
    assign signal_eq_119 = signal_const_404 == sm;
    assign program_read$valid = signal_eq_119;
    assign program_read$value = pc;
    assign data_read$valid = read_valid;
    assign data_read$value = read_at;
    assign busy = signal_not_21;
    assign finished = finished_0;
    assign accepted = accepted_0;
    assign reject_pc = reject_pc_0;
    assign reason = reason_0;

endmodule
module manchester_rx (
    clock,
    clear,
    rd,
    rate,
    bit$valid,
    bit$value,
    frame_active,
    sfd_seen,
    frame_end,
    word$valid,
    word$value
);

    input clock;
    input clear;
    input [1:0] rd;
    input rate;
    output bit$valid;
    output bit$value;
    output frame_active;
    output sfd_seen;
    output frame_end;
    output word$valid;
    output [15:0] word$value;

    wire [15:0] signal_const;
    wire [3:0] signal_const_1;
    wire signal_eq;
    wire signal_and;
    wire [7:0] signal_const_2;
    wire [7:0] signal_select;
    reg [7:0] first_byte;
    wire [15:0] signal_cat;
    reg [15:0] signal_reg;
    wire [15:0] word;
    wire [14:0] signal_select_1;
    wire [15:0] word_next;
    wire [15:0] signal_mux;
    reg [15:0] signal_reg_1;
    wire signal_const_5;
    wire signal_select_2;
    wire signal_eq_1;
    wire signal_and_1;
    wire half_word;
    wire [3:0] signal_const_6;
    wire [3:0] signal_const_7;
    wire [3:0] signal_const_9;
    wire [3:0] signal_add;
    wire [3:0] signal_mux_1;
    wire [3:0] signal_mux_2;
    reg [3:0] signal_reg_2;
    wire [3:0] word_bits;
    wire signal_eq_2;
    wire signal_eq_3;
    wire in_frame;
    wire signal_and_2;
    wire word_valid;
    reg signal_reg_3;
    wire signal_eq_4;
    wire signal_and_3;
    reg signal_reg_4;
    reg signal_reg_5;
    wire signal_eq_5;
    reg signal_reg_6;
    wire [9:0] signal_select_3;
    wire signal_select_4;
    wire signal_not;
    wire [10:0] signal_cat_1;
    wire [9:0] signal_select_5;
    wire [10:0] signal_const_14;
    wire [10:0] signal_add_1;
    wire signal_select_6;
    wire signal_not_1;
    wire [10:0] signal_cat_2;
    wire signal_lt;
    wire signal_not_2;
    wire signal_select_7;
    reg last_sample;
    wire edges$0;
    wire signal_and_4;
    wire [1:0] signal_const_16;
    wire [1:0] signal_mux_3;
    wire [1:0] signal_const_17;
    wire [7:0] signal_const_18;
    wire [6:0] signal_const_19;
    reg [7:0] signal_reg_7;
    wire [7:0] shift;
    wire [6:0] signal_select_8;
    wire signal_eq_6;
    wire [6:0] signal_mux_4;
    wire signal_and_5;
    wire signal_and_6;
    wire centre_level;
    wire [7:0] shifted;
    wire signal_eq_7;
    wire signal_eq_8;
    wire signal_and_7;
    wire found;
    wire [1:0] signal_mux_5;
    wire [9:0] signal_select_9;
    wire [10:0] signal_const_21;
    wire [10:0] signal_const_22;
    wire signal_wire;
    wire signal_wire_1;
    wire [7:0] signal_select_10;
    wire signal_select_11;
    wire [1:0] signal_cat_3;
    wire [2:0] signal_cat_4;
    wire [10:0] signal_cat_5;
    wire [10:0] signal_add_2;
    wire [10:0] signal_sub;
    wire [10:0] signal_sub_1;
    wire signal_eq_9;
    wire [10:0] signal_mux_6;
    wire signal_not_3;
    wire [9:0] signal_select_12;
    wire [10:0] signal_const_25;
    wire [10:0] signal_const_26;
    wire [10:0] blank;
    wire signal_select_13;
    wire signal_not_4;
    wire [10:0] signal_cat_6;
    wire [9:0] signal_select_14;
    wire [10:0] signal_add_3;
    wire signal_select_15;
    wire signal_not_5;
    wire [10:0] signal_cat_7;
    wire signal_lt_1;
    wire signal_not_6;
    wire signal_select_16;
    wire [1:0] signal_wire_2;
    wire signal_select_17;
    wire edges$1;
    wire signal_and_8;
    wire signal_eq_10;
    wire centres$1;
    wire taken$1;
    wire [1:0] signal_cat_8;
    wire [3:0] signal_cat_9;
    wire [7:0] signal_cat_10;
    wire [9:0] signal_cat_11;
    wire [10:0] signal_cat_12;
    wire [10:0] signal_and_9;
    wire [7:0] signal_select_18;
    wire signal_select_19;
    wire [1:0] signal_cat_13;
    wire [2:0] signal_cat_14;
    wire [10:0] signal_cat_15;
    wire [10:0] signal_const_30;
    wire [10:0] signal_const_31;
    wire [10:0] bit_length;
    wire [10:0] signal_add_4;
    wire [10:0] signal_sub_2;
    wire [10:0] signal_sub_3;
    wire [10:0] signal_add_5;
    wire signal_eq_11;
    wire [10:0] signal_mux_7;
    wire [1:0] signal_cat_16;
    wire [3:0] signal_cat_17;
    wire [7:0] signal_cat_18;
    wire [9:0] signal_cat_19;
    wire [10:0] signal_cat_20;
    wire [10:0] signal_and_10;
    wire [10:0] centred;
    wire signal_eq_12;
    wire [10:0] signal_mux_8;
    wire [10:0] signal_mux_9;
    reg [10:0] signal_reg_8;
    wire [10:0] count;
    wire [10:0] drifted;
    wire signal_select_20;
    wire signal_not_7;
    wire [10:0] signal_cat_21;
    wire [9:0] signal_select_21;
    wire [10:0] signal_const_33;
    wire [10:0] signal_const_34;
    wire signal_wire_3;
    wire [10:0] timeout;
    wire signal_select_22;
    wire signal_not_8;
    wire [10:0] signal_cat_22;
    wire signal_lt_2;
    wire signal_not_9;
    wire signal_eq_13;
    wire signal_not_10;
    wire signal_and_11;
    wire lost;
    wire [1:0] signal_mux_10;
    wire [1:0] signal_const_35;
    wire [1:0] signal_mux_11;
    reg [1:0] signal_cases;
    wire [1:0] signal_wire_4;
    (* fsm_encoding="one_hot" *)
    reg [1:0] sm;
    wire signal_eq_14;
    wire taken$0;
    wire centres$0;
    wire any;
    reg signal_reg_9;
    assign signal_const = 16'b0000000000000000;
    assign signal_const_1 = 4'b0111;
    assign signal_eq = word_bits == signal_const_1;
    assign signal_and = in_frame & signal_eq;
    assign signal_const_2 = 8'b00000000;
    assign signal_select = word_next[15:8];
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            first_byte <= signal_const_2;
        else
            if (signal_and)
                first_byte <= signal_select;
    end
    assign signal_cat = { signal_const_2,
                          first_byte };
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            signal_reg <= signal_const;
        else
            if (in_frame)
                signal_reg <= word_next;
    end
    assign word = signal_reg;
    assign signal_select_1 = word[15:1];
    assign word_next = { centre_level,
                         signal_select_1 };
    assign signal_mux = half_word ? signal_cat : word_next;
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            signal_reg_1 <= signal_const;
        else
            if (word_valid)
                signal_reg_1 <= signal_mux;
    end
    assign signal_const_5 = 1'b0;
    assign signal_select_2 = word_bits[3:3];
    assign signal_eq_1 = signal_const_17 == sm;
    assign signal_and_1 = signal_eq_1 & lost;
    assign half_word = signal_and_1 & signal_select_2;
    assign signal_const_6 = 4'b1111;
    assign signal_const_7 = 4'b0000;
    assign signal_const_9 = 4'b0001;
    assign signal_add = word_bits + signal_const_9;
    assign signal_mux_1 = in_frame ? signal_add : word_bits;
    assign signal_mux_2 = found ? signal_const_7 : signal_mux_1;
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            signal_reg_2 <= signal_const_7;
        else
            signal_reg_2 <= signal_mux_2;
    end
    assign word_bits = signal_reg_2;
    assign signal_eq_2 = word_bits == signal_const_6;
    assign signal_eq_3 = signal_const_17 == sm;
    assign in_frame = signal_eq_3 & any;
    assign signal_and_2 = in_frame & signal_eq_2;
    assign word_valid = signal_and_2 | half_word;
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            signal_reg_3 <= signal_const_5;
        else
            signal_reg_3 <= word_valid;
    end
    assign signal_eq_4 = signal_const_17 == sm;
    assign signal_and_3 = signal_eq_4 & lost;
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            signal_reg_4 <= signal_const_5;
        else
            signal_reg_4 <= signal_and_3;
    end
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            signal_reg_5 <= signal_const_5;
        else
            signal_reg_5 <= found;
    end
    assign signal_eq_5 = signal_const_17 == sm;
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            signal_reg_6 <= signal_const_5;
        else
            if (any)
                signal_reg_6 <= centre_level;
    end
    assign signal_select_3 = blank[9:0];
    assign signal_select_4 = blank[10:10];
    assign signal_not = ~ signal_select_4;
    assign signal_cat_1 = { signal_not,
                            signal_select_3 };
    assign signal_select_5 = signal_add_1[9:0];
    assign signal_const_14 = 11'b00000100000;
    assign signal_add_1 = count + signal_const_14;
    assign signal_select_6 = signal_add_1[10:10];
    assign signal_not_1 = ~ signal_select_6;
    assign signal_cat_2 = { signal_not_1,
                            signal_select_5 };
    assign signal_lt = signal_cat_2 < signal_cat_1;
    assign signal_not_2 = ~ signal_lt;
    assign signal_select_7 = signal_wire_2[1:1];
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            last_sample <= signal_const_5;
        else
            last_sample <= signal_select_7;
    end
    assign edges$0 = signal_select_16 ^ last_sample;
    assign signal_and_4 = edges$0 & signal_not_2;
    assign signal_const_16 = 2'b00;
    assign signal_mux_3 = lost ? signal_const_16 : sm;
    assign signal_const_17 = 2'b10;
    assign signal_const_18 = 8'b11010101;
    assign signal_const_19 = 7'b0000000;
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            signal_reg_7 <= signal_const_2;
        else
            if (any)
                signal_reg_7 <= shifted;
    end
    assign shift = signal_reg_7;
    assign signal_select_8 = shift[7:1];
    assign signal_eq_6 = signal_const_16 == sm;
    assign signal_mux_4 = signal_eq_6 ? signal_const_19 : signal_select_8;
    assign signal_and_5 = taken$1 & signal_select_17;
    assign signal_and_6 = taken$0 & signal_select_16;
    assign centre_level = signal_and_6 | signal_and_5;
    assign shifted = { centre_level,
                       signal_mux_4 };
    assign signal_eq_7 = shifted == signal_const_18;
    assign signal_eq_8 = signal_const_35 == sm;
    assign signal_and_7 = signal_eq_8 & any;
    assign found = signal_and_7 & signal_eq_7;
    assign signal_mux_5 = found ? signal_const_17 : sm;
    assign signal_select_9 = drifted[9:0];
    assign signal_const_21 = 11'b00001000000;
    assign signal_const_22 = 11'b00000000000;
    assign signal_wire = clear;
    assign signal_wire_1 = clock;
    assign signal_select_10 = signal_sub[10:3];
    assign signal_select_11 = signal_sub[10:10];
    assign signal_cat_3 = { signal_select_11,
                            signal_select_11 };
    assign signal_cat_4 = { signal_cat_3,
                            signal_select_11 };
    assign signal_cat_5 = { signal_cat_4,
                            signal_select_10 };
    assign signal_add_2 = count + signal_const_21;
    assign signal_sub = signal_add_2 - bit_length;
    assign signal_sub_1 = signal_sub - signal_cat_5;
    assign signal_eq_9 = signal_const_16 == sm;
    assign signal_mux_6 = signal_eq_9 ? signal_const_22 : signal_sub_1;
    assign signal_not_3 = ~ taken$0;
    assign signal_select_12 = blank[9:0];
    assign signal_const_25 = 11'b00011110000;
    assign signal_const_26 = 11'b00011000000;
    assign blank = signal_wire_3 ? signal_const_25 : signal_const_26;
    assign signal_select_13 = blank[10:10];
    assign signal_not_4 = ~ signal_select_13;
    assign signal_cat_6 = { signal_not_4,
                            signal_select_12 };
    assign signal_select_14 = signal_add_3[9:0];
    assign signal_add_3 = count + signal_const_21;
    assign signal_select_15 = signal_add_3[10:10];
    assign signal_not_5 = ~ signal_select_15;
    assign signal_cat_7 = { signal_not_5,
                            signal_select_14 };
    assign signal_lt_1 = signal_cat_7 < signal_cat_6;
    assign signal_not_6 = ~ signal_lt_1;
    assign signal_select_16 = signal_wire_2[0:0];
    assign signal_wire_2 = rd;
    assign signal_select_17 = signal_wire_2[1:1];
    assign edges$1 = signal_select_17 ^ signal_select_16;
    assign signal_and_8 = edges$1 & signal_not_6;
    assign signal_eq_10 = signal_const_16 == sm;
    assign centres$1 = signal_eq_10 ? edges$1 : signal_and_8;
    assign taken$1 = centres$1 & signal_not_3;
    assign signal_cat_8 = { taken$1,
                            taken$1 };
    assign signal_cat_9 = { signal_cat_8,
                            signal_cat_8 };
    assign signal_cat_10 = { signal_cat_9,
                             signal_cat_9 };
    assign signal_cat_11 = { signal_cat_10,
                             signal_cat_8 };
    assign signal_cat_12 = { signal_cat_11,
                             taken$1 };
    assign signal_and_9 = signal_cat_12 & signal_mux_6;
    assign signal_select_18 = signal_sub_2[10:3];
    assign signal_select_19 = signal_sub_2[10:10];
    assign signal_cat_13 = { signal_select_19,
                             signal_select_19 };
    assign signal_cat_14 = { signal_cat_13,
                             signal_select_19 };
    assign signal_cat_15 = { signal_cat_14,
                             signal_select_18 };
    assign signal_const_30 = 11'b00101000000;
    assign signal_const_31 = 11'b00100000000;
    assign bit_length = signal_wire_3 ? signal_const_30 : signal_const_31;
    assign signal_add_4 = count + signal_const_14;
    assign signal_sub_2 = signal_add_4 - bit_length;
    assign signal_sub_3 = signal_sub_2 - signal_cat_15;
    assign signal_add_5 = signal_sub_3 + signal_const_14;
    assign signal_eq_11 = signal_const_16 == sm;
    assign signal_mux_7 = signal_eq_11 ? signal_const_14 : signal_add_5;
    assign signal_cat_16 = { taken$0,
                             taken$0 };
    assign signal_cat_17 = { signal_cat_16,
                             signal_cat_16 };
    assign signal_cat_18 = { signal_cat_17,
                             signal_cat_17 };
    assign signal_cat_19 = { signal_cat_18,
                             signal_cat_16 };
    assign signal_cat_20 = { signal_cat_19,
                             taken$0 };
    assign signal_and_10 = signal_cat_20 & signal_mux_7;
    assign centred = signal_and_10 | signal_and_9;
    assign signal_eq_12 = signal_const_16 == sm;
    assign signal_mux_8 = signal_eq_12 ? count : drifted;
    assign signal_mux_9 = any ? centred : signal_mux_8;
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            signal_reg_8 <= signal_const_22;
        else
            signal_reg_8 <= signal_mux_9;
    end
    assign count = signal_reg_8;
    assign drifted = count + signal_const_21;
    assign signal_select_20 = drifted[10:10];
    assign signal_not_7 = ~ signal_select_20;
    assign signal_cat_21 = { signal_not_7,
                             signal_select_9 };
    assign signal_select_21 = timeout[9:0];
    assign signal_const_33 = 11'b00111100000;
    assign signal_const_34 = 11'b00110000000;
    assign signal_wire_3 = rate;
    assign timeout = signal_wire_3 ? signal_const_33 : signal_const_34;
    assign signal_select_22 = timeout[10:10];
    assign signal_not_8 = ~ signal_select_22;
    assign signal_cat_22 = { signal_not_8,
                             signal_select_21 };
    assign signal_lt_2 = signal_cat_22 < signal_cat_21;
    assign signal_not_9 = ~ any;
    assign signal_eq_13 = signal_const_16 == sm;
    assign signal_not_10 = ~ signal_eq_13;
    assign signal_and_11 = signal_not_10 & signal_not_9;
    assign lost = signal_and_11 & signal_lt_2;
    assign signal_mux_10 = lost ? signal_const_16 : signal_mux_5;
    assign signal_const_35 = 2'b01;
    assign signal_mux_11 = any ? signal_const_35 : sm;
    always @* begin
        case (sm)
        2'b00:
            signal_cases <= signal_mux_11;
        2'b01:
            signal_cases <= signal_mux_10;
        2'b10:
            signal_cases <= signal_mux_3;
        default:
            signal_cases <= sm;
        endcase
    end
    assign signal_wire_4 = signal_cases;
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            sm <= signal_const_16;
        else
            sm <= signal_wire_4;
    end
    assign signal_eq_14 = signal_const_16 == sm;
    assign taken$0 = signal_eq_14 ? edges$0 : signal_and_4;
    assign any = taken$0 | taken$1;
    always @(posedge signal_wire_1) begin
        if (signal_wire)
            signal_reg_9 <= signal_const_5;
        else
            signal_reg_9 <= any;
    end
    assign centres$0 = taken$0;
    assign bit$valid = signal_reg_9;
    assign bit$value = signal_reg_6;
    assign frame_active = signal_eq_5;
    assign sfd_seen = signal_reg_5;
    assign frame_end = signal_reg_4;
    assign word$valid = signal_reg_3;
    assign word$value = signal_reg_1;

endmodule
module frame_rx (
    clock,
    clear,
    rd,
    control$arm,
    control$base,
    control$fifty,
    may_write,
    other_selected,
    write$valid,
    write$addr,
    write$data,
    ready,
    status$words,
    status$finished,
    status$fcs_ok,
    status$half,
    status$dropped,
    status$receiving,
    status$armed
);

    input clock;
    input clear;
    input [1:0] rd;
    input control$arm;
    input [8:0] control$base;
    input control$fifty;
    input may_write;
    input other_selected;
    output write$valid;
    output [8:0] write$addr;
    output [15:0] write$data;
    output ready;
    output [9:0] status$words;
    output status$finished;
    output status$fcs_ok;
    output status$half;
    output status$dropped;
    output status$receiving;
    output status$armed;

    wire signal_const;
    wire signal_not;
    wire signal_and;
    wire signal_and_1;
    wire signal_and_2;
    wire signal_not_1;
    wire signal_and_3;
    wire lost;
    wire signal_or;
    wire signal_mux;
    wire signal_mux_1;
    wire signal_wire;
    reg dropped;
    wire signal_mux_2;
    wire signal_mux_3;
    wire signal_wire_1;
    reg half;
    wire [31:0] signal_const_4;
    wire [31:0] signal_const_5;
    wire [31:0] signal_xor;
    wire [30:0] signal_select;
    wire [31:0] signal_cat;
    wire signal_select_1;
    wire [31:0] signal_const_7;
    wire [31:0] signal_const_8;
    wire [31:0] signal_mux_4;
    wire [31:0] signal_mux_5;
    reg [31:0] signal_reg;
    wire [31:0] crc;
    wire signal_select_2;
    wire signal_xor_1;
    wire [31:0] crc_next;
    wire signal_eq;
    wire [2:0] signal_const_9;
    wire [2:0] signal_const_10;
    wire [2:0] signal_const_12;
    wire [2:0] signal_add;
    wire [2:0] signal_mux_6;
    wire [2:0] signal_mux_7;
    reg [2:0] signal_reg_1;
    wire [2:0] byte_bit;
    wire signal_eq_1;
    wire signal_select_3;
    wire frame_bit;
    wire signal_and_4;
    wire signal_mux_8;
    wire signal_mux_9;
    wire signal_wire_2;
    reg good_so_far;
    wire signal_mux_10;
    wire signal_mux_11;
    wire signal_wire_3;
    reg fcs_ok;
    wire signal_not_2;
    wire signal_mux_12;
    wire signal_mux_13;
    wire signal_wire_4;
    reg ended;
    wire finished;
    wire [15:0] signal_const_14;
    wire [15:0] signal_select_4;
    reg [15:0] signal_reg_2;
    wire [8:0] signal_select_5;
    wire signal_not_3;
    wire [10:0] signal_const_15;
    wire [9:0] signal_const_16;
    wire [9:0] signal_const_19;
    wire [9:0] signal_add_1;
    wire [9:0] signal_const_20;
    wire full;
    wire signal_not_4;
    wire signal_and_5;
    wire [9:0] signal_mux_14;
    wire signal_or_1;
    wire [9:0] signal_mux_15;
    reg [9:0] signal_reg_3;
    wire [9:0] words;
    reg [9:0] index;
    wire [10:0] signal_cat_1;
    wire [8:0] signal_wire_5;
    wire [1:0] signal_const_21;
    wire [10:0] signal_cat_2;
    wire [10:0] addr;
    wire fits;
    wire signal_not_5;
    wire signal_wire_6;
    wire signal_wire_7;
    wire signal_or_2;
    wire leaves;
    wire signal_mux_16;
    wire signal_select_6;
    wire takes;
    wire signal_mux_17;
    wire signal_select_7;
    wire signal_wire_8;
    wire [1:0] signal_wire_9;
    wire [21:0] signal_inst;
    wire signal_select_8;
    wire signal_wire_10;
    wire signal_wire_11;
    wire vdd;
    wire gnd;
    wire signal_mux_18;
    wire signal_mux_19;
    wire signal_mux_20;
    reg signal_reg_4;
    wire receiving;
    wire ends;
    wire signal_mux_21;
    wire signal_mux_22;
    reg signal_reg_5;
    wire armed;
    wire starts;
    wire signal_wire_12;
    wire signal_or_3;
    wire signal_mux_23;
    reg signal_reg_6;
    wire pending;
    wire signal_and_6;
    wire ready_0;
    wire writes;
    assign signal_const = 1'b0;
    assign signal_not = ~ leaves;
    assign signal_and = takes & pending;
    assign signal_and_1 = signal_and & signal_not;
    assign signal_and_2 = takes & signal_wire_6;
    assign signal_not_1 = ~ ready_0;
    assign signal_and_3 = leaves & signal_not_1;
    assign lost = signal_and_3 | signal_and_2;
    assign signal_or = lost | signal_and_1;
    assign signal_mux = signal_or ? vdd : dropped;
    assign signal_mux_1 = signal_or_3 ? gnd : signal_mux;
    assign signal_wire = signal_mux_1;
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            dropped <= signal_const;
        else
            dropped <= signal_wire;
    end
    assign signal_mux_2 = ends ? signal_select_6 : half;
    assign signal_mux_3 = signal_or_3 ? gnd : signal_mux_2;
    assign signal_wire_1 = signal_mux_3;
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            half <= signal_const;
        else
            half <= signal_wire_1;
    end
    assign signal_const_4 = 32'b11011110101110110010000011100011;
    assign signal_const_5 = 32'b11101101101110001000001100100000;
    assign signal_xor = signal_cat ^ signal_const_5;
    assign signal_select = crc[31:1];
    assign signal_cat = { signal_const,
                          signal_select };
    assign signal_select_1 = signal_inst[1:1];
    assign signal_const_7 = 32'b00000000000000000000000000000000;
    assign signal_const_8 = 32'b11111111111111111111111111111111;
    assign signal_mux_4 = frame_bit ? crc_next : crc;
    assign signal_mux_5 = starts ? signal_const_8 : signal_mux_4;
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            signal_reg <= signal_const_7;
        else
            signal_reg <= signal_mux_5;
    end
    assign crc = signal_reg;
    assign signal_select_2 = crc[0:0];
    assign signal_xor_1 = signal_select_2 ^ signal_select_1;
    assign crc_next = signal_xor_1 ? signal_xor : signal_cat;
    assign signal_eq = crc_next == signal_const_4;
    assign signal_const_9 = 3'b111;
    assign signal_const_10 = 3'b000;
    assign signal_const_12 = 3'b001;
    assign signal_add = byte_bit + signal_const_12;
    assign signal_mux_6 = frame_bit ? signal_add : byte_bit;
    assign signal_mux_7 = starts ? signal_const_10 : signal_mux_6;
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            signal_reg_1 <= signal_const_10;
        else
            signal_reg_1 <= signal_mux_7;
    end
    assign byte_bit = signal_reg_1;
    assign signal_eq_1 = byte_bit == signal_const_9;
    assign signal_select_3 = signal_inst[0:0];
    assign frame_bit = receiving & signal_select_3;
    assign signal_and_4 = frame_bit & signal_eq_1;
    assign signal_mux_8 = signal_and_4 ? signal_eq : good_so_far;
    assign signal_mux_9 = starts ? gnd : signal_mux_8;
    assign signal_wire_2 = signal_mux_9;
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            good_so_far <= signal_const;
        else
            good_so_far <= signal_wire_2;
    end
    assign signal_mux_10 = ends ? good_so_far : fcs_ok;
    assign signal_mux_11 = signal_or_3 ? gnd : signal_mux_10;
    assign signal_wire_3 = signal_mux_11;
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            fcs_ok <= signal_const;
        else
            fcs_ok <= signal_wire_3;
    end
    assign signal_not_2 = ~ pending;
    assign signal_mux_12 = ends ? vdd : ended;
    assign signal_mux_13 = signal_or_3 ? gnd : signal_mux_12;
    assign signal_wire_4 = signal_mux_13;
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            ended <= signal_const;
        else
            ended <= signal_wire_4;
    end
    assign finished = ended & signal_not_2;
    assign signal_const_14 = 16'b0000000000000000;
    assign signal_select_4 = signal_inst[21:6];
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            signal_reg_2 <= signal_const_14;
        else
            if (takes)
                signal_reg_2 <= signal_select_4;
    end
    assign signal_select_5 = addr[8:0];
    assign signal_not_3 = ~ signal_wire_6;
    assign signal_const_15 = 11'b01000000000;
    assign signal_const_16 = 10'b0000000000;
    assign signal_const_19 = 10'b0000000001;
    assign signal_add_1 = words + signal_const_19;
    assign signal_const_20 = 10'b1111111111;
    assign full = words == signal_const_20;
    assign signal_not_4 = ~ full;
    assign signal_and_5 = takes & signal_not_4;
    assign signal_mux_14 = signal_and_5 ? signal_add_1 : words;
    assign signal_or_1 = signal_wire_12 | starts;
    assign signal_mux_15 = signal_or_1 ? signal_const_16 : signal_mux_14;
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            signal_reg_3 <= signal_const_16;
        else
            signal_reg_3 <= signal_mux_15;
    end
    assign words = signal_reg_3;
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            index <= signal_const_16;
        else
            if (takes)
                index <= words;
    end
    assign signal_cat_1 = { gnd,
                            index };
    assign signal_wire_5 = control$base;
    assign signal_const_21 = 2'b00;
    assign signal_cat_2 = { signal_const_21,
                            signal_wire_5 };
    assign addr = signal_cat_2 + signal_cat_1;
    assign fits = addr < signal_const_15;
    assign signal_not_5 = ~ signal_wire_6;
    assign signal_wire_6 = other_selected;
    assign signal_wire_7 = may_write;
    assign signal_or_2 = signal_wire_7 | signal_wire_6;
    assign leaves = pending & signal_or_2;
    assign signal_mux_16 = leaves ? gnd : pending;
    assign signal_select_6 = signal_inst[5:5];
    assign takes = receiving & signal_select_6;
    assign signal_mux_17 = takes ? signal_not_5 : signal_mux_16;
    assign signal_select_7 = signal_inst[3:3];
    assign signal_wire_8 = control$fifty;
    assign signal_wire_9 = rd;
    manchester_rx
        manchester_rx
        ( .clock(signal_wire_11),
          .clear(signal_wire_10),
          .rd(signal_wire_9),
          .rate(signal_wire_8),
          .bit$valid(signal_inst[0:0]),
          .bit$value(signal_inst[1:1]),
          .frame_active(signal_inst[2:2]),
          .sfd_seen(signal_inst[3:3]),
          .frame_end(signal_inst[4:4]),
          .word$valid(signal_inst[5:5]),
          .word$value(signal_inst[21:6]) );
    assign signal_select_8 = signal_inst[4:4];
    assign signal_wire_10 = clear;
    assign signal_wire_11 = clock;
    assign vdd = 1'b1;
    assign gnd = 1'b0;
    assign signal_mux_18 = ends ? gnd : receiving;
    assign signal_mux_19 = starts ? vdd : signal_mux_18;
    assign signal_mux_20 = signal_wire_12 ? gnd : signal_mux_19;
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            signal_reg_4 <= signal_const;
        else
            signal_reg_4 <= signal_mux_20;
    end
    assign receiving = signal_reg_4;
    assign ends = receiving & signal_select_8;
    assign signal_mux_21 = ends ? gnd : armed;
    assign signal_mux_22 = signal_wire_12 ? vdd : signal_mux_21;
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            signal_reg_5 <= signal_const;
        else
            signal_reg_5 <= signal_mux_22;
    end
    assign armed = signal_reg_5;
    assign starts = armed & signal_select_7;
    assign signal_wire_12 = control$arm;
    assign signal_or_3 = signal_wire_12 | starts;
    assign signal_mux_23 = signal_or_3 ? gnd : signal_mux_17;
    always @(posedge signal_wire_11) begin
        if (signal_wire_10)
            signal_reg_6 <= signal_const;
        else
            signal_reg_6 <= signal_mux_23;
    end
    assign pending = signal_reg_6;
    assign signal_and_6 = pending & fits;
    assign ready_0 = signal_and_6 & signal_not_3;
    assign writes = ready_0 & signal_wire_7;
    assign write$valid = writes;
    assign write$addr = signal_select_5;
    assign write$data = signal_reg_2;
    assign ready = ready_0;
    assign status$words = words;
    assign status$finished = finished;
    assign status$fcs_ok = fcs_ok;
    assign status$half = half;
    assign status$dropped = dropped;
    assign status$receiving = receiving;
    assign status$armed = armed;

endmodule
module data_memory (
    clock,
    clear,
    halted_0,
    halted_1,
    walked_0,
    walked_1,
    writes$valid_0,
    writes$addr_0,
    writes$data_0,
    writes$valid_1,
    writes$addr_1,
    writes$data_1,
    reads_0,
    reads_1,
    dma$valid,
    dma$addr,
    dma$data,
    words_0,
    words_1,
    whose_turn,
    keeps_0,
    keeps_1,
    host_write,
    written$valid,
    written$value
);

    input clock;
    input clear;
    input halted_0;
    input halted_1;
    input walked_0;
    input walked_1;
    input writes$valid_0;
    input [8:0] writes$addr_0;
    input [15:0] writes$data_0;
    input writes$valid_1;
    input [8:0] writes$addr_1;
    input [15:0] writes$data_1;
    input [8:0] reads_0;
    input [8:0] reads_1;
    input dma$valid;
    input [8:0] dma$addr;
    input [15:0] dma$data;
    output [15:0] words_0;
    output [15:0] words_1;
    output whose_turn;
    output keeps_0;
    output keeps_1;
    output host_write;
    output written$valid;
    output [8:0] written$value;

    wire signal_or;
    wire [15:0] signal_const;
    wire signal_eq;
    wire rewritten;
    wire [15:0] signal_mux;
    reg [15:0] last;
    wire signal_const_1;
    wire signal_eq_1;
    wire signal_not;
    wire signal_not_1;
    wire signal_const_3;
    wire signal_eq_2;
    wire signal_and;
    wire signal_or_1;
    wire signal_not_2;
    wire signal_eq_3;
    wire signal_and_1;
    wire [8:0] signal_const_5;
    reg [8:0] held$1;
    wire signal_eq_4;
    wire signal_and_2;
    wire signal_or_2;
    wire signal_mux_1;
    wire signal_wire;
    reg held_valid$1;
    wire signal_and_3;
    wire keeps$1;
    wire signal_not_3;
    wire signal_not_4;
    wire signal_eq_5;
    wire signal_and_4;
    wire signal_and_5;
    reg mine;
    wire [15:0] signal_mux_2;
    wire signal_or_3;
    wire [15:0] signal_const_8;
    wire [15:0] signal_wire_1;
    wire [15:0] signal_wire_2;
    wire [15:0] signal_mux_3;
    wire signal_or_4;
    wire [15:0] signal_mux_4;
    wire [15:0] signal_wire_3;
    wire [15:0] din;
    wire [8:0] signal_wire_4;
    wire [8:0] read_addr;
    wire [8:0] signal_mux_5;
    wire vdd;
    wire [15:0] signal_inst;
    wire [15:0] signal_wire_5;
    wire signal_eq_6;
    wire rewritten_1;
    wire [15:0] signal_mux_6;
    reg [15:0] last_1;
    wire signal_eq_7;
    wire signal_not_5;
    wire gnd;
    wire signal_not_6;
    wire signal_eq_8;
    wire signal_and_6;
    wire signal_or_5;
    wire signal_not_7;
    wire signal_eq_9;
    wire signal_and_7;
    wire [8:0] signal_wire_6;
    reg [8:0] held$0;
    wire [8:0] signal_wire_7;
    wire [8:0] signal_wire_8;
    wire [8:0] signal_mux_7;
    wire signal_or_6;
    wire [8:0] signal_mux_8;
    wire [8:0] signal_wire_9;
    wire [8:0] write_addr;
    wire signal_eq_10;
    wire signal_and_8;
    wire signal_or_7;
    wire signal_mux_9;
    wire signal_wire_10;
    reg held_valid$0;
    wire signal_and_9;
    wire keeps$0;
    wire signal_not_8;
    wire signal_wire_11;
    wire signal_wire_12;
    wire signal_not_9;
    wire signal_wire_13;
    wire signal_and_10;
    wire lands$1;
    wire signal_wire_14;
    wire signal_not_10;
    wire signal_wire_15;
    wire signal_wire_16;
    wire writes_open;
    wire signal_wire_17;
    wire signal_and_11;
    wire lands$0;
    wire host_write_0;
    wire write;
    wire signal_not_11;
    wire signal_wire_18;
    wire signal_wire_19;
    wire signal_not_12;
    reg signal_reg;
    wire turn;
    wire signal_eq_11;
    wire signal_and_12;
    wire signal_and_13;
    reg mine_1;
    wire [15:0] signal_mux_10;
    assign signal_or = mine | rewritten;
    assign signal_const = 16'b0000000000000000;
    assign signal_eq = write_addr == held$1;
    assign rewritten = write & signal_eq;
    assign signal_mux = rewritten ? din : signal_wire_5;
    always @(posedge signal_wire_19) begin
        if (signal_wire_18)
            last <= signal_const;
        else
            if (signal_or)
                last <= signal_mux;
    end
    assign signal_const_1 = 1'b0;
    assign signal_eq_1 = signal_wire_4 == held$1;
    assign signal_not = ~ signal_wire_15;
    assign signal_not_1 = ~ write;
    assign signal_const_3 = 1'b1;
    assign signal_eq_2 = turn == signal_const_3;
    assign signal_and = signal_eq_2 & signal_not_1;
    assign signal_or_1 = held_valid$1 | signal_and;
    assign signal_not_2 = ~ write;
    assign signal_eq_3 = turn == signal_const_3;
    assign signal_and_1 = signal_eq_3 & signal_not_2;
    assign signal_const_5 = 9'b000000000;
    always @(posedge signal_wire_19) begin
        if (signal_wire_18)
            held$1 <= signal_const_5;
        else
            if (signal_and_1)
                held$1 <= signal_wire_4;
    end
    assign signal_eq_4 = write_addr == held$1;
    assign signal_and_2 = write & signal_eq_4;
    assign signal_or_2 = signal_wire_15 | signal_and_2;
    assign signal_mux_1 = signal_or_2 ? gnd : signal_or_1;
    assign signal_wire = signal_mux_1;
    always @(posedge signal_wire_19) begin
        if (signal_wire_18)
            held_valid$1 <= signal_const_1;
        else
            held_valid$1 <= signal_wire;
    end
    assign signal_and_3 = held_valid$1 & signal_not;
    assign keeps$1 = signal_and_3 & signal_eq_1;
    assign signal_not_3 = ~ keeps$1;
    assign signal_not_4 = ~ write;
    assign signal_eq_5 = turn == signal_const_3;
    assign signal_and_4 = signal_eq_5 & signal_not_4;
    assign signal_and_5 = signal_and_4 & signal_not_3;
    always @(posedge signal_wire_19) begin
        if (signal_wire_18)
            mine <= signal_const_1;
        else
            mine <= signal_and_5;
    end
    assign signal_mux_2 = mine ? signal_wire_5 : last;
    assign signal_or_3 = mine_1 | rewritten_1;
    assign signal_const_8 = 16'b1111111111111111;
    assign signal_wire_1 = writes$data_0;
    assign signal_wire_2 = writes$data_1;
    assign signal_mux_3 = lands$0 ? signal_wire_1 : signal_wire_2;
    assign signal_or_4 = lands$0 | lands$1;
    assign signal_mux_4 = signal_or_4 ? signal_mux_3 : signal_const;
    assign signal_wire_3 = dma$data;
    assign din = host_write_0 ? signal_mux_4 : signal_wire_3;
    assign signal_wire_4 = reads_1;
    assign read_addr = turn ? signal_wire_4 : signal_wire_6;
    assign signal_mux_5 = write ? write_addr : read_addr;
    assign vdd = 1'b1;
    sram_macro
        sram_macro
        ( .clock(signal_wire_19),
          .men(vdd),
          .wen(write),
          .ren(vdd),
          .addr(signal_mux_5),
          .din(din),
          .bm(signal_const_8),
          .dout(signal_inst[15:0]) );
    assign signal_wire_5 = signal_inst;
    assign signal_eq_6 = write_addr == held$0;
    assign rewritten_1 = write & signal_eq_6;
    assign signal_mux_6 = rewritten_1 ? din : signal_wire_5;
    always @(posedge signal_wire_19) begin
        if (signal_wire_18)
            last_1 <= signal_const;
        else
            if (signal_or_3)
                last_1 <= signal_mux_6;
    end
    assign signal_eq_7 = signal_wire_6 == held$0;
    assign signal_not_5 = ~ signal_wire_16;
    assign gnd = 1'b0;
    assign signal_not_6 = ~ write;
    assign signal_eq_8 = turn == signal_const_1;
    assign signal_and_6 = signal_eq_8 & signal_not_6;
    assign signal_or_5 = held_valid$0 | signal_and_6;
    assign signal_not_7 = ~ write;
    assign signal_eq_9 = turn == signal_const_1;
    assign signal_and_7 = signal_eq_9 & signal_not_7;
    assign signal_wire_6 = reads_0;
    always @(posedge signal_wire_19) begin
        if (signal_wire_18)
            held$0 <= signal_const_5;
        else
            if (signal_and_7)
                held$0 <= signal_wire_6;
    end
    assign signal_wire_7 = writes$addr_0;
    assign signal_wire_8 = writes$addr_1;
    assign signal_mux_7 = lands$0 ? signal_wire_7 : signal_wire_8;
    assign signal_or_6 = lands$0 | lands$1;
    assign signal_mux_8 = signal_or_6 ? signal_mux_7 : signal_const_5;
    assign signal_wire_9 = dma$addr;
    assign write_addr = host_write_0 ? signal_mux_8 : signal_wire_9;
    assign signal_eq_10 = write_addr == held$0;
    assign signal_and_8 = write & signal_eq_10;
    assign signal_or_7 = signal_wire_16 | signal_and_8;
    assign signal_mux_9 = signal_or_7 ? gnd : signal_or_5;
    assign signal_wire_10 = signal_mux_9;
    always @(posedge signal_wire_19) begin
        if (signal_wire_18)
            held_valid$0 <= signal_const_1;
        else
            held_valid$0 <= signal_wire_10;
    end
    assign signal_and_9 = held_valid$0 & signal_not_5;
    assign keeps$0 = signal_and_9 & signal_eq_7;
    assign signal_not_8 = ~ keeps$0;
    assign signal_wire_11 = dma$valid;
    assign signal_wire_12 = walked_0;
    assign signal_not_9 = ~ signal_wire_12;
    assign signal_wire_13 = writes$valid_1;
    assign signal_and_10 = signal_wire_13 & writes_open;
    assign lands$1 = signal_and_10 & signal_not_9;
    assign signal_wire_14 = walked_1;
    assign signal_not_10 = ~ signal_wire_14;
    assign signal_wire_15 = halted_1;
    assign signal_wire_16 = halted_0;
    assign writes_open = signal_wire_16 & signal_wire_15;
    assign signal_wire_17 = writes$valid_0;
    assign signal_and_11 = signal_wire_17 & writes_open;
    assign lands$0 = signal_and_11 & signal_not_10;
    assign host_write_0 = lands$0 | lands$1;
    assign write = host_write_0 | signal_wire_11;
    assign signal_not_11 = ~ write;
    assign signal_wire_18 = clear;
    assign signal_wire_19 = clock;
    assign signal_not_12 = ~ turn;
    always @(posedge signal_wire_19) begin
        if (signal_wire_18)
            signal_reg <= signal_const_1;
        else
            signal_reg <= signal_not_12;
    end
    assign turn = signal_reg;
    assign signal_eq_11 = turn == signal_const_1;
    assign signal_and_12 = signal_eq_11 & signal_not_11;
    assign signal_and_13 = signal_and_12 & signal_not_8;
    always @(posedge signal_wire_19) begin
        if (signal_wire_18)
            mine_1 <= signal_const_1;
        else
            mine_1 <= signal_and_13;
    end
    assign signal_mux_10 = mine_1 ? signal_wire_5 : last_1;
    assign words_0 = signal_mux_10;
    assign words_1 = signal_mux_2;
    assign whose_turn = turn;
    assign keeps_0 = keeps$0;
    assign keeps_1 = keeps$1;
    assign host_write = host_write_0;
    assign written$valid = write;
    assign written$value = write_addr;

endmodule
module usb_rx (
    clock,
    clear,
    dp,
    dm,
    bit$valid,
    bit$value,
    packet_active,
    sync_seen,
    packet_end,
    stuff_error,
    aligned,
    word$valid,
    word$value
);

    input clock;
    input clear;
    input [1:0] dp;
    input [1:0] dm;
    output bit$valid;
    output bit$value;
    output packet_active;
    output sync_seen;
    output packet_end;
    output stuff_error;
    output aligned;
    output word$valid;
    output [15:0] word$value;

    wire [15:0] signal_const;
    wire [7:0] signal_select;
    wire [7:0] signal_const_1;
    wire [15:0] signal_cat;
    reg [15:0] signal_reg;
    wire [15:0] word;
    wire [14:0] signal_select_1;
    wire [15:0] word_next;
    wire [15:0] signal_mux;
    reg [15:0] signal_reg_1;
    wire signal_const_3;
    wire [3:0] signal_const_4;
    wire signal_eq;
    wire half_word;
    wire [3:0] signal_const_5;
    wire signal_eq_1;
    wire signal_and;
    wire word_valid;
    reg signal_reg_2;
    wire [2:0] signal_const_7;
    wire [3:0] signal_const_8;
    wire [3:0] signal_const_10;
    wire [3:0] signal_add;
    wire [3:0] signal_mux_1;
    wire [3:0] signal_mux_2;
    reg [3:0] signal_reg_3;
    wire [3:0] word_bits;
    wire [2:0] signal_select_2;
    wire signal_eq_2;
    reg signal_reg_4;
    reg signal_reg_5;
    wire finishes;
    reg signal_reg_6;
    reg signal_reg_7;
    wire signal_eq_3;
    reg signal_reg_8;
    wire signal_not;
    wire signal_not_1;
    wire [1:0] signal_const_16;
    wire [2:0] signal_const_17;
    wire signal_eq_4;
    wire signal_and_1;
    wire signal_or;
    wire over;
    wire [1:0] signal_mux_3;
    wire ends;
    wire [1:0] signal_mux_4;
    wire [2:0] signal_const_18;
    wire [2:0] signal_const_20;
    wire [2:0] signal_add_1;
    wire signal_not_2;
    wire signal_and_2;
    wire [2:0] signal_mux_5;
    wire [2:0] signal_add_2;
    wire signal_not_3;
    wire resting;
    wire [2:0] signal_mux_6;
    wire [1:0] signal_const_25;
    wire signal_eq_5;
    wire broken;
    wire [2:0] signal_mux_7;
    wire [2:0] signal_mux_8;
    wire [2:0] signal_mux_9;
    reg [2:0] signal_reg_9;
    wire [2:0] ones;
    wire full_run;
    wire signal_not_4;
    wire signal_and_3;
    wire signal_and_4;
    wire stuff_error_0;
    wire [1:0] signal_mux_10;
    wire signal_not_5;
    wire signal_and_5;
    wire signal_and_6;
    wire found;
    wire [1:0] signal_mux_11;
    wire [1:0] signal_const_28;
    wire [1:0] signal_add_3;
    wire signal_not_6;
    wire signal_not_7;
    wire signal_and_7;
    wire signal_and_8;
    wire [1:0] signal_mux_12;
    wire [1:0] signal_mux_13;
    reg [1:0] signal_reg_10;
    wire [1:0] zeros;
    wire synced;
    wire signal_not_8;
    wire decoded;
    wire signal_and_9;
    wire signal_not_9;
    wire signal_not_10;
    wire se0;
    wire signal_or_1;
    wire signal_eq_6;
    wire hunting;
    wire missed;
    wire [1:0] signal_mux_14;
    wire signal_not_11;
    reg was_low;
    wire signal_not_12;
    wire signal_select_3;
    wire signal_and_10;
    wire [1:0] signal_wire;
    wire signal_select_4;
    wire signal_and_11;
    wire minus;
    wire signal_and_12;
    wire signal_and_13;
    wire plus;
    wire signal_not_13;
    wire [2:0] signal_const_32;
    wire centres$1;
    wire [2:0] signal_add_4;
    wire signal_select_5;
    wire edges$1;
    wire [2:0] positions$1;
    reg [2:0] signal_reg_11;
    wire [2:0] phase;
    wire [2:0] signal_add_5;
    wire signal_wire_1;
    wire signal_wire_2;
    wire signal_select_6;
    reg last_dp;
    wire [1:0] signal_wire_3;
    wire signal_select_7;
    wire edges$0;
    wire [2:0] positions$0;
    wire centres$0;
    wire any;
    wire signal_eq_7;
    wire signal_and_14;
    wire signal_and_15;
    wire signal_and_16;
    wire start;
    wire [1:0] signal_mux_15;
    reg [1:0] signal_cases;
    wire [1:0] signal_wire_4;
    (* fsm_encoding="one_hot" *)
    reg [1:0] sm;
    wire [1:0] signal_const_41;
    wire signal_eq_8;
    wire receiving;
    wire signal_and_17;
    wire taken;
    reg signal_reg_12;
    assign signal_const = 16'b0000000000000000;
    assign signal_select = word[15:8];
    assign signal_const_1 = 8'b00000000;
    assign signal_cat = { signal_const_1,
                          signal_select };
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg <= signal_const;
        else
            if (taken)
                signal_reg <= word_next;
    end
    assign word = signal_reg;
    assign signal_select_1 = word[15:1];
    assign word_next = { decoded,
                         signal_select_1 };
    assign signal_mux = half_word ? signal_cat : word_next;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_1 <= signal_const;
        else
            if (word_valid)
                signal_reg_1 <= signal_mux;
    end
    assign signal_const_3 = 1'b0;
    assign signal_const_4 = 4'b1000;
    assign signal_eq = word_bits == signal_const_4;
    assign half_word = ends & signal_eq;
    assign signal_const_5 = 4'b1111;
    assign signal_eq_1 = word_bits == signal_const_5;
    assign signal_and = taken & signal_eq_1;
    assign word_valid = signal_and | half_word;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_2 <= signal_const_3;
        else
            signal_reg_2 <= word_valid;
    end
    assign signal_const_7 = 3'b000;
    assign signal_const_8 = 4'b0000;
    assign signal_const_10 = 4'b0001;
    assign signal_add = word_bits + signal_const_10;
    assign signal_mux_1 = taken ? signal_add : word_bits;
    assign signal_mux_2 = found ? signal_const_8 : signal_mux_1;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_3 <= signal_const_8;
        else
            signal_reg_3 <= signal_mux_2;
    end
    assign word_bits = signal_reg_3;
    assign signal_select_2 = word_bits[2:0];
    assign signal_eq_2 = signal_select_2 == signal_const_7;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_4 <= signal_const_3;
        else
            if (finishes)
                signal_reg_4 <= signal_eq_2;
    end
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_5 <= signal_const_3;
        else
            signal_reg_5 <= stuff_error_0;
    end
    assign finishes = ends | stuff_error_0;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_6 <= signal_const_3;
        else
            signal_reg_6 <= finishes;
    end
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_7 <= signal_const_3;
        else
            signal_reg_7 <= found;
    end
    assign signal_eq_3 = signal_const_41 == sm;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_8 <= signal_const_3;
        else
            if (taken)
                signal_reg_8 <= decoded;
    end
    assign signal_not = ~ full_run;
    assign signal_not_1 = ~ se0;
    assign signal_const_16 = 2'b00;
    assign signal_const_17 = 3'b111;
    assign signal_eq_4 = ones == signal_const_17;
    assign signal_and_1 = resting & signal_eq_4;
    assign signal_or = se0 | signal_and_1;
    assign over = broken & signal_or;
    assign signal_mux_3 = over ? signal_const_16 : sm;
    assign ends = receiving & se0;
    assign signal_mux_4 = ends ? signal_const_16 : sm;
    assign signal_const_18 = 3'b110;
    assign signal_const_20 = 3'b001;
    assign signal_add_1 = ones + signal_const_20;
    assign signal_not_2 = ~ full_run;
    assign signal_and_2 = decoded & signal_not_2;
    assign signal_mux_5 = signal_and_2 ? signal_add_1 : signal_const_7;
    assign signal_add_2 = ones + signal_const_20;
    assign signal_not_3 = ~ minus;
    assign resting = plus & signal_not_3;
    assign signal_mux_6 = resting ? signal_add_2 : signal_const_7;
    assign signal_const_25 = 2'b11;
    assign signal_eq_5 = signal_const_25 == sm;
    assign broken = signal_eq_5 & any;
    assign signal_mux_7 = broken ? signal_mux_6 : ones;
    assign signal_mux_8 = receiving ? signal_mux_5 : signal_mux_7;
    assign signal_mux_9 = found ? signal_const_20 : signal_mux_8;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_9 <= signal_const_7;
        else
            signal_reg_9 <= signal_mux_9;
    end
    assign ones = signal_reg_9;
    assign full_run = ones == signal_const_18;
    assign signal_not_4 = ~ se0;
    assign signal_and_3 = receiving & signal_not_4;
    assign signal_and_4 = signal_and_3 & full_run;
    assign stuff_error_0 = signal_and_4 & decoded;
    assign signal_mux_10 = stuff_error_0 ? signal_const_25 : signal_mux_4;
    assign signal_not_5 = ~ se0;
    assign signal_and_5 = hunting & signal_not_5;
    assign signal_and_6 = signal_and_5 & decoded;
    assign found = signal_and_6 & synced;
    assign signal_mux_11 = found ? signal_const_41 : sm;
    assign signal_const_28 = 2'b01;
    assign signal_add_3 = zeros + signal_const_28;
    assign signal_not_6 = ~ synced;
    assign signal_not_7 = ~ decoded;
    assign signal_and_7 = hunting & signal_not_7;
    assign signal_and_8 = signal_and_7 & signal_not_6;
    assign signal_mux_12 = signal_and_8 ? signal_add_3 : zeros;
    assign signal_mux_13 = start ? signal_const_28 : signal_mux_12;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_10 <= signal_const_16;
        else
            signal_reg_10 <= signal_mux_13;
    end
    assign zeros = signal_reg_10;
    assign synced = zeros == signal_const_25;
    assign signal_not_8 = ~ synced;
    assign decoded = plus ^ was_low;
    assign signal_and_9 = decoded & signal_not_8;
    assign signal_not_9 = ~ minus;
    assign signal_not_10 = ~ plus;
    assign se0 = signal_not_10 & signal_not_9;
    assign signal_or_1 = se0 | signal_and_9;
    assign signal_eq_6 = signal_const_28 == sm;
    assign hunting = signal_eq_6 & any;
    assign missed = hunting & signal_or_1;
    assign signal_mux_14 = missed ? signal_const_16 : signal_mux_11;
    assign signal_not_11 = ~ plus;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            was_low <= signal_const_3;
        else
            if (any)
                was_low <= signal_not_11;
    end
    assign signal_not_12 = ~ was_low;
    assign signal_select_3 = signal_wire[1:1];
    assign signal_and_10 = centres$1 & signal_select_3;
    assign signal_wire = dm;
    assign signal_select_4 = signal_wire[0:0];
    assign signal_and_11 = centres$0 & signal_select_4;
    assign minus = signal_and_11 | signal_and_10;
    assign signal_and_12 = centres$1 & signal_select_5;
    assign signal_and_13 = centres$0 & signal_select_7;
    assign plus = signal_and_13 | signal_and_12;
    assign signal_not_13 = ~ plus;
    assign signal_const_32 = 3'b100;
    assign centres$1 = positions$1 == signal_const_32;
    assign signal_add_4 = positions$0 + signal_const_20;
    assign signal_select_5 = signal_wire_3[1:1];
    assign edges$1 = signal_select_5 ^ signal_select_7;
    assign positions$1 = edges$1 ? signal_const_7 : signal_add_4;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_11 <= signal_const_7;
        else
            signal_reg_11 <= positions$1;
    end
    assign phase = signal_reg_11;
    assign signal_add_5 = phase + signal_const_20;
    assign signal_wire_1 = clear;
    assign signal_wire_2 = clock;
    assign signal_select_6 = signal_wire_3[1:1];
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            last_dp <= signal_const_3;
        else
            last_dp <= signal_select_6;
    end
    assign signal_wire_3 = dp;
    assign signal_select_7 = signal_wire_3[0:0];
    assign edges$0 = signal_select_7 ^ last_dp;
    assign positions$0 = edges$0 ? signal_const_7 : signal_add_5;
    assign centres$0 = positions$0 == signal_const_32;
    assign any = centres$0 | centres$1;
    assign signal_eq_7 = signal_const_16 == sm;
    assign signal_and_14 = signal_eq_7 & any;
    assign signal_and_15 = signal_and_14 & signal_not_13;
    assign signal_and_16 = signal_and_15 & minus;
    assign start = signal_and_16 & signal_not_12;
    assign signal_mux_15 = start ? signal_const_28 : sm;
    always @* begin
        case (sm)
        2'b00:
            signal_cases <= signal_mux_15;
        2'b01:
            signal_cases <= signal_mux_14;
        2'b10:
            signal_cases <= signal_mux_10;
        2'b11:
            signal_cases <= signal_mux_3;
        default:
            signal_cases <= sm;
        endcase
    end
    assign signal_wire_4 = signal_cases;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            sm <= signal_const_16;
        else
            sm <= signal_wire_4;
    end
    assign signal_const_41 = 2'b10;
    assign signal_eq_8 = signal_const_41 == sm;
    assign receiving = signal_eq_8 & any;
    assign signal_and_17 = receiving & signal_not_1;
    assign taken = signal_and_17 & signal_not;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_12 <= signal_const_3;
        else
            signal_reg_12 <= taken;
    end
    assign bit$valid = signal_reg_12;
    assign bit$value = signal_reg_8;
    assign packet_active = signal_eq_3;
    assign sync_seen = signal_reg_7;
    assign packet_end = signal_reg_6;
    assign stuff_error = signal_reg_5;
    assign aligned = signal_reg_4;
    assign word$valid = signal_reg_2;
    assign word$value = signal_reg_1;

endmodule
module usb_frame_rx (
    clock,
    clear,
    dp,
    dm,
    control$arm,
    control$base,
    control$rearm,
    may_write,
    other_selected,
    write$valid,
    write$addr,
    write$data,
    ready,
    status$words,
    status$finished,
    status$crc5_ok,
    status$crc16_ok,
    status$good,
    status$half,
    status$aligned,
    status$stuff_error,
    status$dropped,
    status$receiving,
    status$armed
);

    input clock;
    input clear;
    input [1:0] dp;
    input [1:0] dm;
    input control$arm;
    input [8:0] control$base;
    input control$rearm;
    input may_write;
    input other_selected;
    output write$valid;
    output [8:0] write$addr;
    output [15:0] write$data;
    output ready;
    output [9:0] status$words;
    output status$finished;
    output status$crc5_ok;
    output status$crc16_ok;
    output status$good;
    output status$half;
    output status$aligned;
    output status$stuff_error;
    output status$dropped;
    output status$receiving;
    output status$armed;

    wire signal_const;
    wire signal_not;
    wire signal_and;
    wire signal_and_1;
    wire signal_and_2;
    wire signal_not_1;
    wire signal_and_3;
    wire lost;
    wire signal_or;
    wire signal_mux;
    wire signal_mux_1;
    wire signal_wire;
    reg dropped;
    wire signal_mux_2;
    wire signal_mux_3;
    wire signal_wire_1;
    reg half;
    wire [3:0] signal_const_3;
    wire [2:0] signal_select;
    wire [3:0] signal_cat;
    wire [3:0] signal_wire_2;
    reg [3:0] pid_first;
    wire signal_select_1;
    wire signal_eq;
    wire signal_not_2;
    wire signal_and_4;
    wire signal_select_2;
    wire signal_not_3;
    wire pid_bit;
    wire signal_and_5;
    wire signal_mux_4;
    wire signal_mux_5;
    wire signal_wire_3;
    reg pid_ok;
    wire signal_select_3;
    wire signal_mux_6;
    wire signal_mux_7;
    wire signal_wire_4;
    reg stuff_error;
    wire signal_not_4;
    wire signal_select_4;
    wire signal_mux_8;
    wire signal_mux_9;
    wire signal_wire_5;
    reg aligned;
    wire signal_and_6;
    wire [9:0] signal_const_7;
    wire signal_eq_1;
    wire signal_and_7;
    wire signal_mux_10;
    wire signal_mux_11;
    wire signal_wire_6;
    reg three_bytes;
    wire signal_and_8;
    wire signal_and_9;
    wire [2:0] signal_const_9;
    wire signal_lt;
    wire signal_not_5;
    wire signal_and_10;
    wire signal_and_11;
    wire signal_mux_12;
    wire signal_mux_13;
    wire signal_wire_7;
    reg data_pid;
    wire signal_mux_14;
    wire signal_and_12;
    wire good;
    wire [15:0] signal_const_11;
    wire [15:0] signal_const_12;
    wire [15:0] signal_const_13;
    wire [15:0] signal_const_14;
    wire [15:0] signal_xor;
    wire [14:0] signal_select_5;
    wire [15:0] signal_cat_1;
    wire signal_select_6;
    wire signal_xor_1;
    wire [15:0] signal_mux_15;
    wire signal_and_13;
    wire [15:0] signal_mux_16;
    wire [15:0] signal_mux_17;
    reg [15:0] signal_reg;
    wire [15:0] crc16;
    wire signal_eq_2;
    wire signal_mux_18;
    wire signal_mux_19;
    wire signal_wire_8;
    reg crc16_ok;
    wire [4:0] signal_const_17;
    wire [4:0] signal_const_18;
    wire [4:0] signal_const_19;
    wire [4:0] signal_const_20;
    wire [4:0] signal_xor_2;
    wire [3:0] signal_select_7;
    wire [4:0] signal_cat_2;
    wire signal_select_8;
    wire signal_select_9;
    wire signal_xor_3;
    wire [4:0] signal_mux_20;
    wire [2:0] signal_const_23;
    wire [2:0] signal_const_24;
    wire [2:0] signal_const_26;
    wire [2:0] signal_add;
    wire [2:0] signal_mux_21;
    wire [2:0] signal_mux_22;
    reg [2:0] signal_reg_1;
    wire [2:0] pid_bits;
    wire signal_eq_3;
    wire signal_and_14;
    wire signal_mux_23;
    wire signal_mux_24;
    reg signal_reg_2;
    wire past_pid;
    wire signal_select_10;
    wire packet_bit;
    wire signal_and_15;
    wire [4:0] signal_mux_25;
    wire [4:0] signal_mux_26;
    reg [4:0] signal_reg_3;
    wire [4:0] crc5;
    wire signal_eq_4;
    wire signal_mux_27;
    wire signal_mux_28;
    wire signal_wire_9;
    reg crc5_ok;
    wire signal_not_6;
    wire signal_mux_29;
    wire signal_mux_30;
    wire signal_wire_10;
    reg ended;
    wire finished;
    wire [15:0] signal_select_11;
    reg [15:0] signal_reg_4;
    wire [8:0] signal_select_12;
    wire signal_not_7;
    wire [10:0] signal_const_29;
    wire [9:0] signal_const_30;
    wire [9:0] signal_add_1;
    wire [9:0] signal_const_34;
    wire full;
    wire signal_not_8;
    wire signal_and_16;
    wire [9:0] signal_mux_31;
    wire signal_or_1;
    wire [9:0] signal_mux_32;
    reg [9:0] signal_reg_5;
    wire [9:0] words;
    reg [9:0] index;
    wire [10:0] signal_cat_3;
    wire [8:0] signal_wire_11;
    wire [1:0] signal_const_35;
    wire [10:0] signal_cat_4;
    wire [10:0] addr;
    wire fits;
    wire signal_not_9;
    wire signal_wire_12;
    wire signal_wire_13;
    wire signal_or_2;
    wire leaves;
    wire signal_mux_33;
    wire signal_select_13;
    wire takes;
    wire signal_mux_34;
    wire signal_select_14;
    wire signal_wire_14;
    wire signal_not_10;
    wire [1:0] signal_wire_15;
    wire [1:0] signal_wire_16;
    wire [23:0] signal_inst;
    wire signal_select_15;
    wire signal_wire_17;
    wire signal_wire_18;
    wire vdd;
    wire gnd;
    wire signal_mux_35;
    wire signal_mux_36;
    wire signal_mux_37;
    reg signal_reg_6;
    wire receiving;
    wire ends;
    wire signal_and_17;
    wire signal_mux_38;
    wire signal_mux_39;
    reg signal_reg_7;
    wire armed;
    wire starts;
    wire signal_wire_19;
    wire signal_or_3;
    wire signal_mux_40;
    reg signal_reg_8;
    wire pending;
    wire signal_and_18;
    wire ready_0;
    wire writes;
    assign signal_const = 1'b0;
    assign signal_not = ~ leaves;
    assign signal_and = takes & pending;
    assign signal_and_1 = signal_and & signal_not;
    assign signal_and_2 = takes & signal_wire_12;
    assign signal_not_1 = ~ ready_0;
    assign signal_and_3 = leaves & signal_not_1;
    assign lost = signal_and_3 | signal_and_2;
    assign signal_or = lost | signal_and_1;
    assign signal_mux = signal_or ? vdd : dropped;
    assign signal_mux_1 = signal_or_3 ? gnd : signal_mux;
    assign signal_wire = signal_mux_1;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            dropped <= signal_const;
        else
            dropped <= signal_wire;
    end
    assign signal_mux_2 = ends ? signal_select_13 : half;
    assign signal_mux_3 = signal_or_3 ? gnd : signal_mux_2;
    assign signal_wire_1 = signal_mux_3;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            half <= signal_const;
        else
            half <= signal_wire_1;
    end
    assign signal_const_3 = 4'b0000;
    assign signal_select = pid_first[3:1];
    assign signal_cat = { signal_select_8,
                          signal_select };
    assign signal_wire_2 = signal_cat;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            pid_first <= signal_const_3;
        else
            if (pid_bit)
                pid_first <= signal_wire_2;
    end
    assign signal_select_1 = pid_first[0:0];
    assign signal_eq = signal_select_8 == signal_select_1;
    assign signal_not_2 = ~ signal_eq;
    assign signal_and_4 = pid_ok & signal_not_2;
    assign signal_select_2 = pid_bits[2:2];
    assign signal_not_3 = ~ past_pid;
    assign pid_bit = packet_bit & signal_not_3;
    assign signal_and_5 = pid_bit & signal_select_2;
    assign signal_mux_4 = signal_and_5 ? signal_and_4 : pid_ok;
    assign signal_mux_5 = starts ? vdd : signal_mux_4;
    assign signal_wire_3 = signal_mux_5;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            pid_ok <= signal_const;
        else
            pid_ok <= signal_wire_3;
    end
    assign signal_select_3 = signal_inst[5:5];
    assign signal_mux_6 = ends ? signal_select_3 : stuff_error;
    assign signal_mux_7 = signal_or_3 ? gnd : signal_mux_6;
    assign signal_wire_4 = signal_mux_7;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            stuff_error <= signal_const;
        else
            stuff_error <= signal_wire_4;
    end
    assign signal_not_4 = ~ stuff_error;
    assign signal_select_4 = signal_inst[6:6];
    assign signal_mux_8 = ends ? signal_select_4 : aligned;
    assign signal_mux_9 = signal_or_3 ? gnd : signal_mux_8;
    assign signal_wire_5 = signal_mux_9;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            aligned <= signal_const;
        else
            aligned <= signal_wire_5;
    end
    assign signal_and_6 = crc16_ok & aligned;
    assign signal_const_7 = 10'b0000000001;
    assign signal_eq_1 = words == signal_const_7;
    assign signal_and_7 = signal_select_13 & signal_eq_1;
    assign signal_mux_10 = ends ? signal_and_7 : three_bytes;
    assign signal_mux_11 = signal_or_3 ? gnd : signal_mux_10;
    assign signal_wire_6 = signal_mux_11;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            three_bytes <= signal_const;
        else
            three_bytes <= signal_wire_6;
    end
    assign signal_and_8 = crc5_ok & three_bytes;
    assign signal_and_9 = data_pid & signal_select_8;
    assign signal_const_9 = 3'b010;
    assign signal_lt = pid_bits < signal_const_9;
    assign signal_not_5 = ~ past_pid;
    assign signal_and_10 = packet_bit & signal_not_5;
    assign signal_and_11 = signal_and_10 & signal_lt;
    assign signal_mux_12 = signal_and_11 ? signal_and_9 : data_pid;
    assign signal_mux_13 = starts ? vdd : signal_mux_12;
    assign signal_wire_7 = signal_mux_13;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            data_pid <= signal_const;
        else
            data_pid <= signal_wire_7;
    end
    assign signal_mux_14 = data_pid ? signal_and_6 : signal_and_8;
    assign signal_and_12 = signal_mux_14 & signal_not_4;
    assign good = signal_and_12 & pid_ok;
    assign signal_const_11 = 16'b1011000000000001;
    assign signal_const_12 = 16'b0000000000000000;
    assign signal_const_13 = 16'b1111111111111111;
    assign signal_const_14 = 16'b1010000000000001;
    assign signal_xor = signal_cat_1 ^ signal_const_14;
    assign signal_select_5 = crc16[15:1];
    assign signal_cat_1 = { signal_const,
                            signal_select_5 };
    assign signal_select_6 = crc16[0:0];
    assign signal_xor_1 = signal_select_6 ^ signal_select_8;
    assign signal_mux_15 = signal_xor_1 ? signal_xor : signal_cat_1;
    assign signal_and_13 = packet_bit & past_pid;
    assign signal_mux_16 = signal_and_13 ? signal_mux_15 : crc16;
    assign signal_mux_17 = starts ? signal_const_13 : signal_mux_16;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            signal_reg <= signal_const_12;
        else
            signal_reg <= signal_mux_17;
    end
    assign crc16 = signal_reg;
    assign signal_eq_2 = crc16 == signal_const_11;
    assign signal_mux_18 = ends ? signal_eq_2 : crc16_ok;
    assign signal_mux_19 = signal_or_3 ? gnd : signal_mux_18;
    assign signal_wire_8 = signal_mux_19;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            crc16_ok <= signal_const;
        else
            crc16_ok <= signal_wire_8;
    end
    assign signal_const_17 = 5'b00110;
    assign signal_const_18 = 5'b00000;
    assign signal_const_19 = 5'b11111;
    assign signal_const_20 = 5'b10100;
    assign signal_xor_2 = signal_cat_2 ^ signal_const_20;
    assign signal_select_7 = crc5[4:1];
    assign signal_cat_2 = { signal_const,
                            signal_select_7 };
    assign signal_select_8 = signal_inst[1:1];
    assign signal_select_9 = crc5[0:0];
    assign signal_xor_3 = signal_select_9 ^ signal_select_8;
    assign signal_mux_20 = signal_xor_3 ? signal_xor_2 : signal_cat_2;
    assign signal_const_23 = 3'b111;
    assign signal_const_24 = 3'b000;
    assign signal_const_26 = 3'b001;
    assign signal_add = pid_bits + signal_const_26;
    assign signal_mux_21 = packet_bit ? signal_add : pid_bits;
    assign signal_mux_22 = starts ? signal_const_24 : signal_mux_21;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            signal_reg_1 <= signal_const_24;
        else
            signal_reg_1 <= signal_mux_22;
    end
    assign pid_bits = signal_reg_1;
    assign signal_eq_3 = pid_bits == signal_const_23;
    assign signal_and_14 = packet_bit & signal_eq_3;
    assign signal_mux_23 = signal_and_14 ? vdd : past_pid;
    assign signal_mux_24 = starts ? gnd : signal_mux_23;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            signal_reg_2 <= signal_const;
        else
            signal_reg_2 <= signal_mux_24;
    end
    assign past_pid = signal_reg_2;
    assign signal_select_10 = signal_inst[0:0];
    assign packet_bit = receiving & signal_select_10;
    assign signal_and_15 = packet_bit & past_pid;
    assign signal_mux_25 = signal_and_15 ? signal_mux_20 : crc5;
    assign signal_mux_26 = starts ? signal_const_19 : signal_mux_25;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            signal_reg_3 <= signal_const_18;
        else
            signal_reg_3 <= signal_mux_26;
    end
    assign crc5 = signal_reg_3;
    assign signal_eq_4 = crc5 == signal_const_17;
    assign signal_mux_27 = ends ? signal_eq_4 : crc5_ok;
    assign signal_mux_28 = signal_or_3 ? gnd : signal_mux_27;
    assign signal_wire_9 = signal_mux_28;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            crc5_ok <= signal_const;
        else
            crc5_ok <= signal_wire_9;
    end
    assign signal_not_6 = ~ pending;
    assign signal_mux_29 = ends ? vdd : ended;
    assign signal_mux_30 = signal_or_3 ? gnd : signal_mux_29;
    assign signal_wire_10 = signal_mux_30;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            ended <= signal_const;
        else
            ended <= signal_wire_10;
    end
    assign finished = ended & signal_not_6;
    assign signal_select_11 = signal_inst[23:8];
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            signal_reg_4 <= signal_const_12;
        else
            if (takes)
                signal_reg_4 <= signal_select_11;
    end
    assign signal_select_12 = addr[8:0];
    assign signal_not_7 = ~ signal_wire_12;
    assign signal_const_29 = 11'b01000000000;
    assign signal_const_30 = 10'b0000000000;
    assign signal_add_1 = words + signal_const_7;
    assign signal_const_34 = 10'b1111111111;
    assign full = words == signal_const_34;
    assign signal_not_8 = ~ full;
    assign signal_and_16 = takes & signal_not_8;
    assign signal_mux_31 = signal_and_16 ? signal_add_1 : words;
    assign signal_or_1 = signal_wire_19 | starts;
    assign signal_mux_32 = signal_or_1 ? signal_const_30 : signal_mux_31;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            signal_reg_5 <= signal_const_30;
        else
            signal_reg_5 <= signal_mux_32;
    end
    assign words = signal_reg_5;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            index <= signal_const_30;
        else
            if (takes)
                index <= words;
    end
    assign signal_cat_3 = { gnd,
                            index };
    assign signal_wire_11 = control$base;
    assign signal_const_35 = 2'b00;
    assign signal_cat_4 = { signal_const_35,
                            signal_wire_11 };
    assign addr = signal_cat_4 + signal_cat_3;
    assign fits = addr < signal_const_29;
    assign signal_not_9 = ~ signal_wire_12;
    assign signal_wire_12 = other_selected;
    assign signal_wire_13 = may_write;
    assign signal_or_2 = signal_wire_13 | signal_wire_12;
    assign leaves = pending & signal_or_2;
    assign signal_mux_33 = leaves ? gnd : pending;
    assign signal_select_13 = signal_inst[7:7];
    assign takes = receiving & signal_select_13;
    assign signal_mux_34 = takes ? signal_not_9 : signal_mux_33;
    assign signal_select_14 = signal_inst[3:3];
    assign signal_wire_14 = control$rearm;
    assign signal_not_10 = ~ signal_wire_14;
    assign signal_wire_15 = dm;
    assign signal_wire_16 = dp;
    usb_rx
        usb_rx
        ( .clock(signal_wire_18),
          .clear(signal_wire_17),
          .dp(signal_wire_16),
          .dm(signal_wire_15),
          .bit$valid(signal_inst[0:0]),
          .bit$value(signal_inst[1:1]),
          .packet_active(signal_inst[2:2]),
          .sync_seen(signal_inst[3:3]),
          .packet_end(signal_inst[4:4]),
          .stuff_error(signal_inst[5:5]),
          .aligned(signal_inst[6:6]),
          .word$valid(signal_inst[7:7]),
          .word$value(signal_inst[23:8]) );
    assign signal_select_15 = signal_inst[4:4];
    assign signal_wire_17 = clear;
    assign signal_wire_18 = clock;
    assign vdd = 1'b1;
    assign gnd = 1'b0;
    assign signal_mux_35 = ends ? gnd : receiving;
    assign signal_mux_36 = starts ? vdd : signal_mux_35;
    assign signal_mux_37 = signal_wire_19 ? gnd : signal_mux_36;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            signal_reg_6 <= signal_const;
        else
            signal_reg_6 <= signal_mux_37;
    end
    assign receiving = signal_reg_6;
    assign ends = receiving & signal_select_15;
    assign signal_and_17 = ends & signal_not_10;
    assign signal_mux_38 = signal_and_17 ? gnd : armed;
    assign signal_mux_39 = signal_wire_19 ? vdd : signal_mux_38;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            signal_reg_7 <= signal_const;
        else
            signal_reg_7 <= signal_mux_39;
    end
    assign armed = signal_reg_7;
    assign starts = armed & signal_select_14;
    assign signal_wire_19 = control$arm;
    assign signal_or_3 = signal_wire_19 | starts;
    assign signal_mux_40 = signal_or_3 ? gnd : signal_mux_34;
    always @(posedge signal_wire_18) begin
        if (signal_wire_17)
            signal_reg_8 <= signal_const;
        else
            signal_reg_8 <= signal_mux_40;
    end
    assign pending = signal_reg_8;
    assign signal_and_18 = pending & fits;
    assign ready_0 = signal_and_18 & signal_not_7;
    assign writes = ready_0 & signal_wire_13;
    assign write$valid = writes;
    assign write$addr = signal_select_12;
    assign write$data = signal_reg_4;
    assign ready = ready_0;
    assign status$words = words;
    assign status$finished = finished;
    assign status$crc5_ok = crc5_ok;
    assign status$crc16_ok = crc16_ok;
    assign status$good = good;
    assign status$half = half;
    assign status$aligned = aligned;
    assign status$stuff_error = stuff_error;
    assign status$dropped = dropped;
    assign status$receiving = receiving;
    assign status$armed = armed;

endmodule
module edge_stamps (
    clock,
    clear,
    pads,
    now,
    control$mask,
    control$flush,
    control$pop,
    control$engine,
    head$time,
    head$pins,
    level,
    lost
);

    input clock;
    input clear;
    input [19:0] pads;
    input [23:0] now;
    input [19:0] control$mask;
    input control$flush;
    input control$pop;
    input control$engine;
    output [23:0] head$time;
    output [19:0] head$pins;
    output [2:0] level;
    output lost;

    wire signal_const;
    wire gnd;
    wire vdd;
    wire signal_and;
    wire signal_mux;
    wire signal_mux_1;
    wire signal_wire;
    reg lost_0;
    wire [19:0] signal_select;
    wire [43:0] signal_const_1;
    wire signal_or;
    reg [43:0] data_before_collision;
    wire [23:0] signal_wire_1;
    wire [43:0] signal_cat;
    (* RAM_STYLE="block" *)
    reg [43:0] signal_multiport_mem[0:3];
    wire [43:0] signal_mem_read_port;
    reg [43:0] ram_rbw_data;
    wire [1:0] signal_const_3;
    wire [1:0] signal_const_4;
    wire [1:0] READ_ADDRESS_NEXT;
    (* extract_reset="FALSE" *)
    reg [1:0] READ_ADDRESS;
    wire [1:0] signal_wire_2;
    wire signal_and_1;
    wire [1:0] RA;
    wire [1:0] WRITE_ADDRESS_NEXT;
    (* extract_reset="FALSE" *)
    reg [1:0] WRITE_ADDRESS;
    wire [1:0] signal_wire_3;
    wire signal_eq;
    wire signal_not;
    wire signal_and_2;
    wire signal_xor;
    wire [2:0] signal_const_8;
    wire signal_lt;
    reg used_gt_one;
    wire signal_or_1;
    wire signal_and_3;
    wire signal_and_4;
    reg collision;
    wire [43:0] memory;
    wire signal_xor_1;
    wire signal_eq_1;
    reg used_is_one;
    wire signal_and_5;
    wire signal_and_6;
    wire signal_and_7;
    wire bypass_cond;
    wire [43:0] signal_mux_2;
    reg [43:0] signal_reg;
    wire [2:0] signal_const_12;
    wire [2:0] signal_const_13;
    wire [2:0] signal_sub;
    reg [2:0] USED_MINUS_1 = 3'b111;
    wire [2:0] signal_wire_4;
    wire [2:0] signal_add;
    reg [2:0] USED_PLUS_1 = 3'b001;
    wire [2:0] signal_wire_5;
    wire [2:0] signal_mux_3;
    reg [2:0] USED;
    wire [2:0] signal_wire_6;
    wire [2:0] signal_const_19;
    wire signal_eq_2;
    reg full;
    wire signal_wire_7;
    wire signal_wire_8;
    wire signal_not_1;
    wire signal_not_2;
    wire signal_wire_9;
    wire signal_or_2;
    wire [2:0] signal_const_21;
    wire signal_lt_1;
    wire signal_not_3;
    reg nearly_full;
    wire signal_and_8;
    wire full_1;
    wire signal_not_4;
    wire [19:0] signal_const_22;
    wire [19:0] signal_wire_10;
    wire signal_wire_11;
    wire signal_wire_12;
    reg [19:0] last;
    wire [19:0] signal_wire_13;
    wire [19:0] signal_xor_2;
    wire [19:0] signal_and_9;
    wire signal_eq_3;
    wire moved;
    wire signal_and_10;
    wire WR_INT;
    wire signal_wire_14;
    wire signal_not_5;
    wire signal_wire_15;
    wire RD_INT;
    wire signal_xor_3;
    wire [2:0] USED_NEXT;
    wire signal_eq_4;
    wire signal_not_6;
    reg not_empty;
    wire signal_wire_16;
    wire signal_not_7;
    wire [43:0] signal_mux_4;
    wire [23:0] signal_select_1;
    assign signal_const = 1'b0;
    assign gnd = 1'b0;
    assign vdd = 1'b1;
    assign signal_and = moved & full_1;
    assign signal_mux = signal_and ? vdd : lost_0;
    assign signal_mux_1 = signal_wire_9 ? gnd : signal_mux;
    assign signal_wire = signal_mux_1;
    always @(posedge signal_wire_12) begin
        if (signal_wire_11)
            lost_0 <= signal_const;
        else
            lost_0 <= signal_wire;
    end
    assign signal_select = signal_mux_4[43:24];
    assign signal_const_1 = 44'b00000000000000000000000000000000000000000000;
    assign signal_or = bypass_cond | RD_INT;
    always @(posedge signal_wire_12) begin
        data_before_collision <= signal_cat;
    end
    assign signal_wire_1 = now;
    assign signal_cat = { signal_wire_13,
                          signal_wire_1 };
    always @(posedge signal_wire_12) begin
        if (signal_and_3)
            signal_multiport_mem[signal_wire_3] <= signal_cat;
    end
    assign signal_mem_read_port = signal_multiport_mem[RA];
    always @(posedge signal_wire_12) begin
        ram_rbw_data <= signal_mem_read_port;
    end
    assign signal_const_3 = 2'b00;
    assign signal_const_4 = 2'b01;
    assign READ_ADDRESS_NEXT = signal_wire_2 + signal_const_4;
    always @(posedge signal_wire_12) begin
        if (signal_or_2)
            READ_ADDRESS <= signal_const_3;
        else
            if (signal_and_1)
                READ_ADDRESS <= READ_ADDRESS_NEXT;
    end
    assign signal_wire_2 = READ_ADDRESS;
    assign signal_and_1 = RD_INT & used_gt_one;
    assign RA = signal_and_1 ? READ_ADDRESS_NEXT : signal_wire_2;
    assign WRITE_ADDRESS_NEXT = signal_wire_3 + signal_const_4;
    always @(posedge signal_wire_12) begin
        if (signal_or_2)
            WRITE_ADDRESS <= signal_const_3;
        else
            if (signal_and_3)
                WRITE_ADDRESS <= WRITE_ADDRESS_NEXT;
    end
    assign signal_wire_3 = WRITE_ADDRESS;
    assign signal_eq = signal_wire_3 == RA;
    assign signal_not = ~ RD_INT;
    assign signal_and_2 = used_is_one & signal_not;
    assign signal_xor = RD_INT ^ WR_INT;
    assign signal_const_8 = 3'b001;
    assign signal_lt = signal_const_8 < USED_NEXT;
    always @(posedge signal_wire_12) begin
        if (signal_or_2)
            used_gt_one <= signal_const;
        else
            if (signal_xor)
                used_gt_one <= signal_lt;
    end
    assign signal_or_1 = used_gt_one | signal_and_2;
    assign signal_and_3 = WR_INT & signal_or_1;
    assign signal_and_4 = signal_and_3 & signal_eq;
    always @(posedge signal_wire_12) begin
        collision <= signal_and_4;
    end
    assign memory = collision ? data_before_collision : ram_rbw_data;
    assign signal_xor_1 = RD_INT ^ WR_INT;
    assign signal_eq_1 = USED_NEXT == signal_const_8;
    always @(posedge signal_wire_12) begin
        if (signal_or_2)
            used_is_one <= signal_const;
        else
            if (signal_xor_1)
                used_is_one <= signal_eq_1;
    end
    assign signal_and_5 = used_is_one & WR_INT;
    assign signal_and_6 = signal_and_5 & RD_INT;
    assign signal_and_7 = signal_not_7 & WR_INT;
    assign bypass_cond = signal_and_7 | signal_and_6;
    assign signal_mux_2 = bypass_cond ? signal_cat : memory;
    always @(posedge signal_wire_12) begin
        if (signal_or_2)
            signal_reg <= signal_const_1;
        else
            if (signal_or)
                signal_reg <= signal_mux_2;
    end
    assign signal_const_12 = 3'b000;
    assign signal_const_13 = 3'b111;
    assign signal_sub = USED_NEXT - signal_const_8;
    always @(posedge signal_wire_12) begin
        if (signal_or_2)
            USED_MINUS_1 <= signal_const_13;
        else
            if (signal_xor_3)
                USED_MINUS_1 <= signal_sub;
    end
    assign signal_wire_4 = USED_MINUS_1;
    assign signal_add = USED_NEXT + signal_const_8;
    always @(posedge signal_wire_12) begin
        if (signal_or_2)
            USED_PLUS_1 <= signal_const_8;
        else
            if (signal_xor_3)
                USED_PLUS_1 <= signal_add;
    end
    assign signal_wire_5 = USED_PLUS_1;
    assign signal_mux_3 = RD_INT ? signal_wire_4 : signal_wire_5;
    always @(posedge signal_wire_12) begin
        if (signal_or_2)
            USED <= signal_const_12;
        else
            if (signal_xor_3)
                USED <= USED_NEXT;
    end
    assign signal_wire_6 = USED;
    assign signal_const_19 = 3'b101;
    assign signal_eq_2 = USED_NEXT == signal_const_19;
    always @(posedge signal_wire_12) begin
        if (signal_or_2)
            full <= signal_const;
        else
            if (signal_xor_3)
                full <= signal_eq_2;
    end
    assign signal_wire_7 = full;
    assign signal_wire_8 = signal_wire_7;
    assign signal_not_1 = ~ signal_wire_8;
    assign signal_not_2 = ~ signal_wire_15;
    assign signal_wire_9 = control$flush;
    assign signal_or_2 = signal_wire_11 | signal_wire_9;
    assign signal_const_21 = 3'b100;
    assign signal_lt_1 = USED_NEXT < signal_const_21;
    assign signal_not_3 = ~ signal_lt_1;
    always @(posedge signal_wire_12) begin
        if (signal_or_2)
            nearly_full <= signal_const;
        else
            if (signal_xor_3)
                nearly_full <= signal_not_3;
    end
    assign signal_and_8 = nearly_full & signal_not_2;
    assign full_1 = signal_and_8;
    assign signal_not_4 = ~ full_1;
    assign signal_const_22 = 20'b00000000000000000000;
    assign signal_wire_10 = control$mask;
    assign signal_wire_11 = clear;
    assign signal_wire_12 = clock;
    always @(posedge signal_wire_12) begin
        if (signal_wire_11)
            last <= signal_const_22;
        else
            last <= signal_wire_13;
    end
    assign signal_wire_13 = pads;
    assign signal_xor_2 = signal_wire_13 ^ last;
    assign signal_and_9 = signal_xor_2 & signal_wire_10;
    assign signal_eq_3 = signal_and_9 == signal_const_22;
    assign moved = ~ signal_eq_3;
    assign signal_and_10 = moved & signal_not_4;
    assign WR_INT = signal_and_10 & signal_not_1;
    assign signal_wire_14 = signal_not_7;
    assign signal_not_5 = ~ signal_wire_14;
    assign signal_wire_15 = control$pop;
    assign RD_INT = signal_wire_15 & signal_not_5;
    assign signal_xor_3 = RD_INT ^ WR_INT;
    assign USED_NEXT = signal_xor_3 ? signal_mux_3 : signal_wire_6;
    assign signal_eq_4 = USED_NEXT == signal_const_12;
    assign signal_not_6 = ~ signal_eq_4;
    always @(posedge signal_wire_12) begin
        if (signal_or_2)
            not_empty <= signal_const;
        else
            if (signal_xor_3)
                not_empty <= signal_not_6;
    end
    assign signal_wire_16 = not_empty;
    assign signal_not_7 = ~ signal_wire_16;
    assign signal_mux_4 = signal_not_7 ? signal_const_1 : signal_reg;
    assign signal_select_1 = signal_mux_4[23:0];
    assign head$time = signal_select_1;
    assign head$pins = signal_select;
    assign level = signal_wire_6;
    assign lost = lost_0;

endmodule
module engines (
    clock,
    clear,
    hosts$config$side_set_count_0,
    hosts$config$side_set_base_0,
    hosts$config$side_set_pindirs_0,
    hosts$config$in_base_0,
    hosts$config$in_count_0,
    hosts$config$out_base_0,
    hosts$config$out_count_0,
    hosts$config$set_base_0,
    hosts$config$set_count_0,
    hosts$config$jmp_pin_0,
    hosts$config$capture_pin_0,
    hosts$config$capture_rising_0,
    hosts$config$in_shift_right_0,
    hosts$config$out_shift_right_0,
    hosts$config$autopush_0,
    hosts$config$push_threshold_0,
    hosts$config$autopull_0,
    hosts$config$pull_threshold_0,
    hosts$config$crc_width_0,
    hosts$config$crc_poly_0,
    hosts$config$crc_init_0,
    hosts$config$crc_reflect_0,
    hosts$config$stuff_threshold_0,
    hosts$config$stuff_level_0,
    hosts$config$wrap_bottom_0,
    hosts$config$wrap_top_0,
    hosts$config$period_fraction_0,
    hosts$config$autopull_data_0,
    hosts$config$manchester_0,
    hosts$config$line_code_0,
    hosts$config$route_0,
    hosts$config$crc_poly_high_0,
    hosts$config$crc_init_high_0,
    hosts$config$crc_complement_0,
    hosts$start_0,
    hosts$program_write$valid_0,
    hosts$program_write$addr_0,
    hosts$program_write$data_0,
    hosts$data_write$valid_0,
    hosts$data_write$addr_0,
    hosts$data_write$data_0,
    hosts$tx$valid_0,
    hosts$tx$value_0,
    hosts$rx_pop_0,
    hosts$clear_irq_0,
    hosts$stop_0,
    hosts$flush_0,
    hosts$check_0,
    hosts$config_written_0,
    hosts$line_write$valid_0,
    hosts$line_write$addr_0,
    hosts$line_write$data_0,
    hosts$config$side_set_count_1,
    hosts$config$side_set_base_1,
    hosts$config$side_set_pindirs_1,
    hosts$config$in_base_1,
    hosts$config$in_count_1,
    hosts$config$out_base_1,
    hosts$config$out_count_1,
    hosts$config$set_base_1,
    hosts$config$set_count_1,
    hosts$config$jmp_pin_1,
    hosts$config$capture_pin_1,
    hosts$config$capture_rising_1,
    hosts$config$in_shift_right_1,
    hosts$config$out_shift_right_1,
    hosts$config$autopush_1,
    hosts$config$push_threshold_1,
    hosts$config$autopull_1,
    hosts$config$pull_threshold_1,
    hosts$config$crc_width_1,
    hosts$config$crc_poly_1,
    hosts$config$crc_init_1,
    hosts$config$crc_reflect_1,
    hosts$config$stuff_threshold_1,
    hosts$config$stuff_level_1,
    hosts$config$wrap_bottom_1,
    hosts$config$wrap_top_1,
    hosts$config$period_fraction_1,
    hosts$config$autopull_data_1,
    hosts$config$manchester_1,
    hosts$config$line_code_1,
    hosts$config$route_1,
    hosts$config$crc_poly_high_1,
    hosts$config$crc_init_high_1,
    hosts$config$crc_complement_1,
    hosts$start_1,
    hosts$program_write$valid_1,
    hosts$program_write$addr_1,
    hosts$program_write$data_1,
    hosts$data_write$valid_1,
    hosts$data_write$addr_1,
    hosts$data_write$data_1,
    hosts$tx$valid_1,
    hosts$tx$value_1,
    hosts$rx_pop_1,
    hosts$clear_irq_1,
    hosts$stop_1,
    hosts$flush_1,
    hosts$check_1,
    hosts$config_written_1,
    hosts$line_write$valid_1,
    hosts$line_write$addr_1,
    hosts$line_write$data_1,
    pads,
    check_setup$base,
    check_setup$loaded$valid,
    check_setup$loaded$value,
    check_setup$floor,
    check_setup$single_edge,
    start_all,
    rd,
    dm,
    frame$arm,
    frame$base,
    frame$fifty,
    frame_usb,
    frame_owner,
    stamps$mask,
    stamps$engine,
    stamps$flush,
    stamps$pop,
    engines$pin_out_0,
    engines$pin_dir_0,
    engines$pc_0,
    engines$data_ptr_0,
    engines$data_addr_0,
    engines$x_0,
    engines$y_0,
    engines$p_0,
    engines$t_0,
    engines$t_fraction_0,
    engines$osr_0,
    engines$osr_count_0,
    engines$isr_0,
    engines$isr_count_0,
    engines$now_0,
    engines$stall_0,
    engines$halted_0,
    engines$free_0,
    engines$irq_0,
    engines$fault$underflow_0,
    engines$fault$overflow_0,
    engines$fault$missed_deadline_0,
    engines$fault$decode_0,
    engines$fault$assumption_0,
    engines$faulted_0,
    engines$capture_0,
    engines$capture_armed_0,
    engines$tx_level_0,
    engines$rx_level_0,
    engines$rx_head_0,
    engines$instruction_0,
    engines$program_word_0,
    engines$decode_ok_0,
    engines$opcode_onehot_0,
    engines$wait_select_0,
    engines$crc_0,
    engines$crc_sending_0,
    engines$stuff_run_0,
    engines$flip_pending_0,
    engines$flip_bit_0,
    engines$push$valid_0,
    engines$push$value_0,
    engines$line_tx_0,
    engines$line_rx_0,
    engines$line_flag_0,
    engines$line_last_0,
    engines$line_stuff$sent_0,
    engines$line_stuff$owed_0,
    engines$line_stuff$held_0,
    engines$line_stuff$count_0,
    engines$line_stuff$draining_0,
    engines$pin_out_1,
    engines$pin_dir_1,
    engines$pc_1,
    engines$data_ptr_1,
    engines$data_addr_1,
    engines$x_1,
    engines$y_1,
    engines$p_1,
    engines$t_1,
    engines$t_fraction_1,
    engines$osr_1,
    engines$osr_count_1,
    engines$isr_1,
    engines$isr_count_1,
    engines$now_1,
    engines$stall_1,
    engines$halted_1,
    engines$free_1,
    engines$irq_1,
    engines$fault$underflow_1,
    engines$fault$overflow_1,
    engines$fault$missed_deadline_1,
    engines$fault$decode_1,
    engines$fault$assumption_1,
    engines$faulted_1,
    engines$capture_1,
    engines$capture_armed_1,
    engines$tx_level_1,
    engines$rx_level_1,
    engines$rx_head_1,
    engines$instruction_1,
    engines$program_word_1,
    engines$decode_ok_1,
    engines$opcode_onehot_1,
    engines$wait_select_1,
    engines$crc_1,
    engines$crc_sending_1,
    engines$stuff_run_1,
    engines$flip_pending_1,
    engines$flip_bit_1,
    engines$push$valid_1,
    engines$push$value_1,
    engines$line_tx_1,
    engines$line_rx_1,
    engines$line_flag_1,
    engines$line_last_1,
    engines$line_stuff$sent_1,
    engines$line_stuff$owed_1,
    engines$line_stuff$held_1,
    engines$line_stuff$count_1,
    engines$line_stuff$draining_1,
    pin_out,
    pin_dir,
    check$verdicts$busy_0,
    check$verdicts$accepted_0,
    check$verdicts$reject_pc_0,
    check$verdicts$reason_0,
    check$verdicts$busy_1,
    check$verdicts$accepted_1,
    check$verdicts$reject_pc_1,
    check$verdicts$reason_1,
    check$certified_0,
    check$certified_1,
    check$refused_0,
    check$refused_1,
    frame$words,
    frame$finished,
    frame$fcs_ok,
    frame$half,
    frame$dropped,
    frame$receiving,
    frame$armed,
    usb$words,
    usb$finished,
    usb$crc5_ok,
    usb$crc16_ok,
    usb$good,
    usb$half,
    usb$aligned,
    usb$stuff_error,
    usb$dropped,
    usb$receiving,
    usb$armed,
    stamps$head$time,
    stamps$head$pins,
    stamps$level,
    stamps$lost
);

    input clock;
    input clear;
    input [1:0] hosts$config$side_set_count_0;
    input [4:0] hosts$config$side_set_base_0;
    input hosts$config$side_set_pindirs_0;
    input [4:0] hosts$config$in_base_0;
    input [4:0] hosts$config$in_count_0;
    input [4:0] hosts$config$out_base_0;
    input [4:0] hosts$config$out_count_0;
    input [4:0] hosts$config$set_base_0;
    input [2:0] hosts$config$set_count_0;
    input [4:0] hosts$config$jmp_pin_0;
    input [4:0] hosts$config$capture_pin_0;
    input hosts$config$capture_rising_0;
    input hosts$config$in_shift_right_0;
    input hosts$config$out_shift_right_0;
    input hosts$config$autopush_0;
    input [4:0] hosts$config$push_threshold_0;
    input hosts$config$autopull_0;
    input [4:0] hosts$config$pull_threshold_0;
    input [5:0] hosts$config$crc_width_0;
    input [15:0] hosts$config$crc_poly_0;
    input [15:0] hosts$config$crc_init_0;
    input hosts$config$crc_reflect_0;
    input [4:0] hosts$config$stuff_threshold_0;
    input hosts$config$stuff_level_0;
    input [8:0] hosts$config$wrap_bottom_0;
    input [8:0] hosts$config$wrap_top_0;
    input [15:0] hosts$config$period_fraction_0;
    input hosts$config$autopull_data_0;
    input hosts$config$manchester_0;
    input hosts$config$line_code_0;
    input hosts$config$route_0;
    input [15:0] hosts$config$crc_poly_high_0;
    input [15:0] hosts$config$crc_init_high_0;
    input hosts$config$crc_complement_0;
    input hosts$start_0;
    input hosts$program_write$valid_0;
    input [8:0] hosts$program_write$addr_0;
    input [15:0] hosts$program_write$data_0;
    input hosts$data_write$valid_0;
    input [8:0] hosts$data_write$addr_0;
    input [15:0] hosts$data_write$data_0;
    input hosts$tx$valid_0;
    input [15:0] hosts$tx$value_0;
    input hosts$rx_pop_0;
    input hosts$clear_irq_0;
    input hosts$stop_0;
    input hosts$flush_0;
    input hosts$check_0;
    input hosts$config_written_0;
    input hosts$line_write$valid_0;
    input [4:0] hosts$line_write$addr_0;
    input [15:0] hosts$line_write$data_0;
    input [1:0] hosts$config$side_set_count_1;
    input [4:0] hosts$config$side_set_base_1;
    input hosts$config$side_set_pindirs_1;
    input [4:0] hosts$config$in_base_1;
    input [4:0] hosts$config$in_count_1;
    input [4:0] hosts$config$out_base_1;
    input [4:0] hosts$config$out_count_1;
    input [4:0] hosts$config$set_base_1;
    input [2:0] hosts$config$set_count_1;
    input [4:0] hosts$config$jmp_pin_1;
    input [4:0] hosts$config$capture_pin_1;
    input hosts$config$capture_rising_1;
    input hosts$config$in_shift_right_1;
    input hosts$config$out_shift_right_1;
    input hosts$config$autopush_1;
    input [4:0] hosts$config$push_threshold_1;
    input hosts$config$autopull_1;
    input [4:0] hosts$config$pull_threshold_1;
    input [5:0] hosts$config$crc_width_1;
    input [15:0] hosts$config$crc_poly_1;
    input [15:0] hosts$config$crc_init_1;
    input hosts$config$crc_reflect_1;
    input [4:0] hosts$config$stuff_threshold_1;
    input hosts$config$stuff_level_1;
    input [8:0] hosts$config$wrap_bottom_1;
    input [8:0] hosts$config$wrap_top_1;
    input [15:0] hosts$config$period_fraction_1;
    input hosts$config$autopull_data_1;
    input hosts$config$manchester_1;
    input hosts$config$line_code_1;
    input hosts$config$route_1;
    input [15:0] hosts$config$crc_poly_high_1;
    input [15:0] hosts$config$crc_init_high_1;
    input hosts$config$crc_complement_1;
    input hosts$start_1;
    input hosts$program_write$valid_1;
    input [8:0] hosts$program_write$addr_1;
    input [15:0] hosts$program_write$data_1;
    input hosts$data_write$valid_1;
    input [8:0] hosts$data_write$addr_1;
    input [15:0] hosts$data_write$data_1;
    input hosts$tx$valid_1;
    input [15:0] hosts$tx$value_1;
    input hosts$rx_pop_1;
    input hosts$clear_irq_1;
    input hosts$stop_1;
    input hosts$flush_1;
    input hosts$check_1;
    input hosts$config_written_1;
    input hosts$line_write$valid_1;
    input [4:0] hosts$line_write$addr_1;
    input [15:0] hosts$line_write$data_1;
    input [19:0] pads;
    input [8:0] check_setup$base;
    input check_setup$loaded$valid;
    input [15:0] check_setup$loaded$value;
    input check_setup$floor;
    input check_setup$single_edge;
    input start_all;
    input [1:0] rd;
    input [1:0] dm;
    input frame$arm;
    input [8:0] frame$base;
    input frame$fifty;
    input frame_usb;
    input frame_owner;
    input [19:0] stamps$mask;
    input stamps$engine;
    input stamps$flush;
    input stamps$pop;
    output [31:0] engines$pin_out_0;
    output [31:0] engines$pin_dir_0;
    output [8:0] engines$pc_0;
    output [8:0] engines$data_ptr_0;
    output [8:0] engines$data_addr_0;
    output [15:0] engines$x_0;
    output [15:0] engines$y_0;
    output [15:0] engines$p_0;
    output [23:0] engines$t_0;
    output [15:0] engines$t_fraction_0;
    output [15:0] engines$osr_0;
    output [4:0] engines$osr_count_0;
    output [15:0] engines$isr_0;
    output [4:0] engines$isr_count_0;
    output [23:0] engines$now_0;
    output [4:0] engines$stall_0;
    output engines$halted_0;
    output engines$free_0;
    output engines$irq_0;
    output engines$fault$underflow_0;
    output engines$fault$overflow_0;
    output engines$fault$missed_deadline_0;
    output engines$fault$decode_0;
    output engines$fault$assumption_0;
    output engines$faulted_0;
    output [23:0] engines$capture_0;
    output engines$capture_armed_0;
    output [3:0] engines$tx_level_0;
    output [3:0] engines$rx_level_0;
    output [15:0] engines$rx_head_0;
    output [15:0] engines$instruction_0;
    output [15:0] engines$program_word_0;
    output engines$decode_ok_0;
    output [7:0] engines$opcode_onehot_0;
    output [31:0] engines$wait_select_0;
    output [31:0] engines$crc_0;
    output engines$crc_sending_0;
    output [4:0] engines$stuff_run_0;
    output engines$flip_pending_0;
    output engines$flip_bit_0;
    output engines$push$valid_0;
    output [15:0] engines$push$value_0;
    output [3:0] engines$line_tx_0;
    output [3:0] engines$line_rx_0;
    output engines$line_flag_0;
    output engines$line_last_0;
    output engines$line_stuff$sent_0;
    output engines$line_stuff$owed_0;
    output [14:0] engines$line_stuff$held_0;
    output [3:0] engines$line_stuff$count_0;
    output engines$line_stuff$draining_0;
    output [31:0] engines$pin_out_1;
    output [31:0] engines$pin_dir_1;
    output [8:0] engines$pc_1;
    output [8:0] engines$data_ptr_1;
    output [8:0] engines$data_addr_1;
    output [15:0] engines$x_1;
    output [15:0] engines$y_1;
    output [15:0] engines$p_1;
    output [23:0] engines$t_1;
    output [15:0] engines$t_fraction_1;
    output [15:0] engines$osr_1;
    output [4:0] engines$osr_count_1;
    output [15:0] engines$isr_1;
    output [4:0] engines$isr_count_1;
    output [23:0] engines$now_1;
    output [4:0] engines$stall_1;
    output engines$halted_1;
    output engines$free_1;
    output engines$irq_1;
    output engines$fault$underflow_1;
    output engines$fault$overflow_1;
    output engines$fault$missed_deadline_1;
    output engines$fault$decode_1;
    output engines$fault$assumption_1;
    output engines$faulted_1;
    output [23:0] engines$capture_1;
    output engines$capture_armed_1;
    output [3:0] engines$tx_level_1;
    output [3:0] engines$rx_level_1;
    output [15:0] engines$rx_head_1;
    output [15:0] engines$instruction_1;
    output [15:0] engines$program_word_1;
    output engines$decode_ok_1;
    output [7:0] engines$opcode_onehot_1;
    output [31:0] engines$wait_select_1;
    output [31:0] engines$crc_1;
    output engines$crc_sending_1;
    output [4:0] engines$stuff_run_1;
    output engines$flip_pending_1;
    output engines$flip_bit_1;
    output engines$push$valid_1;
    output [15:0] engines$push$value_1;
    output [3:0] engines$line_tx_1;
    output [3:0] engines$line_rx_1;
    output engines$line_flag_1;
    output engines$line_last_1;
    output engines$line_stuff$sent_1;
    output engines$line_stuff$owed_1;
    output [14:0] engines$line_stuff$held_1;
    output [3:0] engines$line_stuff$count_1;
    output engines$line_stuff$draining_1;
    output [19:0] pin_out;
    output [19:0] pin_dir;
    output check$verdicts$busy_0;
    output check$verdicts$accepted_0;
    output [9:0] check$verdicts$reject_pc_0;
    output [4:0] check$verdicts$reason_0;
    output check$verdicts$busy_1;
    output check$verdicts$accepted_1;
    output [9:0] check$verdicts$reject_pc_1;
    output [4:0] check$verdicts$reason_1;
    output check$certified_0;
    output check$certified_1;
    output check$refused_0;
    output check$refused_1;
    output [9:0] frame$words;
    output frame$finished;
    output frame$fcs_ok;
    output frame$half;
    output frame$dropped;
    output frame$receiving;
    output frame$armed;
    output [9:0] usb$words;
    output usb$finished;
    output usb$crc5_ok;
    output usb$crc16_ok;
    output usb$good;
    output usb$half;
    output usb$aligned;
    output usb$stuff_error;
    output usb$dropped;
    output usb$receiving;
    output usb$armed;
    output [23:0] stamps$head$time;
    output [19:0] stamps$head$pins;
    output [2:0] stamps$level;
    output stamps$lost;

    wire signal_select;
    wire [2:0] signal_select_1;
    wire [19:0] signal_select_2;
    wire signal_wire;
    wire signal_wire_1;
    wire [19:0] signal_wire_2;
    wire signal_wire_3;
    wire [23:0] signal_mux;
    wire [47:0] signal_inst;
    wire [23:0] signal_select_3;
    wire signal_select_4;
    wire signal_select_5;
    wire signal_select_6;
    wire signal_select_7;
    wire signal_select_8;
    wire [9:0] signal_select_9;
    wire signal_select_10;
    wire signal_select_11;
    wire [9:0] signal_select_12;
    wire signal_const;
    wire signal_not;
    wire signal_or;
    wire signal_and;
    wire signal_mux_1;
    wire signal_const_1;
    wire signal_eq;
    wire signal_and_1;
    wire signal_mux_2;
    wire signal_wire_4;
    reg refused$1;
    wire signal_not_1;
    wire signal_or_1;
    wire signal_and_2;
    wire signal_mux_3;
    wire signal_eq_1;
    wire signal_and_3;
    wire signal_mux_4;
    wire signal_wire_5;
    reg refused$0;
    wire [4:0] signal_const_4;
    reg [4:0] verdict$1$reason;
    wire [9:0] signal_const_5;
    reg [9:0] verdict$1$reject_pc;
    reg verdict$1$accepted;
    wire signal_eq_2;
    wire signal_and_4;
    wire signal_eq_3;
    wire signal_and_5;
    wire signal_or_2;
    wire verdict$1$busy;
    wire [4:0] signal_select_13;
    wire [4:0] signal_wire_6;
    reg [4:0] verdict$0$reason;
    wire [9:0] signal_select_14;
    wire [9:0] signal_wire_7;
    reg [9:0] verdict$0$reject_pc;
    reg verdict$0$accepted;
    wire signal_eq_4;
    wire signal_and_6;
    wire signal_eq_5;
    wire signal_and_7;
    wire signal_or_3;
    wire verdict$0$busy;
    wire [31:0] signal_or_4;
    wire [19:0] signal_select_15;
    wire [31:0] signal_or_5;
    wire [31:0] signal_and_8;
    wire [31:0] signal_const_14;
    wire [31:0] signal_or_6;
    wire [31:0] signal_and_9;
    wire [31:0] signal_or_7;
    wire [19:0] signal_select_16;
    wire signal_select_17;
    wire signal_wire_8;
    wire [3:0] signal_select_18;
    wire [3:0] signal_wire_9;
    wire [14:0] signal_select_19;
    wire [14:0] signal_wire_10;
    wire signal_select_20;
    wire signal_wire_11;
    wire signal_select_21;
    wire signal_wire_12;
    wire signal_select_22;
    wire signal_wire_13;
    wire signal_select_23;
    wire signal_wire_14;
    wire [3:0] signal_select_24;
    wire [3:0] signal_wire_15;
    wire [3:0] signal_select_25;
    wire [3:0] signal_wire_16;
    wire signal_select_26;
    wire signal_wire_17;
    wire signal_select_27;
    wire signal_wire_18;
    wire [4:0] signal_select_28;
    wire [4:0] signal_wire_19;
    wire signal_select_29;
    wire signal_wire_20;
    wire [31:0] signal_select_30;
    wire [31:0] signal_wire_21;
    wire [31:0] signal_select_31;
    wire [31:0] signal_wire_22;
    wire [7:0] signal_select_32;
    wire [7:0] signal_wire_23;
    wire signal_select_33;
    wire signal_wire_24;
    wire [15:0] signal_select_34;
    wire [15:0] signal_wire_25;
    wire [15:0] signal_select_35;
    wire [15:0] signal_wire_26;
    wire [3:0] signal_select_36;
    wire [3:0] signal_wire_27;
    wire signal_select_37;
    wire signal_wire_28;
    wire [23:0] signal_select_38;
    wire [23:0] signal_wire_29;
    wire signal_select_39;
    wire signal_wire_30;
    wire signal_select_40;
    wire signal_wire_31;
    wire signal_select_41;
    wire signal_wire_32;
    wire signal_select_42;
    wire signal_wire_33;
    wire signal_select_43;
    wire signal_wire_34;
    wire signal_select_44;
    wire signal_wire_35;
    wire [4:0] signal_select_45;
    wire [4:0] signal_wire_36;
    wire [23:0] signal_select_46;
    wire [23:0] signal_wire_37;
    wire [4:0] signal_select_47;
    wire [4:0] signal_wire_38;
    wire [15:0] signal_select_48;
    wire [15:0] signal_wire_39;
    wire [4:0] signal_select_49;
    wire [4:0] signal_wire_40;
    wire [15:0] signal_select_50;
    wire [15:0] signal_wire_41;
    wire [15:0] signal_select_51;
    wire [15:0] signal_wire_42;
    wire [23:0] signal_select_52;
    wire [23:0] signal_wire_43;
    wire [15:0] signal_select_53;
    wire [15:0] signal_wire_44;
    wire [15:0] signal_select_54;
    wire [15:0] signal_wire_45;
    wire [15:0] signal_select_55;
    wire [15:0] signal_wire_46;
    wire [8:0] signal_select_56;
    wire [8:0] signal_wire_47;
    wire [8:0] signal_select_57;
    wire [8:0] signal_wire_48;
    wire signal_select_58;
    wire signal_wire_49;
    wire [3:0] signal_select_59;
    wire [3:0] signal_wire_50;
    wire [14:0] signal_select_60;
    wire [14:0] signal_wire_51;
    wire signal_select_61;
    wire signal_wire_52;
    wire signal_select_62;
    wire signal_wire_53;
    wire signal_select_63;
    wire signal_wire_54;
    wire signal_select_64;
    wire signal_wire_55;
    wire [3:0] signal_select_65;
    wire [3:0] signal_wire_56;
    wire [3:0] signal_select_66;
    wire [3:0] signal_wire_57;
    wire signal_select_67;
    wire signal_wire_58;
    wire signal_select_68;
    wire signal_wire_59;
    wire [4:0] signal_select_69;
    wire [4:0] signal_wire_60;
    wire signal_select_70;
    wire signal_wire_61;
    wire [31:0] signal_select_71;
    wire [31:0] signal_wire_62;
    wire [31:0] signal_select_72;
    wire [31:0] signal_wire_63;
    wire [7:0] signal_select_73;
    wire [7:0] signal_wire_64;
    wire signal_select_74;
    wire signal_wire_65;
    wire [15:0] signal_select_75;
    wire [15:0] signal_wire_66;
    wire [15:0] signal_select_76;
    wire [15:0] signal_wire_67;
    wire [3:0] signal_select_77;
    wire [3:0] signal_wire_68;
    wire signal_select_78;
    wire signal_wire_69;
    wire [23:0] signal_select_79;
    wire [23:0] signal_wire_70;
    wire signal_select_80;
    wire signal_wire_71;
    wire signal_select_81;
    wire signal_wire_72;
    wire signal_select_82;
    wire signal_wire_73;
    wire signal_select_83;
    wire signal_wire_74;
    wire signal_select_84;
    wire signal_wire_75;
    wire signal_select_85;
    wire signal_wire_76;
    wire [4:0] signal_select_86;
    wire [4:0] signal_wire_77;
    wire [23:0] signal_select_87;
    wire [23:0] signal_wire_78;
    wire [4:0] signal_select_88;
    wire [4:0] signal_wire_79;
    wire [15:0] signal_select_89;
    wire [15:0] signal_wire_80;
    wire [4:0] signal_select_90;
    wire [4:0] signal_wire_81;
    wire [15:0] signal_select_91;
    wire [15:0] signal_wire_82;
    wire [15:0] signal_select_92;
    wire [15:0] signal_wire_83;
    wire [23:0] signal_select_93;
    wire [23:0] signal_wire_84;
    wire [15:0] signal_select_94;
    wire [15:0] signal_wire_85;
    wire [15:0] signal_select_95;
    wire [15:0] signal_wire_86;
    wire [15:0] signal_select_96;
    wire [15:0] signal_wire_87;
    wire [8:0] signal_select_97;
    wire [8:0] signal_wire_88;
    wire [8:0] signal_select_98;
    wire [8:0] signal_wire_89;
    wire [3:0] signal_const_15;
    wire [3:0] signal_select_99;
    wire [3:0] signal_wire_90;
    wire route_full$0;
    reg signal_reg;
    reg signal_reg_1;
    wire [15:0] signal_const_18;
    reg [15:0] signal_reg_2;
    wire signal_eq_6;
    wire signal_and_10;
    reg signal_reg_3;
    wire [15:0] signal_wire_91;
    wire [4:0] signal_wire_92;
    wire [31:0] signal_const_21;
    wire [31:0] signal_or_8;
    wire [31:0] signal_const_22;
    wire [31:0] signal_select_100;
    wire [31:0] signal_wire_93;
    wire [31:0] signal_mux_5;
    wire [31:0] signal_and_11;
    wire [31:0] signal_select_101;
    wire [31:0] signal_wire_94;
    wire [31:0] signal_mux_6;
    wire [31:0] signal_not_2;
    wire [7:0] signal_const_24;
    wire [3:0] signal_const_25;
    wire signal_eq_7;
    wire [3:0] signal_mux_7;
    wire [31:0] signal_cat;
    wire [31:0] signal_and_12;
    wire [31:0] signal_or_9;
    wire signal_wire_95;
    wire signal_wire_96;
    wire signal_or_10;
    wire signal_wire_97;
    wire signal_wire_98;
    wire [15:0] signal_select_102;
    wire [15:0] signal_wire_99;
    wire [15:0] signal_wire_100;
    wire [15:0] signal_mux_8;
    wire signal_select_103;
    wire signal_wire_101;
    wire signal_wire_102;
    wire signal_mux_9;
    wire signal_and_13;
    wire [15:0] signal_wire_103;
    wire [8:0] signal_wire_104;
    wire signal_not_3;
    wire signal_eq_8;
    wire signal_and_14;
    wire signal_mux_10;
    wire signal_eq_9;
    wire [3:0] signal_select_104;
    wire [3:0] signal_wire_105;
    wire route_full$1;
    reg signal_reg_4;
    reg signal_reg_5;
    reg [15:0] signal_reg_6;
    wire signal_eq_10;
    wire signal_and_15;
    reg signal_reg_7;
    wire [15:0] signal_wire_106;
    wire [4:0] signal_wire_107;
    wire [31:0] signal_or_11;
    wire [31:0] signal_mux_11;
    wire [31:0] signal_and_16;
    wire [31:0] signal_select_105;
    wire [31:0] signal_wire_108;
    wire [31:0] signal_mux_12;
    wire [31:0] signal_not_4;
    wire [19:0] signal_wire_109;
    wire signal_select_106;
    wire signal_select_107;
    wire signal_select_108;
    wire signal_select_109;
    wire signal_select_110;
    wire signal_or_12;
    wire [3:0] signal_cat_1;
    wire signal_select_111;
    wire signal_select_112;
    wire signal_select_113;
    wire signal_select_114;
    wire [3:0] signal_cat_2;
    wire [3:0] frame_status;
    wire signal_eq_11;
    wire [3:0] signal_mux_13;
    wire [31:0] signal_cat_3;
    wire [31:0] signal_and_17;
    wire [31:0] signal_or_13;
    wire signal_wire_110;
    wire signal_wire_111;
    wire signal_or_14;
    wire signal_wire_112;
    wire signal_wire_113;
    wire [15:0] signal_select_115;
    wire [15:0] signal_wire_114;
    wire [15:0] signal_wire_115;
    wire [15:0] signal_mux_14;
    wire signal_select_116;
    wire signal_wire_116;
    wire signal_wire_117;
    wire signal_mux_15;
    wire [8:0] signal_select_117;
    wire [8:0] signal_wire_118;
    wire signal_select_118;
    wire signal_wire_119;
    wire signal_and_18;
    wire [15:0] signal_wire_120;
    wire [8:0] signal_wire_121;
    wire signal_not_5;
    wire signal_select_119;
    wire faulted$1;
    wire signal_not_6;
    wire signal_and_19;
    wire signal_and_20;
    wire signal_select_120;
    wire faulted$0;
    wire signal_not_7;
    wire signal_and_21;
    wire signal_and_22;
    wire all_ready;
    wire signal_wire_122;
    wire starts_all;
    wire gnd;
    wire vdd;
    wire signal_eq_12;
    wire signal_select_121;
    wire signal_wire_123;
    wire [15:0] signal_select_122;
    wire [15:0] signal_select_123;
    wire [15:0] signal_mux_16;
    wire [15:0] signal_select_124;
    wire [15:0] signal_wire_124;
    wire [15:0] signal_select_125;
    wire [15:0] signal_wire_125;
    wire [15:0] signal_mux_17;
    wire signal_wire_126;
    wire signal_wire_127;
    wire [15:0] signal_wire_128;
    wire signal_wire_129;
    wire [8:0] signal_wire_130;
    wire signal_mux_18;
    wire [15:0] signal_mux_19;
    wire [15:0] signal_mux_20;
    wire signal_mux_21;
    wire signal_mux_22;
    wire signal_mux_23;
    wire signal_mux_24;
    wire [15:0] signal_mux_25;
    wire [8:0] signal_mux_26;
    wire [8:0] signal_mux_27;
    wire signal_mux_28;
    wire [4:0] signal_mux_29;
    wire signal_mux_30;
    wire [15:0] signal_mux_31;
    wire [15:0] signal_mux_32;
    wire [5:0] signal_mux_33;
    wire [4:0] signal_mux_34;
    wire signal_mux_35;
    wire [4:0] signal_mux_36;
    wire signal_mux_37;
    wire signal_mux_38;
    wire signal_mux_39;
    wire signal_mux_40;
    wire [4:0] signal_mux_41;
    wire [4:0] signal_mux_42;
    wire [2:0] signal_mux_43;
    wire [4:0] signal_mux_44;
    wire [4:0] signal_mux_45;
    wire [4:0] signal_mux_46;
    wire [4:0] signal_mux_47;
    wire [4:0] signal_mux_48;
    wire signal_mux_49;
    wire [4:0] signal_mux_50;
    wire [1:0] signal_mux_51;
    wire [8:0] signal_select_126;
    wire signal_select_127;
    wire signal_not_8;
    wire signal_not_9;
    wire signal_mux_52;
    wire signal_eq_13;
    wire signal_and_23;
    wire signal_or_15;
    wire signal_or_16;
    wire signal_or_17;
    wire signal_eq_14;
    wire signal_select_128;
    wire signal_select_129;
    wire signal_wire_131;
    wire signal_not_10;
    wire signal_or_18;
    wire turn_spared$1;
    wire signal_select_130;
    wire signal_wire_132;
    wire signal_not_11;
    wire signal_or_19;
    wire turn_spared$0;
    wire signal_mux_53;
    wire signal_wire_133;
    wire signal_select_131;
    wire signal_wire_134;
    wire owners_turn;
    wire [15:0] signal_select_132;
    wire [15:0] signal_select_133;
    wire [15:0] signal_mux_54;
    wire [8:0] signal_select_134;
    wire [8:0] signal_select_135;
    wire [8:0] signal_mux_55;
    wire signal_not_12;
    wire signal_and_24;
    wire [1:0] signal_wire_135;
    wire [46:0] signal_inst_1;
    wire signal_select_136;
    wire signal_select_137;
    wire frame_writes;
    wire [8:0] signal_select_138;
    wire [8:0] signal_wire_136;
    wire signal_eq_15;
    wire signal_and_25;
    wire lent$1;
    wire signal_and_26;
    wire [8:0] signal_mux_56;
    wire [8:0] signal_select_139;
    wire [8:0] signal_wire_137;
    wire [8:0] signal_select_140;
    wire [8:0] signal_wire_138;
    wire signal_select_141;
    wire signal_wire_139;
    wire signal_eq_16;
    wire signal_and_27;
    wire lent$0;
    wire signal_and_28;
    wire [8:0] signal_mux_57;
    wire [15:0] signal_wire_140;
    wire [8:0] signal_wire_141;
    wire signal_wire_142;
    wire [15:0] signal_wire_143;
    wire [8:0] signal_wire_144;
    wire signal_wire_145;
    wire signal_eq_17;
    wire signal_and_29;
    wire signal_eq_18;
    wire signal_and_30;
    wire signal_select_142;
    wire signal_wire_146;
    wire signal_select_143;
    wire signal_wire_147;
    wire [45:0] signal_inst_2;
    wire signal_select_144;
    wire host_writes;
    wire signal_not_13;
    wire frame_may_land;
    wire frame_may_write;
    wire signal_wire_148;
    wire [8:0] signal_wire_149;
    wire signal_not_14;
    wire signal_wire_150;
    wire signal_and_31;
    wire [1:0] signal_wire_151;
    wire [42:0] signal_inst_3;
    wire signal_select_145;
    wire signal_wire_152;
    wire signal_mux_58;
    wire signal_and_32;
    wire frame_could_write;
    wire signal_and_33;
    wire signal_or_20;
    wire signal_or_21;
    wire signal_or_22;
    reg signal_reg_8;
    wire checked;
    wire signal_mux_59;
    wire signal_or_23;
    wire signal_or_24;
    wire signal_or_25;
    wire signal_select_146;
    wire checking;
    wire abort;
    wire [37:0] signal_inst_4;
    wire signal_select_147;
    wire signal_wire_153;
    wire accepts;
    wire signal_and_34;
    wire signal_mux_60;
    wire signal_eq_19;
    wire signal_and_35;
    wire signal_wire_154;
    wire signal_wire_155;
    wire signal_wire_156;
    wire signal_or_26;
    wire signal_or_27;
    wire signal_or_28;
    wire signal_mux_61;
    wire signal_wire_157;
    reg certified$1;
    wire signal_wire_158;
    wire signal_and_36;
    wire signal_or_29;
    wire signal_and_37;
    wire signal_wire_159;
    wire [15:0] signal_wire_160;
    wire [15:0] signal_wire_161;
    wire signal_wire_162;
    wire signal_wire_163;
    wire signal_wire_164;
    wire signal_wire_165;
    wire [15:0] signal_wire_166;
    wire [8:0] signal_wire_167;
    wire [8:0] signal_wire_168;
    wire signal_wire_169;
    wire [4:0] signal_wire_170;
    wire signal_wire_171;
    wire [15:0] signal_wire_172;
    wire [15:0] signal_wire_173;
    wire [5:0] signal_wire_174;
    wire [4:0] signal_wire_175;
    wire signal_wire_176;
    wire [4:0] signal_wire_177;
    wire signal_wire_178;
    wire signal_wire_179;
    wire signal_wire_180;
    wire signal_wire_181;
    wire [4:0] signal_wire_182;
    wire [4:0] signal_wire_183;
    wire [2:0] signal_wire_184;
    wire [4:0] signal_wire_185;
    wire [4:0] signal_wire_186;
    wire [4:0] signal_wire_187;
    wire [4:0] signal_wire_188;
    wire [4:0] signal_wire_189;
    wire signal_wire_190;
    wire [4:0] signal_wire_191;
    wire [1:0] signal_wire_192;
    wire [469:0] signal_inst_5;
    wire signal_select_148;
    wire signal_wire_193;
    wire signal_eq_20;
    wire signal_and_38;
    wire signal_not_15;
    wire signal_and_39;
    reg signal_reg_9;
    wire waiting$1;
    wire signal_wire_194;
    wire signal_or_30;
    wire asks$1;
    wire signal_select_149;
    wire signal_wire_195;
    wire signal_eq_21;
    wire signal_and_40;
    wire signal_not_16;
    wire signal_and_41;
    reg signal_reg_10;
    wire waiting$0;
    wire signal_wire_196;
    wire signal_or_31;
    wire asks$0;
    wire [15:0] signal_const_56;
    wire turn_ends;
    wire signal_add;
    wire signal_eq_22;
    wire signal_mux_62;
    wire signal_wire_197;
    reg chosen;
    wire signal_mux_63;
    wire [15:0] signal_const_63;
    wire [15:0] signal_add_1;
    wire [15:0] signal_wire_198;
    reg [15:0] turn_cycle;
    wire turn_starts;
    wire go;
    wire signal_and_42;
    wire signal_wire_199;
    wire signal_wire_200;
    wire signal_wire_201;
    wire signal_or_32;
    wire signal_or_33;
    wire signal_or_34;
    wire signal_mux_64;
    wire signal_wire_202;
    reg certified$0;
    wire signal_wire_203;
    wire signal_and_43;
    wire signal_or_35;
    wire signal_and_44;
    wire signal_wire_204;
    wire [15:0] signal_wire_205;
    wire [15:0] signal_wire_206;
    wire signal_wire_207;
    wire signal_wire_208;
    wire signal_wire_209;
    wire signal_wire_210;
    wire [15:0] signal_wire_211;
    wire [8:0] signal_wire_212;
    wire [8:0] signal_wire_213;
    wire signal_wire_214;
    wire [4:0] signal_wire_215;
    wire signal_wire_216;
    wire [15:0] signal_wire_217;
    wire [15:0] signal_wire_218;
    wire [5:0] signal_wire_219;
    wire [4:0] signal_wire_220;
    wire signal_wire_221;
    wire [4:0] signal_wire_222;
    wire signal_wire_223;
    wire signal_wire_224;
    wire signal_wire_225;
    wire signal_wire_226;
    wire [4:0] signal_wire_227;
    wire [4:0] signal_wire_228;
    wire [2:0] signal_wire_229;
    wire [4:0] signal_wire_230;
    wire [4:0] signal_wire_231;
    wire [4:0] signal_wire_232;
    wire [4:0] signal_wire_233;
    wire [4:0] signal_wire_234;
    wire signal_wire_235;
    wire [4:0] signal_wire_236;
    wire [1:0] signal_wire_237;
    wire signal_wire_238;
    wire signal_wire_239;
    wire [469:0] signal_inst_6;
    wire [31:0] signal_select_150;
    wire [31:0] signal_wire_240;
    assign signal_select = signal_inst[47:47];
    assign signal_select_1 = signal_inst[46:44];
    assign signal_select_2 = signal_inst[43:24];
    assign signal_wire = stamps$pop;
    assign signal_wire_1 = stamps$flush;
    assign signal_wire_2 = stamps$mask;
    assign signal_wire_3 = stamps$engine;
    assign signal_mux = signal_wire_3 ? signal_wire_37 : signal_wire_78;
    edge_stamps
        edge_stamps
        ( .clock(signal_wire_239),
          .clear(signal_wire_238),
          .pads(signal_wire_109),
          .now(signal_mux),
          .control$mask(signal_wire_2),
          .control$engine(signal_wire_3),
          .control$flush(signal_wire_1),
          .control$pop(signal_wire),
          .head$time(signal_inst[23:0]),
          .head$pins(signal_inst[43:24]),
          .level(signal_inst[46:44]),
          .lost(signal_inst[47:47]) );
    assign signal_select_3 = signal_inst[23:0];
    assign signal_select_4 = signal_inst_1[46:46];
    assign signal_select_5 = signal_inst_1[42:42];
    assign signal_select_6 = signal_inst_1[41:41];
    assign signal_select_7 = signal_inst_1[39:39];
    assign signal_select_8 = signal_inst_1[38:38];
    assign signal_select_9 = signal_inst_1[36:27];
    assign signal_select_10 = signal_inst_3[42:42];
    assign signal_select_11 = signal_inst_3[39:39];
    assign signal_select_12 = signal_inst_3[36:27];
    assign signal_const = 1'b0;
    assign signal_not = ~ certified$1;
    assign signal_or = signal_wire_158 | signal_wire_122;
    assign signal_and = signal_or & signal_not;
    assign signal_mux_1 = signal_and ? vdd : refused$1;
    assign signal_const_1 = 1'b1;
    assign signal_eq = chosen == signal_const_1;
    assign signal_and_1 = go & signal_eq;
    assign signal_mux_2 = signal_and_1 ? gnd : signal_mux_1;
    assign signal_wire_4 = signal_mux_2;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            refused$1 <= signal_const;
        else
            refused$1 <= signal_wire_4;
    end
    assign signal_not_1 = ~ certified$0;
    assign signal_or_1 = signal_wire_203 | signal_wire_122;
    assign signal_and_2 = signal_or_1 & signal_not_1;
    assign signal_mux_3 = signal_and_2 ? vdd : refused$0;
    assign signal_eq_1 = chosen == signal_const;
    assign signal_and_3 = go & signal_eq_1;
    assign signal_mux_4 = signal_and_3 ? gnd : signal_mux_3;
    assign signal_wire_5 = signal_mux_4;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            refused$0 <= signal_const;
        else
            refused$0 <= signal_wire_5;
    end
    assign signal_const_4 = 5'b00000;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            verdict$1$reason <= signal_const_4;
        else
            if (signal_and_4)
                verdict$1$reason <= signal_wire_6;
    end
    assign signal_const_5 = 10'b0000000000;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            verdict$1$reject_pc <= signal_const_5;
        else
            if (signal_and_4)
                verdict$1$reject_pc <= signal_wire_7;
    end
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            verdict$1$accepted <= signal_const;
        else
            if (signal_and_4)
                verdict$1$accepted <= signal_wire_123;
    end
    assign signal_eq_2 = checked == signal_const_1;
    assign signal_and_4 = signal_wire_153 & signal_eq_2;
    assign signal_eq_3 = checked == signal_const_1;
    assign signal_and_5 = checking & signal_eq_3;
    assign signal_or_2 = waiting$1 | signal_and_5;
    assign verdict$1$busy = signal_or_2 | signal_and_4;
    assign signal_select_13 = signal_inst_4[37:33];
    assign signal_wire_6 = signal_select_13;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            verdict$0$reason <= signal_const_4;
        else
            if (signal_and_6)
                verdict$0$reason <= signal_wire_6;
    end
    assign signal_select_14 = signal_inst_4[32:23];
    assign signal_wire_7 = signal_select_14;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            verdict$0$reject_pc <= signal_const_5;
        else
            if (signal_and_6)
                verdict$0$reject_pc <= signal_wire_7;
    end
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            verdict$0$accepted <= signal_const;
        else
            if (signal_and_6)
                verdict$0$accepted <= signal_wire_123;
    end
    assign signal_eq_4 = checked == signal_const;
    assign signal_and_6 = signal_wire_153 & signal_eq_4;
    assign signal_eq_5 = checked == signal_const;
    assign signal_and_7 = checking & signal_eq_5;
    assign signal_or_3 = waiting$0 | signal_and_7;
    assign verdict$0$busy = signal_or_3 | signal_and_6;
    assign signal_or_4 = signal_mux_12 | signal_mux_6;
    assign signal_select_15 = signal_or_4[19:0];
    assign signal_or_5 = signal_mux_6 | signal_const_14;
    assign signal_and_8 = signal_mux_5 & signal_or_5;
    assign signal_const_14 = 32'b00000000000000000000111111111111;
    assign signal_or_6 = signal_mux_12 | signal_const_14;
    assign signal_and_9 = signal_mux_11 & signal_or_6;
    assign signal_or_7 = signal_and_9 | signal_and_8;
    assign signal_select_16 = signal_or_7[19:0];
    assign signal_select_17 = signal_inst_5[469:469];
    assign signal_wire_8 = signal_select_17;
    assign signal_select_18 = signal_inst_5[468:465];
    assign signal_wire_9 = signal_select_18;
    assign signal_select_19 = signal_inst_5[464:450];
    assign signal_wire_10 = signal_select_19;
    assign signal_select_20 = signal_inst_5[449:449];
    assign signal_wire_11 = signal_select_20;
    assign signal_select_21 = signal_inst_5[448:448];
    assign signal_wire_12 = signal_select_21;
    assign signal_select_22 = signal_inst_5[447:447];
    assign signal_wire_13 = signal_select_22;
    assign signal_select_23 = signal_inst_5[446:446];
    assign signal_wire_14 = signal_select_23;
    assign signal_select_24 = signal_inst_5[445:442];
    assign signal_wire_15 = signal_select_24;
    assign signal_select_25 = signal_inst_5[441:438];
    assign signal_wire_16 = signal_select_25;
    assign signal_select_26 = signal_inst_5[420:420];
    assign signal_wire_17 = signal_select_26;
    assign signal_select_27 = signal_inst_5[419:419];
    assign signal_wire_18 = signal_select_27;
    assign signal_select_28 = signal_inst_5[418:414];
    assign signal_wire_19 = signal_select_28;
    assign signal_select_29 = signal_inst_5[413:413];
    assign signal_wire_20 = signal_select_29;
    assign signal_select_30 = signal_inst_5[412:381];
    assign signal_wire_21 = signal_select_30;
    assign signal_select_31 = signal_inst_5[380:349];
    assign signal_wire_22 = signal_select_31;
    assign signal_select_32 = signal_inst_5[348:341];
    assign signal_wire_23 = signal_select_32;
    assign signal_select_33 = signal_inst_5[340:340];
    assign signal_wire_24 = signal_select_33;
    assign signal_select_34 = signal_inst_5[323:308];
    assign signal_wire_25 = signal_select_34;
    assign signal_select_35 = signal_inst_5[307:292];
    assign signal_wire_26 = signal_select_35;
    assign signal_select_36 = signal_inst_5[291:288];
    assign signal_wire_27 = signal_select_36;
    assign signal_select_37 = signal_inst_5[283:283];
    assign signal_wire_28 = signal_select_37;
    assign signal_select_38 = signal_inst_5[282:259];
    assign signal_wire_29 = signal_select_38;
    assign signal_select_39 = signal_inst_5[257:257];
    assign signal_wire_30 = signal_select_39;
    assign signal_select_40 = signal_inst_5[256:256];
    assign signal_wire_31 = signal_select_40;
    assign signal_select_41 = signal_inst_5[255:255];
    assign signal_wire_32 = signal_select_41;
    assign signal_select_42 = signal_inst_5[254:254];
    assign signal_wire_33 = signal_select_42;
    assign signal_select_43 = signal_inst_5[253:253];
    assign signal_wire_34 = signal_select_43;
    assign signal_select_44 = signal_inst_5[252:252];
    assign signal_wire_35 = signal_select_44;
    assign signal_select_45 = signal_inst_5[249:245];
    assign signal_wire_36 = signal_select_45;
    assign signal_select_46 = signal_inst_5[244:221];
    assign signal_wire_37 = signal_select_46;
    assign signal_select_47 = signal_inst_5[220:216];
    assign signal_wire_38 = signal_select_47;
    assign signal_select_48 = signal_inst_5[215:200];
    assign signal_wire_39 = signal_select_48;
    assign signal_select_49 = signal_inst_5[199:195];
    assign signal_wire_40 = signal_select_49;
    assign signal_select_50 = signal_inst_5[194:179];
    assign signal_wire_41 = signal_select_50;
    assign signal_select_51 = signal_inst_5[178:163];
    assign signal_wire_42 = signal_select_51;
    assign signal_select_52 = signal_inst_5[162:139];
    assign signal_wire_43 = signal_select_52;
    assign signal_select_53 = signal_inst_5[138:123];
    assign signal_wire_44 = signal_select_53;
    assign signal_select_54 = signal_inst_5[122:107];
    assign signal_wire_45 = signal_select_54;
    assign signal_select_55 = signal_inst_5[106:91];
    assign signal_wire_46 = signal_select_55;
    assign signal_select_56 = signal_inst_5[81:73];
    assign signal_wire_47 = signal_select_56;
    assign signal_select_57 = signal_inst_5[72:64];
    assign signal_wire_48 = signal_select_57;
    assign signal_select_58 = signal_inst_6[469:469];
    assign signal_wire_49 = signal_select_58;
    assign signal_select_59 = signal_inst_6[468:465];
    assign signal_wire_50 = signal_select_59;
    assign signal_select_60 = signal_inst_6[464:450];
    assign signal_wire_51 = signal_select_60;
    assign signal_select_61 = signal_inst_6[449:449];
    assign signal_wire_52 = signal_select_61;
    assign signal_select_62 = signal_inst_6[448:448];
    assign signal_wire_53 = signal_select_62;
    assign signal_select_63 = signal_inst_6[447:447];
    assign signal_wire_54 = signal_select_63;
    assign signal_select_64 = signal_inst_6[446:446];
    assign signal_wire_55 = signal_select_64;
    assign signal_select_65 = signal_inst_6[445:442];
    assign signal_wire_56 = signal_select_65;
    assign signal_select_66 = signal_inst_6[441:438];
    assign signal_wire_57 = signal_select_66;
    assign signal_select_67 = signal_inst_6[420:420];
    assign signal_wire_58 = signal_select_67;
    assign signal_select_68 = signal_inst_6[419:419];
    assign signal_wire_59 = signal_select_68;
    assign signal_select_69 = signal_inst_6[418:414];
    assign signal_wire_60 = signal_select_69;
    assign signal_select_70 = signal_inst_6[413:413];
    assign signal_wire_61 = signal_select_70;
    assign signal_select_71 = signal_inst_6[412:381];
    assign signal_wire_62 = signal_select_71;
    assign signal_select_72 = signal_inst_6[380:349];
    assign signal_wire_63 = signal_select_72;
    assign signal_select_73 = signal_inst_6[348:341];
    assign signal_wire_64 = signal_select_73;
    assign signal_select_74 = signal_inst_6[340:340];
    assign signal_wire_65 = signal_select_74;
    assign signal_select_75 = signal_inst_6[323:308];
    assign signal_wire_66 = signal_select_75;
    assign signal_select_76 = signal_inst_6[307:292];
    assign signal_wire_67 = signal_select_76;
    assign signal_select_77 = signal_inst_6[291:288];
    assign signal_wire_68 = signal_select_77;
    assign signal_select_78 = signal_inst_6[283:283];
    assign signal_wire_69 = signal_select_78;
    assign signal_select_79 = signal_inst_6[282:259];
    assign signal_wire_70 = signal_select_79;
    assign signal_select_80 = signal_inst_6[257:257];
    assign signal_wire_71 = signal_select_80;
    assign signal_select_81 = signal_inst_6[256:256];
    assign signal_wire_72 = signal_select_81;
    assign signal_select_82 = signal_inst_6[255:255];
    assign signal_wire_73 = signal_select_82;
    assign signal_select_83 = signal_inst_6[254:254];
    assign signal_wire_74 = signal_select_83;
    assign signal_select_84 = signal_inst_6[253:253];
    assign signal_wire_75 = signal_select_84;
    assign signal_select_85 = signal_inst_6[252:252];
    assign signal_wire_76 = signal_select_85;
    assign signal_select_86 = signal_inst_6[249:245];
    assign signal_wire_77 = signal_select_86;
    assign signal_select_87 = signal_inst_6[244:221];
    assign signal_wire_78 = signal_select_87;
    assign signal_select_88 = signal_inst_6[220:216];
    assign signal_wire_79 = signal_select_88;
    assign signal_select_89 = signal_inst_6[215:200];
    assign signal_wire_80 = signal_select_89;
    assign signal_select_90 = signal_inst_6[199:195];
    assign signal_wire_81 = signal_select_90;
    assign signal_select_91 = signal_inst_6[194:179];
    assign signal_wire_82 = signal_select_91;
    assign signal_select_92 = signal_inst_6[178:163];
    assign signal_wire_83 = signal_select_92;
    assign signal_select_93 = signal_inst_6[162:139];
    assign signal_wire_84 = signal_select_93;
    assign signal_select_94 = signal_inst_6[138:123];
    assign signal_wire_85 = signal_select_94;
    assign signal_select_95 = signal_inst_6[122:107];
    assign signal_wire_86 = signal_select_95;
    assign signal_select_96 = signal_inst_6[106:91];
    assign signal_wire_87 = signal_select_96;
    assign signal_select_97 = signal_inst_6[81:73];
    assign signal_wire_88 = signal_select_97;
    assign signal_select_98 = signal_inst_6[72:64];
    assign signal_wire_89 = signal_select_98;
    assign signal_const_15 = 4'b1111;
    assign signal_select_99 = signal_inst_5[287:284];
    assign signal_wire_90 = signal_select_99;
    assign route_full$0 = signal_wire_90 == signal_const_15;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            signal_reg <= signal_const;
        else
            if (signal_and_10)
                signal_reg <= signal_wire_126;
    end
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            signal_reg_1 <= signal_const;
        else
            if (signal_and_10)
                signal_reg_1 <= signal_wire_127;
    end
    assign signal_const_18 = 16'b0000000000000000;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            signal_reg_2 <= signal_const_18;
        else
            if (signal_and_10)
                signal_reg_2 <= signal_wire_128;
    end
    assign signal_eq_6 = chosen == signal_const;
    assign signal_and_10 = go & signal_eq_6;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            signal_reg_3 <= signal_const;
        else
            if (signal_and_10)
                signal_reg_3 <= signal_wire_129;
    end
    assign signal_wire_91 = hosts$line_write$data_0;
    assign signal_wire_92 = hosts$line_write$addr_0;
    assign signal_const_21 = 32'b00001111111100000000000000000000;
    assign signal_or_8 = signal_mux_6 | signal_const_21;
    assign signal_const_22 = 32'b00000000000000000000000000000000;
    assign signal_select_100 = signal_inst_5[31:0];
    assign signal_wire_93 = signal_select_100;
    assign signal_mux_5 = faulted$1 ? signal_const_22 : signal_wire_93;
    assign signal_and_11 = signal_mux_5 & signal_or_8;
    assign signal_select_101 = signal_inst_5[63:32];
    assign signal_wire_94 = signal_select_101;
    assign signal_mux_6 = faulted$1 ? signal_const_22 : signal_wire_94;
    assign signal_not_2 = ~ signal_mux_6;
    assign signal_const_24 = 8'b00000000;
    assign signal_const_25 = 4'b0000;
    assign signal_eq_7 = signal_wire_133 == signal_const;
    assign signal_mux_7 = signal_eq_7 ? frame_status : signal_const_25;
    assign signal_cat = { signal_mux_7,
                          signal_const_24,
                          signal_wire_109 };
    assign signal_and_12 = signal_cat & signal_not_2;
    assign signal_or_9 = signal_and_12 | signal_and_11;
    assign signal_wire_95 = hosts$flush_0;
    assign signal_wire_96 = hosts$stop_0;
    assign signal_or_10 = signal_wire_96 | faulted$0;
    assign signal_wire_97 = hosts$clear_irq_0;
    assign signal_wire_98 = hosts$rx_pop_0;
    assign signal_select_102 = signal_inst_5[437:422];
    assign signal_wire_99 = signal_select_102;
    assign signal_wire_100 = hosts$tx$value_0;
    assign signal_mux_8 = signal_wire_162 ? signal_wire_99 : signal_wire_100;
    assign signal_select_103 = signal_inst_5[421:421];
    assign signal_wire_101 = signal_select_103;
    assign signal_wire_102 = hosts$tx$valid_0;
    assign signal_mux_9 = signal_wire_162 ? signal_wire_101 : signal_wire_102;
    assign signal_and_13 = lent$0 & signal_wire_119;
    assign signal_wire_103 = hosts$program_write$data_0;
    assign signal_wire_104 = hosts$program_write$addr_0;
    assign signal_not_3 = ~ faulted$0;
    assign signal_eq_8 = checked == signal_const;
    assign signal_and_14 = accepts & signal_eq_8;
    assign signal_mux_10 = signal_and_14 ? vdd : certified$0;
    assign signal_eq_9 = chosen == signal_const;
    assign signal_select_104 = signal_inst_6[287:284];
    assign signal_wire_105 = signal_select_104;
    assign route_full$1 = signal_wire_105 == signal_const_15;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            signal_reg_4 <= signal_const;
        else
            if (signal_and_15)
                signal_reg_4 <= signal_wire_126;
    end
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            signal_reg_5 <= signal_const;
        else
            if (signal_and_15)
                signal_reg_5 <= signal_wire_127;
    end
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            signal_reg_6 <= signal_const_18;
        else
            if (signal_and_15)
                signal_reg_6 <= signal_wire_128;
    end
    assign signal_eq_10 = chosen == signal_const_1;
    assign signal_and_15 = go & signal_eq_10;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            signal_reg_7 <= signal_const;
        else
            if (signal_and_15)
                signal_reg_7 <= signal_wire_129;
    end
    assign signal_wire_106 = hosts$line_write$data_1;
    assign signal_wire_107 = hosts$line_write$addr_1;
    assign signal_or_11 = signal_mux_12 | signal_const_21;
    assign signal_mux_11 = faulted$0 ? signal_const_22 : signal_wire_240;
    assign signal_and_16 = signal_mux_11 & signal_or_11;
    assign signal_select_105 = signal_inst_6[63:32];
    assign signal_wire_108 = signal_select_105;
    assign signal_mux_12 = faulted$0 ? signal_const_22 : signal_wire_108;
    assign signal_not_4 = ~ signal_mux_12;
    assign signal_wire_109 = pads;
    assign signal_select_106 = signal_inst_1[37:37];
    assign signal_select_107 = signal_inst_1[40:40];
    assign signal_select_108 = signal_inst_1[45:45];
    assign signal_select_109 = signal_inst_1[43:43];
    assign signal_select_110 = signal_inst_1[44:44];
    assign signal_or_12 = signal_select_110 | signal_select_109;
    assign signal_cat_1 = { signal_or_12,
                            signal_select_108,
                            signal_select_107,
                            signal_select_106 };
    assign signal_select_111 = signal_inst_3[37:37];
    assign signal_select_112 = signal_inst_3[38:38];
    assign signal_select_113 = signal_inst_3[41:41];
    assign signal_select_114 = signal_inst_3[40:40];
    assign signal_cat_2 = { signal_select_114,
                            signal_select_113,
                            signal_select_112,
                            signal_select_111 };
    assign frame_status = signal_wire_152 ? signal_cat_1 : signal_cat_2;
    assign signal_eq_11 = signal_wire_133 == signal_const_1;
    assign signal_mux_13 = signal_eq_11 ? frame_status : signal_const_25;
    assign signal_cat_3 = { signal_mux_13,
                            signal_const_24,
                            signal_wire_109 };
    assign signal_and_17 = signal_cat_3 & signal_not_4;
    assign signal_or_13 = signal_and_17 | signal_and_16;
    assign signal_wire_110 = hosts$flush_1;
    assign signal_wire_111 = hosts$stop_1;
    assign signal_or_14 = signal_wire_111 | faulted$1;
    assign signal_wire_112 = hosts$clear_irq_1;
    assign signal_wire_113 = hosts$rx_pop_1;
    assign signal_select_115 = signal_inst_6[437:422];
    assign signal_wire_114 = signal_select_115;
    assign signal_wire_115 = hosts$tx$value_1;
    assign signal_mux_14 = signal_wire_207 ? signal_wire_114 : signal_wire_115;
    assign signal_select_116 = signal_inst_6[421:421];
    assign signal_wire_116 = signal_select_116;
    assign signal_wire_117 = hosts$tx$valid_1;
    assign signal_mux_15 = signal_wire_207 ? signal_wire_116 : signal_wire_117;
    assign signal_select_117 = signal_inst_4[9:1];
    assign signal_wire_118 = signal_select_117;
    assign signal_select_118 = signal_inst_4[0:0];
    assign signal_wire_119 = signal_select_118;
    assign signal_and_18 = lent$1 & signal_wire_119;
    assign signal_wire_120 = hosts$program_write$data_1;
    assign signal_wire_121 = hosts$program_write$addr_1;
    assign signal_not_5 = ~ faulted$1;
    assign signal_select_119 = signal_inst_5[258:258];
    assign faulted$1 = signal_select_119;
    assign signal_not_6 = ~ faulted$1;
    assign signal_and_19 = signal_wire_146 & certified$1;
    assign signal_and_20 = signal_and_19 & signal_not_6;
    assign signal_select_120 = signal_inst_6[258:258];
    assign faulted$0 = signal_select_120;
    assign signal_not_7 = ~ faulted$0;
    assign signal_and_21 = signal_wire_147 & certified$0;
    assign signal_and_22 = signal_and_21 & signal_not_7;
    assign all_ready = signal_and_22 & signal_and_20;
    assign signal_wire_122 = start_all;
    assign starts_all = signal_wire_122 & all_ready;
    assign gnd = 1'b0;
    assign vdd = 1'b1;
    assign signal_eq_12 = checked == signal_const_1;
    assign signal_select_121 = signal_inst_4[22:22];
    assign signal_wire_123 = signal_select_121;
    assign signal_select_122 = signal_inst_2[31:16];
    assign signal_select_123 = signal_inst_2[15:0];
    assign signal_mux_16 = checked ? signal_select_122 : signal_select_123;
    assign signal_select_124 = signal_inst_5[339:324];
    assign signal_wire_124 = signal_select_124;
    assign signal_select_125 = signal_inst_6[339:324];
    assign signal_wire_125 = signal_select_125;
    assign signal_mux_17 = checked ? signal_wire_124 : signal_wire_125;
    assign signal_wire_126 = check_setup$single_edge;
    assign signal_wire_127 = check_setup$floor;
    assign signal_wire_128 = check_setup$loaded$value;
    assign signal_wire_129 = check_setup$loaded$valid;
    assign signal_wire_130 = check_setup$base;
    assign signal_mux_18 = checked ? signal_wire_159 : signal_wire_204;
    assign signal_mux_19 = checked ? signal_wire_160 : signal_wire_205;
    assign signal_mux_20 = checked ? signal_wire_161 : signal_wire_206;
    assign signal_mux_21 = checked ? signal_wire_162 : signal_wire_207;
    assign signal_mux_22 = checked ? signal_wire_163 : signal_wire_208;
    assign signal_mux_23 = checked ? signal_wire_164 : signal_wire_209;
    assign signal_mux_24 = checked ? signal_wire_165 : signal_wire_210;
    assign signal_mux_25 = checked ? signal_wire_166 : signal_wire_211;
    assign signal_mux_26 = checked ? signal_wire_167 : signal_wire_212;
    assign signal_mux_27 = checked ? signal_wire_168 : signal_wire_213;
    assign signal_mux_28 = checked ? signal_wire_169 : signal_wire_214;
    assign signal_mux_29 = checked ? signal_wire_170 : signal_wire_215;
    assign signal_mux_30 = checked ? signal_wire_171 : signal_wire_216;
    assign signal_mux_31 = checked ? signal_wire_172 : signal_wire_217;
    assign signal_mux_32 = checked ? signal_wire_173 : signal_wire_218;
    assign signal_mux_33 = checked ? signal_wire_174 : signal_wire_219;
    assign signal_mux_34 = checked ? signal_wire_175 : signal_wire_220;
    assign signal_mux_35 = checked ? signal_wire_176 : signal_wire_221;
    assign signal_mux_36 = checked ? signal_wire_177 : signal_wire_222;
    assign signal_mux_37 = checked ? signal_wire_178 : signal_wire_223;
    assign signal_mux_38 = checked ? signal_wire_179 : signal_wire_224;
    assign signal_mux_39 = checked ? signal_wire_180 : signal_wire_225;
    assign signal_mux_40 = checked ? signal_wire_181 : signal_wire_226;
    assign signal_mux_41 = checked ? signal_wire_182 : signal_wire_227;
    assign signal_mux_42 = checked ? signal_wire_183 : signal_wire_228;
    assign signal_mux_43 = checked ? signal_wire_184 : signal_wire_229;
    assign signal_mux_44 = checked ? signal_wire_185 : signal_wire_230;
    assign signal_mux_45 = checked ? signal_wire_186 : signal_wire_231;
    assign signal_mux_46 = checked ? signal_wire_187 : signal_wire_232;
    assign signal_mux_47 = checked ? signal_wire_188 : signal_wire_233;
    assign signal_mux_48 = checked ? signal_wire_189 : signal_wire_234;
    assign signal_mux_49 = checked ? signal_wire_190 : signal_wire_235;
    assign signal_mux_50 = checked ? signal_wire_191 : signal_wire_236;
    assign signal_mux_51 = checked ? signal_wire_192 : signal_wire_237;
    assign signal_select_126 = signal_inst_2[45:37];
    assign signal_select_127 = signal_inst_2[36:36];
    assign signal_not_8 = ~ lent$1;
    assign signal_not_9 = ~ lent$0;
    assign signal_mux_52 = checked ? signal_not_8 : signal_not_9;
    assign signal_eq_13 = signal_wire_133 == signal_const_1;
    assign signal_and_23 = frame_could_write & signal_eq_13;
    assign signal_or_15 = signal_wire_156 | signal_wire_155;
    assign signal_or_16 = signal_or_15 | signal_wire_154;
    assign signal_or_17 = signal_or_16 | signal_and_23;
    assign signal_eq_14 = signal_wire_133 == signal_const;
    assign signal_select_128 = signal_inst_1[26:26];
    assign signal_select_129 = signal_inst_2[34:34];
    assign signal_wire_131 = signal_select_129;
    assign signal_not_10 = ~ signal_wire_165;
    assign signal_or_18 = signal_wire_193 | signal_not_10;
    assign turn_spared$1 = signal_or_18 | signal_wire_131;
    assign signal_select_130 = signal_inst_2[33:33];
    assign signal_wire_132 = signal_select_130;
    assign signal_not_11 = ~ signal_wire_210;
    assign signal_or_19 = signal_wire_195 | signal_not_11;
    assign turn_spared$0 = signal_or_19 | signal_wire_132;
    assign signal_mux_53 = signal_wire_133 ? turn_spared$1 : turn_spared$0;
    assign signal_wire_133 = frame_owner;
    assign signal_select_131 = signal_inst_2[32:32];
    assign signal_wire_134 = signal_select_131;
    assign owners_turn = signal_wire_134 == signal_wire_133;
    assign signal_select_132 = signal_inst_1[25:10];
    assign signal_select_133 = signal_inst_3[25:10];
    assign signal_mux_54 = signal_wire_152 ? signal_select_132 : signal_select_133;
    assign signal_select_134 = signal_inst_1[9:1];
    assign signal_select_135 = signal_inst_3[9:1];
    assign signal_mux_55 = signal_wire_152 ? signal_select_134 : signal_select_135;
    assign signal_not_12 = ~ signal_wire_152;
    assign signal_and_24 = signal_wire_150 & signal_wire_152;
    assign signal_wire_135 = dm;
    usb_frame_rx
        usb_frame_rx
        ( .clock(signal_wire_239),
          .clear(signal_wire_238),
          .dp(signal_wire_151),
          .dm(signal_wire_135),
          .control$arm(signal_and_24),
          .control$base(signal_wire_149),
          .control$rearm(signal_wire_148),
          .may_write(frame_may_write),
          .other_selected(signal_not_12),
          .write$valid(signal_inst_1[0:0]),
          .write$addr(signal_inst_1[9:1]),
          .write$data(signal_inst_1[25:10]),
          .ready(signal_inst_1[26:26]),
          .status$words(signal_inst_1[36:27]),
          .status$finished(signal_inst_1[37:37]),
          .status$crc5_ok(signal_inst_1[38:38]),
          .status$crc16_ok(signal_inst_1[39:39]),
          .status$good(signal_inst_1[40:40]),
          .status$half(signal_inst_1[41:41]),
          .status$aligned(signal_inst_1[42:42]),
          .status$stuff_error(signal_inst_1[43:43]),
          .status$dropped(signal_inst_1[44:44]),
          .status$receiving(signal_inst_1[45:45]),
          .status$armed(signal_inst_1[46:46]) );
    assign signal_select_136 = signal_inst_1[0:0];
    assign signal_select_137 = signal_inst_3[0:0];
    assign frame_writes = signal_wire_152 ? signal_select_136 : signal_select_137;
    assign signal_select_138 = signal_inst_5[90:82];
    assign signal_wire_136 = signal_select_138;
    assign signal_eq_15 = checked == signal_const_1;
    assign signal_and_25 = checking & signal_eq_15;
    assign lent$1 = signal_and_25 & signal_wire_193;
    assign signal_and_26 = lent$1 & signal_wire_139;
    assign signal_mux_56 = signal_and_26 ? signal_wire_137 : signal_wire_136;
    assign signal_select_139 = signal_inst_4[19:11];
    assign signal_wire_137 = signal_select_139;
    assign signal_select_140 = signal_inst_6[90:82];
    assign signal_wire_138 = signal_select_140;
    assign signal_select_141 = signal_inst_4[10:10];
    assign signal_wire_139 = signal_select_141;
    assign signal_eq_16 = checked == signal_const;
    assign signal_and_27 = checking & signal_eq_16;
    assign lent$0 = signal_and_27 & signal_wire_195;
    assign signal_and_28 = lent$0 & signal_wire_139;
    assign signal_mux_57 = signal_and_28 ? signal_wire_137 : signal_wire_138;
    assign signal_wire_140 = hosts$data_write$data_1;
    assign signal_wire_141 = hosts$data_write$addr_1;
    assign signal_wire_142 = hosts$data_write$valid_1;
    assign signal_wire_143 = hosts$data_write$data_0;
    assign signal_wire_144 = hosts$data_write$addr_0;
    assign signal_wire_145 = hosts$data_write$valid_0;
    assign signal_eq_17 = checked == signal_const_1;
    assign signal_and_29 = checking & signal_eq_17;
    assign signal_eq_18 = checked == signal_const;
    assign signal_and_30 = checking & signal_eq_18;
    assign signal_select_142 = signal_inst_5[250:250];
    assign signal_wire_146 = signal_select_142;
    assign signal_select_143 = signal_inst_6[250:250];
    assign signal_wire_147 = signal_select_143;
    data_memory
        data_memory
        ( .clock(signal_wire_239),
          .clear(signal_wire_238),
          .halted_0(signal_wire_147),
          .halted_1(signal_wire_146),
          .walked_0(signal_and_30),
          .walked_1(signal_and_29),
          .writes$valid_0(signal_wire_145),
          .writes$addr_0(signal_wire_144),
          .writes$data_0(signal_wire_143),
          .writes$valid_1(signal_wire_142),
          .writes$addr_1(signal_wire_141),
          .writes$data_1(signal_wire_140),
          .reads_0(signal_mux_57),
          .reads_1(signal_mux_56),
          .dma$valid(frame_writes),
          .dma$addr(signal_mux_55),
          .dma$data(signal_mux_54),
          .words_0(signal_inst_2[15:0]),
          .words_1(signal_inst_2[31:16]),
          .whose_turn(signal_inst_2[32:32]),
          .keeps_0(signal_inst_2[33:33]),
          .keeps_1(signal_inst_2[34:34]),
          .host_write(signal_inst_2[35:35]),
          .written$valid(signal_inst_2[36:36]),
          .written$value(signal_inst_2[45:37]) );
    assign signal_select_144 = signal_inst_2[35:35];
    assign host_writes = signal_select_144;
    assign signal_not_13 = ~ host_writes;
    assign frame_may_land = signal_not_13 & owners_turn;
    assign frame_may_write = frame_may_land & signal_mux_53;
    assign signal_wire_148 = frame$fifty;
    assign signal_wire_149 = frame$base;
    assign signal_not_14 = ~ signal_wire_152;
    assign signal_wire_150 = frame$arm;
    assign signal_and_31 = signal_wire_150 & signal_not_14;
    assign signal_wire_151 = rd;
    frame_rx
        frame_rx
        ( .clock(signal_wire_239),
          .clear(signal_wire_238),
          .rd(signal_wire_151),
          .control$arm(signal_and_31),
          .control$base(signal_wire_149),
          .control$fifty(signal_wire_148),
          .may_write(frame_may_write),
          .other_selected(signal_wire_152),
          .write$valid(signal_inst_3[0:0]),
          .write$addr(signal_inst_3[9:1]),
          .write$data(signal_inst_3[25:10]),
          .ready(signal_inst_3[26:26]),
          .status$words(signal_inst_3[36:27]),
          .status$finished(signal_inst_3[37:37]),
          .status$fcs_ok(signal_inst_3[38:38]),
          .status$half(signal_inst_3[39:39]),
          .status$dropped(signal_inst_3[40:40]),
          .status$receiving(signal_inst_3[41:41]),
          .status$armed(signal_inst_3[42:42]) );
    assign signal_select_145 = signal_inst_3[26:26];
    assign signal_wire_152 = frame_usb;
    assign signal_mux_58 = signal_wire_152 ? signal_select_128 : signal_select_145;
    assign signal_and_32 = signal_mux_58 & frame_may_land;
    assign frame_could_write = signal_and_32;
    assign signal_and_33 = frame_could_write & signal_eq_14;
    assign signal_or_20 = signal_wire_201 | signal_wire_200;
    assign signal_or_21 = signal_or_20 | signal_wire_199;
    assign signal_or_22 = signal_or_21 | signal_and_33;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            signal_reg_8 <= signal_const;
        else
            if (go)
                signal_reg_8 <= chosen;
    end
    assign checked = signal_reg_8;
    assign signal_mux_59 = checked ? signal_or_17 : signal_or_22;
    assign signal_or_23 = signal_mux_59 | host_writes;
    assign signal_or_24 = signal_or_23 | signal_mux_52;
    assign signal_or_25 = signal_or_24 | turn_ends;
    assign signal_select_146 = signal_inst_4[20:20];
    assign checking = signal_select_146;
    assign abort = checking & signal_or_25;
    load_checker
        load_checker
        ( .clock(signal_wire_239),
          .clear(signal_wire_238),
          .check(go),
          .abort(abort),
          .written$valid(signal_select_127),
          .written$value(signal_select_126),
          .config$side_set_count(signal_mux_51),
          .config$side_set_base(signal_mux_50),
          .config$side_set_pindirs(signal_mux_49),
          .config$in_base(signal_mux_48),
          .config$in_count(signal_mux_47),
          .config$out_base(signal_mux_46),
          .config$out_count(signal_mux_45),
          .config$set_base(signal_mux_44),
          .config$set_count(signal_mux_43),
          .config$jmp_pin(signal_mux_42),
          .config$capture_pin(signal_mux_41),
          .config$capture_rising(signal_mux_40),
          .config$in_shift_right(signal_mux_39),
          .config$out_shift_right(signal_mux_38),
          .config$autopush(signal_mux_37),
          .config$push_threshold(signal_mux_36),
          .config$autopull(signal_mux_35),
          .config$pull_threshold(signal_mux_34),
          .config$crc_width(signal_mux_33),
          .config$crc_poly(signal_mux_32),
          .config$crc_init(signal_mux_31),
          .config$crc_reflect(signal_mux_30),
          .config$stuff_threshold(signal_mux_29),
          .config$stuff_level(signal_mux_28),
          .config$wrap_bottom(signal_mux_27),
          .config$wrap_top(signal_mux_26),
          .config$period_fraction(signal_mux_25),
          .config$autopull_data(signal_mux_24),
          .config$manchester(signal_mux_23),
          .config$line_code(signal_mux_22),
          .config$route(signal_mux_21),
          .config$crc_poly_high(signal_mux_20),
          .config$crc_init_high(signal_mux_19),
          .config$crc_complement(signal_mux_18),
          .setup$base(signal_wire_130),
          .setup$loaded$valid(signal_wire_129),
          .setup$loaded$value(signal_wire_128),
          .setup$floor(signal_wire_127),
          .setup$single_edge(signal_wire_126),
          .program_word(signal_mux_17),
          .data_word(signal_mux_16),
          .program_read$valid(signal_inst_4[0:0]),
          .program_read$value(signal_inst_4[9:1]),
          .data_read$valid(signal_inst_4[10:10]),
          .data_read$value(signal_inst_4[19:11]),
          .busy(signal_inst_4[20:20]),
          .finished(signal_inst_4[21:21]),
          .accepted(signal_inst_4[22:22]),
          .reject_pc(signal_inst_4[32:23]),
          .reason(signal_inst_4[37:33]) );
    assign signal_select_147 = signal_inst_4[21:21];
    assign signal_wire_153 = signal_select_147;
    assign accepts = signal_wire_153 & signal_wire_123;
    assign signal_and_34 = accepts & signal_eq_12;
    assign signal_mux_60 = signal_and_34 ? vdd : certified$1;
    assign signal_eq_19 = chosen == signal_const_1;
    assign signal_and_35 = go & signal_eq_19;
    assign signal_wire_154 = hosts$line_write$valid_1;
    assign signal_wire_155 = hosts$config_written_1;
    assign signal_wire_156 = hosts$program_write$valid_1;
    assign signal_or_26 = signal_wire_156 | signal_wire_155;
    assign signal_or_27 = signal_or_26 | signal_wire_154;
    assign signal_or_28 = signal_or_27 | signal_and_35;
    assign signal_mux_61 = signal_or_28 ? gnd : signal_mux_60;
    assign signal_wire_157 = signal_mux_61;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            certified$1 <= signal_const;
        else
            certified$1 <= signal_wire_157;
    end
    assign signal_wire_158 = hosts$start_1;
    assign signal_and_36 = signal_wire_158 & certified$1;
    assign signal_or_29 = signal_and_36 | starts_all;
    assign signal_and_37 = signal_or_29 & signal_not_5;
    assign signal_wire_159 = hosts$config$crc_complement_1;
    assign signal_wire_160 = hosts$config$crc_init_high_1;
    assign signal_wire_161 = hosts$config$crc_poly_high_1;
    assign signal_wire_162 = hosts$config$route_1;
    assign signal_wire_163 = hosts$config$line_code_1;
    assign signal_wire_164 = hosts$config$manchester_1;
    assign signal_wire_165 = hosts$config$autopull_data_1;
    assign signal_wire_166 = hosts$config$period_fraction_1;
    assign signal_wire_167 = hosts$config$wrap_top_1;
    assign signal_wire_168 = hosts$config$wrap_bottom_1;
    assign signal_wire_169 = hosts$config$stuff_level_1;
    assign signal_wire_170 = hosts$config$stuff_threshold_1;
    assign signal_wire_171 = hosts$config$crc_reflect_1;
    assign signal_wire_172 = hosts$config$crc_init_1;
    assign signal_wire_173 = hosts$config$crc_poly_1;
    assign signal_wire_174 = hosts$config$crc_width_1;
    assign signal_wire_175 = hosts$config$pull_threshold_1;
    assign signal_wire_176 = hosts$config$autopull_1;
    assign signal_wire_177 = hosts$config$push_threshold_1;
    assign signal_wire_178 = hosts$config$autopush_1;
    assign signal_wire_179 = hosts$config$out_shift_right_1;
    assign signal_wire_180 = hosts$config$in_shift_right_1;
    assign signal_wire_181 = hosts$config$capture_rising_1;
    assign signal_wire_182 = hosts$config$capture_pin_1;
    assign signal_wire_183 = hosts$config$jmp_pin_1;
    assign signal_wire_184 = hosts$config$set_count_1;
    assign signal_wire_185 = hosts$config$set_base_1;
    assign signal_wire_186 = hosts$config$out_count_1;
    assign signal_wire_187 = hosts$config$out_base_1;
    assign signal_wire_188 = hosts$config$in_count_1;
    assign signal_wire_189 = hosts$config$in_base_1;
    assign signal_wire_190 = hosts$config$side_set_pindirs_1;
    assign signal_wire_191 = hosts$config$side_set_base_1;
    assign signal_wire_192 = hosts$config$side_set_count_1;
    engine
        engine_1
        ( .clock(signal_wire_239),
          .clear(signal_wire_238),
          .config$side_set_count(signal_wire_192),
          .config$side_set_base(signal_wire_191),
          .config$side_set_pindirs(signal_wire_190),
          .config$in_base(signal_wire_189),
          .config$in_count(signal_wire_188),
          .config$out_base(signal_wire_187),
          .config$out_count(signal_wire_186),
          .config$set_base(signal_wire_185),
          .config$set_count(signal_wire_184),
          .config$jmp_pin(signal_wire_183),
          .config$capture_pin(signal_wire_182),
          .config$capture_rising(signal_wire_181),
          .config$in_shift_right(signal_wire_180),
          .config$out_shift_right(signal_wire_179),
          .config$autopush(signal_wire_178),
          .config$push_threshold(signal_wire_177),
          .config$autopull(signal_wire_176),
          .config$pull_threshold(signal_wire_175),
          .config$crc_width(signal_wire_174),
          .config$crc_poly(signal_wire_173),
          .config$crc_init(signal_wire_172),
          .config$crc_reflect(signal_wire_171),
          .config$stuff_threshold(signal_wire_170),
          .config$stuff_level(signal_wire_169),
          .config$wrap_bottom(signal_wire_168),
          .config$wrap_top(signal_wire_167),
          .config$period_fraction(signal_wire_166),
          .config$autopull_data(signal_wire_165),
          .config$manchester(signal_wire_164),
          .config$line_code(signal_wire_163),
          .config$route(signal_wire_162),
          .config$crc_poly_high(signal_wire_161),
          .config$crc_init_high(signal_wire_160),
          .config$crc_complement(signal_wire_159),
          .start(signal_and_37),
          .program_write$valid(signal_wire_156),
          .program_write$addr(signal_wire_121),
          .program_write$data(signal_wire_120),
          .program_read$valid(signal_and_18),
          .program_read$value(signal_wire_118),
          .data_word(signal_select_122),
          .tx$valid(signal_mux_15),
          .tx$value(signal_mux_14),
          .rx_pop(signal_wire_113),
          .clear_irq(signal_wire_112),
          .stop(signal_or_14),
          .flush(signal_wire_110),
          .inputs(signal_or_13),
          .line_write$valid(signal_wire_154),
          .line_write$addr(signal_wire_107),
          .line_write$data(signal_wire_106),
          .premises$period$valid(signal_reg_7),
          .premises$period$value(signal_reg_6),
          .premises$floor(signal_reg_5),
          .premises$single_edge(signal_reg_4),
          .route_full(route_full$1),
          .pin_out(signal_inst_5[31:0]),
          .pin_dir(signal_inst_5[63:32]),
          .pc(signal_inst_5[72:64]),
          .data_ptr(signal_inst_5[81:73]),
          .data_addr(signal_inst_5[90:82]),
          .x(signal_inst_5[106:91]),
          .y(signal_inst_5[122:107]),
          .p(signal_inst_5[138:123]),
          .t(signal_inst_5[162:139]),
          .t_fraction(signal_inst_5[178:163]),
          .osr(signal_inst_5[194:179]),
          .osr_count(signal_inst_5[199:195]),
          .isr(signal_inst_5[215:200]),
          .isr_count(signal_inst_5[220:216]),
          .now(signal_inst_5[244:221]),
          .stall(signal_inst_5[249:245]),
          .halted(signal_inst_5[250:250]),
          .free(signal_inst_5[251:251]),
          .irq(signal_inst_5[252:252]),
          .fault$underflow(signal_inst_5[253:253]),
          .fault$overflow(signal_inst_5[254:254]),
          .fault$missed_deadline(signal_inst_5[255:255]),
          .fault$decode(signal_inst_5[256:256]),
          .fault$assumption(signal_inst_5[257:257]),
          .faulted(signal_inst_5[258:258]),
          .capture(signal_inst_5[282:259]),
          .capture_armed(signal_inst_5[283:283]),
          .tx_level(signal_inst_5[287:284]),
          .rx_level(signal_inst_5[291:288]),
          .rx_head(signal_inst_5[307:292]),
          .instruction(signal_inst_5[323:308]),
          .program_word(signal_inst_5[339:324]),
          .decode_ok(signal_inst_5[340:340]),
          .opcode_onehot(signal_inst_5[348:341]),
          .wait_select(signal_inst_5[380:349]),
          .crc(signal_inst_5[412:381]),
          .crc_sending(signal_inst_5[413:413]),
          .stuff_run(signal_inst_5[418:414]),
          .flip_pending(signal_inst_5[419:419]),
          .flip_bit(signal_inst_5[420:420]),
          .push$valid(signal_inst_5[421:421]),
          .push$value(signal_inst_5[437:422]),
          .line_tx(signal_inst_5[441:438]),
          .line_rx(signal_inst_5[445:442]),
          .line_flag(signal_inst_5[446:446]),
          .line_last(signal_inst_5[447:447]),
          .line_stuff$sent(signal_inst_5[448:448]),
          .line_stuff$owed(signal_inst_5[449:449]),
          .line_stuff$held(signal_inst_5[464:450]),
          .line_stuff$count(signal_inst_5[468:465]),
          .line_stuff$draining(signal_inst_5[469:469]) );
    assign signal_select_148 = signal_inst_5[251:251];
    assign signal_wire_193 = signal_select_148;
    assign signal_eq_20 = chosen == signal_const_1;
    assign signal_and_38 = go & signal_eq_20;
    assign signal_not_15 = ~ signal_and_38;
    assign signal_and_39 = asks$1 & signal_not_15;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            signal_reg_9 <= signal_const;
        else
            signal_reg_9 <= signal_and_39;
    end
    assign waiting$1 = signal_reg_9;
    assign signal_wire_194 = hosts$check_1;
    assign signal_or_30 = signal_wire_194 | waiting$1;
    assign asks$1 = signal_or_30 & signal_wire_193;
    assign signal_select_149 = signal_inst_6[251:251];
    assign signal_wire_195 = signal_select_149;
    assign signal_eq_21 = chosen == signal_const;
    assign signal_and_40 = go & signal_eq_21;
    assign signal_not_16 = ~ signal_and_40;
    assign signal_and_41 = asks$0 & signal_not_16;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            signal_reg_10 <= signal_const;
        else
            signal_reg_10 <= signal_and_41;
    end
    assign waiting$0 = signal_reg_10;
    assign signal_wire_196 = hosts$check_0;
    assign signal_or_31 = signal_wire_196 | waiting$0;
    assign asks$0 = signal_or_31 & signal_wire_195;
    assign signal_const_56 = 16'b1111111111111111;
    assign turn_ends = turn_cycle == signal_const_56;
    assign signal_add = chosen + signal_const_1;
    assign signal_eq_22 = chosen == signal_const_1;
    assign signal_mux_62 = signal_eq_22 ? signal_const : signal_add;
    assign signal_wire_197 = signal_mux_62;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            chosen <= signal_const;
        else
            if (turn_ends)
                chosen <= signal_wire_197;
    end
    assign signal_mux_63 = chosen ? asks$1 : asks$0;
    assign signal_const_63 = 16'b0000000000000001;
    assign signal_add_1 = turn_cycle + signal_const_63;
    assign signal_wire_198 = signal_add_1;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            turn_cycle <= signal_const_18;
        else
            turn_cycle <= signal_wire_198;
    end
    assign turn_starts = turn_cycle == signal_const_18;
    assign go = turn_starts & signal_mux_63;
    assign signal_and_42 = go & signal_eq_9;
    assign signal_wire_199 = hosts$line_write$valid_0;
    assign signal_wire_200 = hosts$config_written_0;
    assign signal_wire_201 = hosts$program_write$valid_0;
    assign signal_or_32 = signal_wire_201 | signal_wire_200;
    assign signal_or_33 = signal_or_32 | signal_wire_199;
    assign signal_or_34 = signal_or_33 | signal_and_42;
    assign signal_mux_64 = signal_or_34 ? gnd : signal_mux_10;
    assign signal_wire_202 = signal_mux_64;
    always @(posedge signal_wire_239) begin
        if (signal_wire_238)
            certified$0 <= signal_const;
        else
            certified$0 <= signal_wire_202;
    end
    assign signal_wire_203 = hosts$start_0;
    assign signal_and_43 = signal_wire_203 & certified$0;
    assign signal_or_35 = signal_and_43 | starts_all;
    assign signal_and_44 = signal_or_35 & signal_not_3;
    assign signal_wire_204 = hosts$config$crc_complement_0;
    assign signal_wire_205 = hosts$config$crc_init_high_0;
    assign signal_wire_206 = hosts$config$crc_poly_high_0;
    assign signal_wire_207 = hosts$config$route_0;
    assign signal_wire_208 = hosts$config$line_code_0;
    assign signal_wire_209 = hosts$config$manchester_0;
    assign signal_wire_210 = hosts$config$autopull_data_0;
    assign signal_wire_211 = hosts$config$period_fraction_0;
    assign signal_wire_212 = hosts$config$wrap_top_0;
    assign signal_wire_213 = hosts$config$wrap_bottom_0;
    assign signal_wire_214 = hosts$config$stuff_level_0;
    assign signal_wire_215 = hosts$config$stuff_threshold_0;
    assign signal_wire_216 = hosts$config$crc_reflect_0;
    assign signal_wire_217 = hosts$config$crc_init_0;
    assign signal_wire_218 = hosts$config$crc_poly_0;
    assign signal_wire_219 = hosts$config$crc_width_0;
    assign signal_wire_220 = hosts$config$pull_threshold_0;
    assign signal_wire_221 = hosts$config$autopull_0;
    assign signal_wire_222 = hosts$config$push_threshold_0;
    assign signal_wire_223 = hosts$config$autopush_0;
    assign signal_wire_224 = hosts$config$out_shift_right_0;
    assign signal_wire_225 = hosts$config$in_shift_right_0;
    assign signal_wire_226 = hosts$config$capture_rising_0;
    assign signal_wire_227 = hosts$config$capture_pin_0;
    assign signal_wire_228 = hosts$config$jmp_pin_0;
    assign signal_wire_229 = hosts$config$set_count_0;
    assign signal_wire_230 = hosts$config$set_base_0;
    assign signal_wire_231 = hosts$config$out_count_0;
    assign signal_wire_232 = hosts$config$out_base_0;
    assign signal_wire_233 = hosts$config$in_count_0;
    assign signal_wire_234 = hosts$config$in_base_0;
    assign signal_wire_235 = hosts$config$side_set_pindirs_0;
    assign signal_wire_236 = hosts$config$side_set_base_0;
    assign signal_wire_237 = hosts$config$side_set_count_0;
    assign signal_wire_238 = clear;
    assign signal_wire_239 = clock;
    engine
        engine_0
        ( .clock(signal_wire_239),
          .clear(signal_wire_238),
          .config$side_set_count(signal_wire_237),
          .config$side_set_base(signal_wire_236),
          .config$side_set_pindirs(signal_wire_235),
          .config$in_base(signal_wire_234),
          .config$in_count(signal_wire_233),
          .config$out_base(signal_wire_232),
          .config$out_count(signal_wire_231),
          .config$set_base(signal_wire_230),
          .config$set_count(signal_wire_229),
          .config$jmp_pin(signal_wire_228),
          .config$capture_pin(signal_wire_227),
          .config$capture_rising(signal_wire_226),
          .config$in_shift_right(signal_wire_225),
          .config$out_shift_right(signal_wire_224),
          .config$autopush(signal_wire_223),
          .config$push_threshold(signal_wire_222),
          .config$autopull(signal_wire_221),
          .config$pull_threshold(signal_wire_220),
          .config$crc_width(signal_wire_219),
          .config$crc_poly(signal_wire_218),
          .config$crc_init(signal_wire_217),
          .config$crc_reflect(signal_wire_216),
          .config$stuff_threshold(signal_wire_215),
          .config$stuff_level(signal_wire_214),
          .config$wrap_bottom(signal_wire_213),
          .config$wrap_top(signal_wire_212),
          .config$period_fraction(signal_wire_211),
          .config$autopull_data(signal_wire_210),
          .config$manchester(signal_wire_209),
          .config$line_code(signal_wire_208),
          .config$route(signal_wire_207),
          .config$crc_poly_high(signal_wire_206),
          .config$crc_init_high(signal_wire_205),
          .config$crc_complement(signal_wire_204),
          .start(signal_and_44),
          .program_write$valid(signal_wire_201),
          .program_write$addr(signal_wire_104),
          .program_write$data(signal_wire_103),
          .program_read$valid(signal_and_13),
          .program_read$value(signal_wire_118),
          .data_word(signal_select_123),
          .tx$valid(signal_mux_9),
          .tx$value(signal_mux_8),
          .rx_pop(signal_wire_98),
          .clear_irq(signal_wire_97),
          .stop(signal_or_10),
          .flush(signal_wire_95),
          .inputs(signal_or_9),
          .line_write$valid(signal_wire_199),
          .line_write$addr(signal_wire_92),
          .line_write$data(signal_wire_91),
          .premises$period$valid(signal_reg_3),
          .premises$period$value(signal_reg_2),
          .premises$floor(signal_reg_1),
          .premises$single_edge(signal_reg),
          .route_full(route_full$0),
          .pin_out(signal_inst_6[31:0]),
          .pin_dir(signal_inst_6[63:32]),
          .pc(signal_inst_6[72:64]),
          .data_ptr(signal_inst_6[81:73]),
          .data_addr(signal_inst_6[90:82]),
          .x(signal_inst_6[106:91]),
          .y(signal_inst_6[122:107]),
          .p(signal_inst_6[138:123]),
          .t(signal_inst_6[162:139]),
          .t_fraction(signal_inst_6[178:163]),
          .osr(signal_inst_6[194:179]),
          .osr_count(signal_inst_6[199:195]),
          .isr(signal_inst_6[215:200]),
          .isr_count(signal_inst_6[220:216]),
          .now(signal_inst_6[244:221]),
          .stall(signal_inst_6[249:245]),
          .halted(signal_inst_6[250:250]),
          .free(signal_inst_6[251:251]),
          .irq(signal_inst_6[252:252]),
          .fault$underflow(signal_inst_6[253:253]),
          .fault$overflow(signal_inst_6[254:254]),
          .fault$missed_deadline(signal_inst_6[255:255]),
          .fault$decode(signal_inst_6[256:256]),
          .fault$assumption(signal_inst_6[257:257]),
          .faulted(signal_inst_6[258:258]),
          .capture(signal_inst_6[282:259]),
          .capture_armed(signal_inst_6[283:283]),
          .tx_level(signal_inst_6[287:284]),
          .rx_level(signal_inst_6[291:288]),
          .rx_head(signal_inst_6[307:292]),
          .instruction(signal_inst_6[323:308]),
          .program_word(signal_inst_6[339:324]),
          .decode_ok(signal_inst_6[340:340]),
          .opcode_onehot(signal_inst_6[348:341]),
          .wait_select(signal_inst_6[380:349]),
          .crc(signal_inst_6[412:381]),
          .crc_sending(signal_inst_6[413:413]),
          .stuff_run(signal_inst_6[418:414]),
          .flip_pending(signal_inst_6[419:419]),
          .flip_bit(signal_inst_6[420:420]),
          .push$valid(signal_inst_6[421:421]),
          .push$value(signal_inst_6[437:422]),
          .line_tx(signal_inst_6[441:438]),
          .line_rx(signal_inst_6[445:442]),
          .line_flag(signal_inst_6[446:446]),
          .line_last(signal_inst_6[447:447]),
          .line_stuff$sent(signal_inst_6[448:448]),
          .line_stuff$owed(signal_inst_6[449:449]),
          .line_stuff$held(signal_inst_6[464:450]),
          .line_stuff$count(signal_inst_6[468:465]),
          .line_stuff$draining(signal_inst_6[469:469]) );
    assign signal_select_150 = signal_inst_6[31:0];
    assign signal_wire_240 = signal_select_150;
    assign engines$pin_out_0 = signal_wire_240;
    assign engines$pin_dir_0 = signal_wire_108;
    assign engines$pc_0 = signal_wire_89;
    assign engines$data_ptr_0 = signal_wire_88;
    assign engines$data_addr_0 = signal_wire_138;
    assign engines$x_0 = signal_wire_87;
    assign engines$y_0 = signal_wire_86;
    assign engines$p_0 = signal_wire_85;
    assign engines$t_0 = signal_wire_84;
    assign engines$t_fraction_0 = signal_wire_83;
    assign engines$osr_0 = signal_wire_82;
    assign engines$osr_count_0 = signal_wire_81;
    assign engines$isr_0 = signal_wire_80;
    assign engines$isr_count_0 = signal_wire_79;
    assign engines$now_0 = signal_wire_78;
    assign engines$stall_0 = signal_wire_77;
    assign engines$halted_0 = signal_wire_147;
    assign engines$free_0 = signal_wire_195;
    assign engines$irq_0 = signal_wire_76;
    assign engines$fault$underflow_0 = signal_wire_75;
    assign engines$fault$overflow_0 = signal_wire_74;
    assign engines$fault$missed_deadline_0 = signal_wire_73;
    assign engines$fault$decode_0 = signal_wire_72;
    assign engines$fault$assumption_0 = signal_wire_71;
    assign engines$faulted_0 = faulted$0;
    assign engines$capture_0 = signal_wire_70;
    assign engines$capture_armed_0 = signal_wire_69;
    assign engines$tx_level_0 = signal_wire_105;
    assign engines$rx_level_0 = signal_wire_68;
    assign engines$rx_head_0 = signal_wire_67;
    assign engines$instruction_0 = signal_wire_66;
    assign engines$program_word_0 = signal_wire_125;
    assign engines$decode_ok_0 = signal_wire_65;
    assign engines$opcode_onehot_0 = signal_wire_64;
    assign engines$wait_select_0 = signal_wire_63;
    assign engines$crc_0 = signal_wire_62;
    assign engines$crc_sending_0 = signal_wire_61;
    assign engines$stuff_run_0 = signal_wire_60;
    assign engines$flip_pending_0 = signal_wire_59;
    assign engines$flip_bit_0 = signal_wire_58;
    assign engines$push$valid_0 = signal_wire_116;
    assign engines$push$value_0 = signal_wire_114;
    assign engines$line_tx_0 = signal_wire_57;
    assign engines$line_rx_0 = signal_wire_56;
    assign engines$line_flag_0 = signal_wire_55;
    assign engines$line_last_0 = signal_wire_54;
    assign engines$line_stuff$sent_0 = signal_wire_53;
    assign engines$line_stuff$owed_0 = signal_wire_52;
    assign engines$line_stuff$held_0 = signal_wire_51;
    assign engines$line_stuff$count_0 = signal_wire_50;
    assign engines$line_stuff$draining_0 = signal_wire_49;
    assign engines$pin_out_1 = signal_wire_93;
    assign engines$pin_dir_1 = signal_wire_94;
    assign engines$pc_1 = signal_wire_48;
    assign engines$data_ptr_1 = signal_wire_47;
    assign engines$data_addr_1 = signal_wire_136;
    assign engines$x_1 = signal_wire_46;
    assign engines$y_1 = signal_wire_45;
    assign engines$p_1 = signal_wire_44;
    assign engines$t_1 = signal_wire_43;
    assign engines$t_fraction_1 = signal_wire_42;
    assign engines$osr_1 = signal_wire_41;
    assign engines$osr_count_1 = signal_wire_40;
    assign engines$isr_1 = signal_wire_39;
    assign engines$isr_count_1 = signal_wire_38;
    assign engines$now_1 = signal_wire_37;
    assign engines$stall_1 = signal_wire_36;
    assign engines$halted_1 = signal_wire_146;
    assign engines$free_1 = signal_wire_193;
    assign engines$irq_1 = signal_wire_35;
    assign engines$fault$underflow_1 = signal_wire_34;
    assign engines$fault$overflow_1 = signal_wire_33;
    assign engines$fault$missed_deadline_1 = signal_wire_32;
    assign engines$fault$decode_1 = signal_wire_31;
    assign engines$fault$assumption_1 = signal_wire_30;
    assign engines$faulted_1 = faulted$1;
    assign engines$capture_1 = signal_wire_29;
    assign engines$capture_armed_1 = signal_wire_28;
    assign engines$tx_level_1 = signal_wire_90;
    assign engines$rx_level_1 = signal_wire_27;
    assign engines$rx_head_1 = signal_wire_26;
    assign engines$instruction_1 = signal_wire_25;
    assign engines$program_word_1 = signal_wire_124;
    assign engines$decode_ok_1 = signal_wire_24;
    assign engines$opcode_onehot_1 = signal_wire_23;
    assign engines$wait_select_1 = signal_wire_22;
    assign engines$crc_1 = signal_wire_21;
    assign engines$crc_sending_1 = signal_wire_20;
    assign engines$stuff_run_1 = signal_wire_19;
    assign engines$flip_pending_1 = signal_wire_18;
    assign engines$flip_bit_1 = signal_wire_17;
    assign engines$push$valid_1 = signal_wire_101;
    assign engines$push$value_1 = signal_wire_99;
    assign engines$line_tx_1 = signal_wire_16;
    assign engines$line_rx_1 = signal_wire_15;
    assign engines$line_flag_1 = signal_wire_14;
    assign engines$line_last_1 = signal_wire_13;
    assign engines$line_stuff$sent_1 = signal_wire_12;
    assign engines$line_stuff$owed_1 = signal_wire_11;
    assign engines$line_stuff$held_1 = signal_wire_10;
    assign engines$line_stuff$count_1 = signal_wire_9;
    assign engines$line_stuff$draining_1 = signal_wire_8;
    assign pin_out = signal_select_16;
    assign pin_dir = signal_select_15;
    assign check$verdicts$busy_0 = verdict$0$busy;
    assign check$verdicts$accepted_0 = verdict$0$accepted;
    assign check$verdicts$reject_pc_0 = verdict$0$reject_pc;
    assign check$verdicts$reason_0 = verdict$0$reason;
    assign check$verdicts$busy_1 = verdict$1$busy;
    assign check$verdicts$accepted_1 = verdict$1$accepted;
    assign check$verdicts$reject_pc_1 = verdict$1$reject_pc;
    assign check$verdicts$reason_1 = verdict$1$reason;
    assign check$certified_0 = certified$0;
    assign check$certified_1 = certified$1;
    assign check$refused_0 = refused$0;
    assign check$refused_1 = refused$1;
    assign frame$words = signal_select_12;
    assign frame$finished = signal_select_111;
    assign frame$fcs_ok = signal_select_112;
    assign frame$half = signal_select_11;
    assign frame$dropped = signal_select_114;
    assign frame$receiving = signal_select_113;
    assign frame$armed = signal_select_10;
    assign usb$words = signal_select_9;
    assign usb$finished = signal_select_106;
    assign usb$crc5_ok = signal_select_8;
    assign usb$crc16_ok = signal_select_7;
    assign usb$good = signal_select_107;
    assign usb$half = signal_select_6;
    assign usb$aligned = signal_select_5;
    assign usb$stuff_error = signal_select_109;
    assign usb$dropped = signal_select_110;
    assign usb$receiving = signal_select_108;
    assign usb$armed = signal_select_4;
    assign stamps$head$time = signal_select_3;
    assign stamps$head$pins = signal_select_2;
    assign stamps$level = signal_select_1;
    assign stamps$lost = signal_select;

endmodule
module host_spi (
    clock,
    clear,
    sck,
    mosi,
    cs_n,
    tx_byte,
    miso,
    rx_byte,
    rx_valid,
    frame_start,
    frame_end
);

    input clock;
    input clear;
    input sck;
    input mosi;
    input cs_n;
    input [7:0] tx_byte;
    output miso;
    output [7:0] rx_byte;
    output rx_valid;
    output frame_start;
    output frame_end;

    wire signal_not;
    wire frame_end_0;
    wire signal_const;
    reg rx_valid_0;
    wire [2:0] signal_const_1;
    wire signal_eq;
    wire last_bit;
    wire [7:0] signal_const_2;
    wire signal_wire;
    reg mosi_meta;
    reg mosi_0;
    wire [6:0] signal_select;
    wire [7:0] signal_cat;
    wire [7:0] signal_mux;
    wire [7:0] signal_wire_1;
    reg [7:0] shift_in;
    wire [6:0] signal_select_1;
    wire [7:0] signal_cat_1;
    reg [7:0] rx_byte_0;
    wire [7:0] signal_wire_2;
    wire gnd;
    wire [6:0] signal_select_2;
    wire [7:0] signal_cat_2;
    wire [7:0] signal_mux_1;
    wire [2:0] signal_const_7;
    wire [2:0] signal_const_10;
    wire [2:0] signal_add;
    wire signal_not_1;
    wire signal_and;
    wire sck_rise;
    wire [2:0] signal_mux_2;
    wire [2:0] signal_mux_3;
    wire [2:0] signal_wire_3;
    reg [2:0] count;
    wire signal_eq_1;
    reg sck_last;
    wire signal_wire_4;
    reg sck_meta;
    reg sck_0;
    wire signal_not_2;
    wire signal_and_1;
    wire sck_fall;
    wire signal_and_2;
    reg selected_last;
    wire signal_not_3;
    wire frame_start_0;
    wire signal_or;
    wire [7:0] signal_mux_4;
    wire [7:0] signal_wire_5;
    reg [7:0] shift_out;
    wire signal_select_3;
    wire signal_wire_6;
    wire signal_wire_7;
    wire signal_wire_8;
    reg cs_n_meta;
    reg cs_n_0;
    wire selected;
    wire signal_and_3;
    assign signal_not = ~ selected;
    assign frame_end_0 = signal_not & selected_last;
    assign signal_const = 1'b0;
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            rx_valid_0 <= signal_const;
        else
            rx_valid_0 <= last_bit;
    end
    assign signal_const_1 = 3'b111;
    assign signal_eq = count == signal_const_1;
    assign last_bit = sck_rise & signal_eq;
    assign signal_const_2 = 8'b00000000;
    assign signal_wire = mosi;
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            mosi_meta <= signal_const;
        else
            mosi_meta <= signal_wire;
    end
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            mosi_0 <= signal_const;
        else
            mosi_0 <= mosi_meta;
    end
    assign signal_select = shift_in[6:0];
    assign signal_cat = { signal_select,
                          mosi_0 };
    assign signal_mux = sck_rise ? signal_cat : shift_in;
    assign signal_wire_1 = signal_mux;
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            shift_in <= signal_const_2;
        else
            shift_in <= signal_wire_1;
    end
    assign signal_select_1 = shift_in[6:0];
    assign signal_cat_1 = { signal_select_1,
                            mosi_0 };
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            rx_byte_0 <= signal_const_2;
        else
            if (last_bit)
                rx_byte_0 <= signal_cat_1;
    end
    assign signal_wire_2 = tx_byte;
    assign gnd = 1'b0;
    assign signal_select_2 = shift_out[6:0];
    assign signal_cat_2 = { signal_select_2,
                            gnd };
    assign signal_mux_1 = sck_fall ? signal_cat_2 : shift_out;
    assign signal_const_7 = 3'b000;
    assign signal_const_10 = 3'b001;
    assign signal_add = count + signal_const_10;
    assign signal_not_1 = ~ sck_last;
    assign signal_and = selected & sck_0;
    assign sck_rise = signal_and & signal_not_1;
    assign signal_mux_2 = sck_rise ? signal_add : count;
    assign signal_mux_3 = frame_start_0 ? signal_const_7 : signal_mux_2;
    assign signal_wire_3 = signal_mux_3;
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            count <= signal_const_7;
        else
            count <= signal_wire_3;
    end
    assign signal_eq_1 = count == signal_const_7;
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            sck_last <= signal_const;
        else
            sck_last <= sck_0;
    end
    assign signal_wire_4 = sck;
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            sck_meta <= signal_const;
        else
            sck_meta <= signal_wire_4;
    end
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            sck_0 <= signal_const;
        else
            sck_0 <= sck_meta;
    end
    assign signal_not_2 = ~ sck_0;
    assign signal_and_1 = selected & signal_not_2;
    assign sck_fall = signal_and_1 & sck_last;
    assign signal_and_2 = sck_fall & signal_eq_1;
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            selected_last <= signal_const;
        else
            selected_last <= selected;
    end
    assign signal_not_3 = ~ selected_last;
    assign frame_start_0 = selected & signal_not_3;
    assign signal_or = frame_start_0 | signal_and_2;
    assign signal_mux_4 = signal_or ? signal_wire_2 : signal_mux_1;
    assign signal_wire_5 = signal_mux_4;
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            shift_out <= signal_const_2;
        else
            shift_out <= signal_wire_5;
    end
    assign signal_select_3 = shift_out[7:7];
    assign signal_wire_6 = clear;
    assign signal_wire_7 = clock;
    assign signal_wire_8 = cs_n;
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            cs_n_meta <= signal_const;
        else
            cs_n_meta <= signal_wire_8;
    end
    always @(posedge signal_wire_7) begin
        if (signal_wire_6)
            cs_n_0 <= signal_const;
        else
            cs_n_0 <= cs_n_meta;
    end
    assign selected = ~ cs_n_0;
    assign signal_and_3 = selected & signal_select_3;
    assign miso = signal_and_3;
    assign rx_byte = rx_byte_0;
    assign rx_valid = rx_valid_0;
    assign frame_start = frame_start_0;
    assign frame_end = frame_end_0;

endmodule
module host_port (
    clock,
    clear,
    sck,
    mosi,
    cs_n,
    status$pc_0,
    status$now_0,
    status$capture_0,
    status$halted_0,
    status$irq_0,
    status$fault$underflow_0,
    status$fault$overflow_0,
    status$fault$missed_deadline_0,
    status$fault$decode_0,
    status$fault$assumption_0,
    status$tx_level_0,
    status$rx_level_0,
    status$rx_head_0,
    status$certified_0,
    status$refused_0,
    status$pc_1,
    status$now_1,
    status$capture_1,
    status$halted_1,
    status$irq_1,
    status$fault$underflow_1,
    status$fault$overflow_1,
    status$fault$missed_deadline_1,
    status$fault$decode_1,
    status$fault$assumption_1,
    status$tx_level_1,
    status$rx_level_1,
    status$rx_head_1,
    status$certified_1,
    status$refused_1,
    check$busy_0,
    check$accepted_0,
    check$reject_pc_0,
    check$reason_0,
    check$busy_1,
    check$accepted_1,
    check$reject_pc_1,
    check$reason_1,
    frame$words,
    frame$finished,
    frame$fcs_ok,
    frame$half,
    frame$dropped,
    frame$receiving,
    frame$armed,
    usb$words,
    usb$finished,
    usb$crc5_ok,
    usb$crc16_ok,
    usb$half,
    usb$aligned,
    usb$stuff_error,
    usb$dropped,
    usb$receiving,
    usb$armed,
    stamps$head$time,
    stamps$head$pins,
    stamps$level,
    stamps$lost,
    usb$good,
    miso,
    engines$config$side_set_count_0,
    engines$config$side_set_base_0,
    engines$config$side_set_pindirs_0,
    engines$config$in_base_0,
    engines$config$in_count_0,
    engines$config$out_base_0,
    engines$config$out_count_0,
    engines$config$set_base_0,
    engines$config$set_count_0,
    engines$config$jmp_pin_0,
    engines$config$capture_pin_0,
    engines$config$capture_rising_0,
    engines$config$in_shift_right_0,
    engines$config$out_shift_right_0,
    engines$config$autopush_0,
    engines$config$push_threshold_0,
    engines$config$autopull_0,
    engines$config$pull_threshold_0,
    engines$config$crc_width_0,
    engines$config$crc_poly_0,
    engines$config$crc_init_0,
    engines$config$crc_reflect_0,
    engines$config$stuff_threshold_0,
    engines$config$stuff_level_0,
    engines$config$wrap_bottom_0,
    engines$config$wrap_top_0,
    engines$config$period_fraction_0,
    engines$config$autopull_data_0,
    engines$config$manchester_0,
    engines$config$line_code_0,
    engines$config$route_0,
    engines$config$crc_poly_high_0,
    engines$config$crc_init_high_0,
    engines$config$crc_complement_0,
    engines$start_0,
    engines$program_write$valid_0,
    engines$program_write$addr_0,
    engines$program_write$data_0,
    engines$data_write$valid_0,
    engines$data_write$addr_0,
    engines$data_write$data_0,
    engines$tx$valid_0,
    engines$tx$value_0,
    engines$rx_pop_0,
    engines$clear_irq_0,
    engines$stop_0,
    engines$flush_0,
    engines$check_0,
    engines$config_written_0,
    engines$line_write$valid_0,
    engines$line_write$addr_0,
    engines$line_write$data_0,
    engines$config$side_set_count_1,
    engines$config$side_set_base_1,
    engines$config$side_set_pindirs_1,
    engines$config$in_base_1,
    engines$config$in_count_1,
    engines$config$out_base_1,
    engines$config$out_count_1,
    engines$config$set_base_1,
    engines$config$set_count_1,
    engines$config$jmp_pin_1,
    engines$config$capture_pin_1,
    engines$config$capture_rising_1,
    engines$config$in_shift_right_1,
    engines$config$out_shift_right_1,
    engines$config$autopush_1,
    engines$config$push_threshold_1,
    engines$config$autopull_1,
    engines$config$pull_threshold_1,
    engines$config$crc_width_1,
    engines$config$crc_poly_1,
    engines$config$crc_init_1,
    engines$config$crc_reflect_1,
    engines$config$stuff_threshold_1,
    engines$config$stuff_level_1,
    engines$config$wrap_bottom_1,
    engines$config$wrap_top_1,
    engines$config$period_fraction_1,
    engines$config$autopull_data_1,
    engines$config$manchester_1,
    engines$config$line_code_1,
    engines$config$route_1,
    engines$config$crc_poly_high_1,
    engines$config$crc_init_high_1,
    engines$config$crc_complement_1,
    engines$start_1,
    engines$program_write$valid_1,
    engines$program_write$addr_1,
    engines$program_write$data_1,
    engines$data_write$valid_1,
    engines$data_write$addr_1,
    engines$data_write$data_1,
    engines$tx$valid_1,
    engines$tx$value_1,
    engines$rx_pop_1,
    engines$clear_irq_1,
    engines$stop_1,
    engines$flush_1,
    engines$check_1,
    engines$config_written_1,
    engines$line_write$valid_1,
    engines$line_write$addr_1,
    engines$line_write$data_1,
    check_setup$base,
    check_setup$loaded$valid,
    check_setup$loaded$value,
    check_setup$floor,
    check_setup$single_edge,
    start_all,
    frame$arm,
    frame$base,
    frame$fifty,
    frame_pin,
    frame_usb,
    frame_owner,
    stamps$mask,
    stamps$engine,
    stamps$flush,
    stamps$pop
);

    input clock;
    input clear;
    input sck;
    input mosi;
    input cs_n;
    input [8:0] status$pc_0;
    input [23:0] status$now_0;
    input [23:0] status$capture_0;
    input status$halted_0;
    input status$irq_0;
    input status$fault$underflow_0;
    input status$fault$overflow_0;
    input status$fault$missed_deadline_0;
    input status$fault$decode_0;
    input status$fault$assumption_0;
    input [3:0] status$tx_level_0;
    input [3:0] status$rx_level_0;
    input [15:0] status$rx_head_0;
    input status$certified_0;
    input status$refused_0;
    input [8:0] status$pc_1;
    input [23:0] status$now_1;
    input [23:0] status$capture_1;
    input status$halted_1;
    input status$irq_1;
    input status$fault$underflow_1;
    input status$fault$overflow_1;
    input status$fault$missed_deadline_1;
    input status$fault$decode_1;
    input status$fault$assumption_1;
    input [3:0] status$tx_level_1;
    input [3:0] status$rx_level_1;
    input [15:0] status$rx_head_1;
    input status$certified_1;
    input status$refused_1;
    input check$busy_0;
    input check$accepted_0;
    input [9:0] check$reject_pc_0;
    input [4:0] check$reason_0;
    input check$busy_1;
    input check$accepted_1;
    input [9:0] check$reject_pc_1;
    input [4:0] check$reason_1;
    input [9:0] frame$words;
    input frame$finished;
    input frame$fcs_ok;
    input frame$half;
    input frame$dropped;
    input frame$receiving;
    input frame$armed;
    input [9:0] usb$words;
    input usb$finished;
    input usb$crc5_ok;
    input usb$crc16_ok;
    input usb$half;
    input usb$aligned;
    input usb$stuff_error;
    input usb$dropped;
    input usb$receiving;
    input usb$armed;
    input [23:0] stamps$head$time;
    input [19:0] stamps$head$pins;
    input [2:0] stamps$level;
    input stamps$lost;
    input usb$good;
    output miso;
    output [1:0] engines$config$side_set_count_0;
    output [4:0] engines$config$side_set_base_0;
    output engines$config$side_set_pindirs_0;
    output [4:0] engines$config$in_base_0;
    output [4:0] engines$config$in_count_0;
    output [4:0] engines$config$out_base_0;
    output [4:0] engines$config$out_count_0;
    output [4:0] engines$config$set_base_0;
    output [2:0] engines$config$set_count_0;
    output [4:0] engines$config$jmp_pin_0;
    output [4:0] engines$config$capture_pin_0;
    output engines$config$capture_rising_0;
    output engines$config$in_shift_right_0;
    output engines$config$out_shift_right_0;
    output engines$config$autopush_0;
    output [4:0] engines$config$push_threshold_0;
    output engines$config$autopull_0;
    output [4:0] engines$config$pull_threshold_0;
    output [5:0] engines$config$crc_width_0;
    output [15:0] engines$config$crc_poly_0;
    output [15:0] engines$config$crc_init_0;
    output engines$config$crc_reflect_0;
    output [4:0] engines$config$stuff_threshold_0;
    output engines$config$stuff_level_0;
    output [8:0] engines$config$wrap_bottom_0;
    output [8:0] engines$config$wrap_top_0;
    output [15:0] engines$config$period_fraction_0;
    output engines$config$autopull_data_0;
    output engines$config$manchester_0;
    output engines$config$line_code_0;
    output engines$config$route_0;
    output [15:0] engines$config$crc_poly_high_0;
    output [15:0] engines$config$crc_init_high_0;
    output engines$config$crc_complement_0;
    output engines$start_0;
    output engines$program_write$valid_0;
    output [8:0] engines$program_write$addr_0;
    output [15:0] engines$program_write$data_0;
    output engines$data_write$valid_0;
    output [8:0] engines$data_write$addr_0;
    output [15:0] engines$data_write$data_0;
    output engines$tx$valid_0;
    output [15:0] engines$tx$value_0;
    output engines$rx_pop_0;
    output engines$clear_irq_0;
    output engines$stop_0;
    output engines$flush_0;
    output engines$check_0;
    output engines$config_written_0;
    output engines$line_write$valid_0;
    output [4:0] engines$line_write$addr_0;
    output [15:0] engines$line_write$data_0;
    output [1:0] engines$config$side_set_count_1;
    output [4:0] engines$config$side_set_base_1;
    output engines$config$side_set_pindirs_1;
    output [4:0] engines$config$in_base_1;
    output [4:0] engines$config$in_count_1;
    output [4:0] engines$config$out_base_1;
    output [4:0] engines$config$out_count_1;
    output [4:0] engines$config$set_base_1;
    output [2:0] engines$config$set_count_1;
    output [4:0] engines$config$jmp_pin_1;
    output [4:0] engines$config$capture_pin_1;
    output engines$config$capture_rising_1;
    output engines$config$in_shift_right_1;
    output engines$config$out_shift_right_1;
    output engines$config$autopush_1;
    output [4:0] engines$config$push_threshold_1;
    output engines$config$autopull_1;
    output [4:0] engines$config$pull_threshold_1;
    output [5:0] engines$config$crc_width_1;
    output [15:0] engines$config$crc_poly_1;
    output [15:0] engines$config$crc_init_1;
    output engines$config$crc_reflect_1;
    output [4:0] engines$config$stuff_threshold_1;
    output engines$config$stuff_level_1;
    output [8:0] engines$config$wrap_bottom_1;
    output [8:0] engines$config$wrap_top_1;
    output [15:0] engines$config$period_fraction_1;
    output engines$config$autopull_data_1;
    output engines$config$manchester_1;
    output engines$config$line_code_1;
    output engines$config$route_1;
    output [15:0] engines$config$crc_poly_high_1;
    output [15:0] engines$config$crc_init_high_1;
    output engines$config$crc_complement_1;
    output engines$start_1;
    output engines$program_write$valid_1;
    output [8:0] engines$program_write$addr_1;
    output [15:0] engines$program_write$data_1;
    output engines$data_write$valid_1;
    output [8:0] engines$data_write$addr_1;
    output [15:0] engines$data_write$data_1;
    output engines$tx$valid_1;
    output [15:0] engines$tx$value_1;
    output engines$rx_pop_1;
    output engines$clear_irq_1;
    output engines$stop_1;
    output engines$flush_1;
    output engines$check_1;
    output engines$config_written_1;
    output engines$line_write$valid_1;
    output [4:0] engines$line_write$addr_1;
    output [15:0] engines$line_write$data_1;
    output [8:0] check_setup$base;
    output check_setup$loaded$valid;
    output [15:0] check_setup$loaded$value;
    output check_setup$floor;
    output check_setup$single_edge;
    output start_all;
    output frame$arm;
    output [8:0] frame$base;
    output frame$fifty;
    output [4:0] frame_pin;
    output frame_usb;
    output frame_owner;
    output [19:0] stamps$mask;
    output stamps$engine;
    output stamps$flush;
    output stamps$pop;

    wire [6:0] signal_const;
    wire signal_eq;
    wire signal_and;
    wire [6:0] signal_const_1;
    wire signal_eq_1;
    wire signal_and_1;
    wire [6:0] signal_const_2;
    wire signal_eq_2;
    wire signal_and_2;
    wire signal_or;
    wire signal_const_3;
    wire signal_select;
    wire [6:0] signal_const_4;
    wire signal_eq_3;
    wire signal_and_3;
    wire signal_and_4;
    reg signal_reg;
    wire signal_select_1;
    wire [6:0] signal_const_5;
    wire signal_eq_4;
    wire signal_and_5;
    wire signal_and_6;
    wire signal_select_2;
    wire signal_select_3;
    wire signal_select_4;
    wire signal_const_6;
    wire signal_eq_5;
    wire [6:0] signal_const_7;
    wire signal_eq_6;
    wire signal_and_7;
    wire signal_and_8;
    wire signal_eq_7;
    wire signal_and_9;
    wire signal_and_10;
    wire signal_eq_8;
    wire signal_select_5;
    wire signal_eq_9;
    wire signal_and_11;
    wire signal_and_12;
    wire signal_and_13;
    wire signal_eq_10;
    wire signal_select_6;
    wire signal_eq_11;
    wire signal_and_14;
    wire signal_and_15;
    wire signal_and_16;
    wire signal_eq_12;
    wire signal_select_7;
    wire signal_eq_13;
    wire signal_and_17;
    wire signal_and_18;
    wire signal_and_19;
    wire signal_eq_14;
    wire signal_select_8;
    wire signal_eq_15;
    wire signal_and_20;
    wire signal_and_21;
    wire signal_and_22;
    wire signal_eq_16;
    wire [6:0] signal_const_18;
    wire signal_eq_17;
    wire signal_and_23;
    wire signal_and_24;
    wire signal_eq_18;
    wire [6:0] signal_const_20;
    wire signal_eq_19;
    wire signal_and_25;
    wire signal_and_26;
    wire signal_eq_20;
    wire [6:0] signal_const_22;
    wire signal_eq_21;
    wire signal_and_27;
    wire signal_and_28;
    wire signal_eq_22;
    wire [6:0] signal_const_24;
    wire signal_eq_23;
    wire signal_and_29;
    wire signal_and_30;
    wire signal_eq_24;
    wire signal_select_9;
    wire signal_eq_25;
    wire signal_and_31;
    wire signal_and_32;
    wire signal_and_33;
    wire signal_select_10;
    wire signal_eq_26;
    wire [6:0] signal_const_29;
    wire signal_eq_27;
    wire signal_and_34;
    wire signal_and_35;
    wire signal_mux;
    wire signal_mux_1;
    wire signal_wire;
    reg configs$1$crc_complement;
    wire [15:0] signal_const_30;
    wire signal_eq_28;
    wire [6:0] signal_const_32;
    wire signal_eq_29;
    wire signal_and_36;
    wire signal_and_37;
    wire [15:0] signal_mux_2;
    wire [15:0] signal_mux_3;
    wire [15:0] signal_wire_1;
    reg [15:0] configs$1$crc_init_high;
    wire signal_eq_30;
    wire [6:0] signal_const_35;
    wire signal_eq_31;
    wire signal_and_38;
    wire signal_and_39;
    wire [15:0] signal_mux_4;
    wire [15:0] signal_mux_5;
    wire [15:0] signal_wire_2;
    reg [15:0] configs$1$crc_poly_high;
    wire signal_select_11;
    wire signal_eq_32;
    wire [6:0] signal_const_38;
    wire signal_eq_33;
    wire signal_and_40;
    wire signal_and_41;
    wire signal_mux_6;
    wire signal_mux_7;
    wire signal_wire_3;
    reg configs$1$route;
    wire signal_select_12;
    wire signal_eq_34;
    wire [6:0] signal_const_41;
    wire signal_eq_35;
    wire signal_and_42;
    wire signal_and_43;
    wire signal_mux_8;
    wire signal_mux_9;
    wire signal_wire_4;
    reg configs$1$line_code;
    wire signal_select_13;
    wire signal_eq_36;
    wire [6:0] signal_const_44;
    wire signal_eq_37;
    wire signal_and_44;
    wire signal_and_45;
    wire signal_mux_10;
    wire signal_mux_11;
    wire signal_wire_5;
    reg configs$1$manchester;
    wire signal_select_14;
    wire signal_eq_38;
    wire [6:0] signal_const_47;
    wire signal_eq_39;
    wire signal_and_46;
    wire signal_and_47;
    wire signal_mux_12;
    wire signal_mux_13;
    wire signal_wire_6;
    reg configs$1$autopull_data;
    wire signal_eq_40;
    wire [6:0] signal_const_50;
    wire signal_eq_41;
    wire signal_and_48;
    wire signal_and_49;
    wire [15:0] signal_mux_14;
    wire [15:0] signal_mux_15;
    wire [15:0] signal_wire_7;
    reg [15:0] configs$1$period_fraction;
    wire [8:0] signal_const_51;
    wire [8:0] signal_select_15;
    wire signal_eq_42;
    wire [6:0] signal_const_53;
    wire signal_eq_43;
    wire signal_and_50;
    wire signal_and_51;
    wire [8:0] signal_mux_16;
    wire [8:0] signal_mux_17;
    wire [8:0] signal_wire_8;
    reg [8:0] configs$1$wrap_top;
    wire [8:0] signal_select_16;
    wire signal_eq_44;
    wire [6:0] signal_const_56;
    wire signal_eq_45;
    wire signal_and_52;
    wire signal_and_53;
    wire [8:0] signal_mux_18;
    wire [8:0] signal_mux_19;
    wire [8:0] signal_wire_9;
    reg [8:0] configs$1$wrap_bottom;
    wire signal_select_17;
    wire signal_eq_46;
    wire [6:0] signal_const_59;
    wire signal_eq_47;
    wire signal_and_54;
    wire signal_and_55;
    wire signal_mux_20;
    wire signal_mux_21;
    wire signal_wire_10;
    reg configs$1$stuff_level;
    wire [4:0] signal_const_60;
    wire [4:0] signal_select_18;
    wire signal_eq_48;
    wire [6:0] signal_const_62;
    wire signal_eq_49;
    wire signal_and_56;
    wire signal_and_57;
    wire [4:0] signal_mux_22;
    wire [4:0] signal_mux_23;
    wire [4:0] signal_wire_11;
    reg [4:0] configs$1$stuff_threshold;
    wire signal_select_19;
    wire signal_eq_50;
    wire [6:0] signal_const_65;
    wire signal_eq_51;
    wire signal_and_58;
    wire signal_and_59;
    wire signal_mux_24;
    wire signal_mux_25;
    wire signal_wire_12;
    reg configs$1$crc_reflect;
    wire signal_eq_52;
    wire [6:0] signal_const_68;
    wire signal_eq_53;
    wire signal_and_60;
    wire signal_and_61;
    wire [15:0] signal_mux_26;
    wire [15:0] signal_mux_27;
    wire [15:0] signal_wire_13;
    reg [15:0] configs$1$crc_init;
    wire signal_eq_54;
    wire [6:0] signal_const_71;
    wire signal_eq_55;
    wire signal_and_62;
    wire signal_and_63;
    wire [15:0] signal_mux_28;
    wire [15:0] signal_mux_29;
    wire [15:0] signal_wire_14;
    reg [15:0] configs$1$crc_poly;
    wire [5:0] signal_const_72;
    wire [5:0] signal_select_20;
    wire signal_eq_56;
    wire [6:0] signal_const_74;
    wire signal_eq_57;
    wire signal_and_64;
    wire signal_and_65;
    wire [5:0] signal_mux_30;
    wire [5:0] signal_mux_31;
    wire [5:0] signal_wire_15;
    reg [5:0] configs$1$crc_width;
    wire [4:0] signal_select_21;
    wire signal_eq_58;
    wire [6:0] signal_const_77;
    wire signal_eq_59;
    wire signal_and_66;
    wire signal_and_67;
    wire [4:0] signal_mux_32;
    wire [4:0] signal_mux_33;
    wire [4:0] signal_wire_16;
    reg [4:0] configs$1$pull_threshold;
    wire signal_select_22;
    wire signal_eq_60;
    wire [6:0] signal_const_80;
    wire signal_eq_61;
    wire signal_and_68;
    wire signal_and_69;
    wire signal_mux_34;
    wire signal_mux_35;
    wire signal_wire_17;
    reg configs$1$autopull;
    wire [4:0] signal_select_23;
    wire signal_eq_62;
    wire [6:0] signal_const_83;
    wire signal_eq_63;
    wire signal_and_70;
    wire signal_and_71;
    wire [4:0] signal_mux_36;
    wire [4:0] signal_mux_37;
    wire [4:0] signal_wire_18;
    reg [4:0] configs$1$push_threshold;
    wire signal_select_24;
    wire signal_eq_64;
    wire [6:0] signal_const_86;
    wire signal_eq_65;
    wire signal_and_72;
    wire signal_and_73;
    wire signal_mux_38;
    wire signal_mux_39;
    wire signal_wire_19;
    reg configs$1$autopush;
    wire signal_select_25;
    wire signal_eq_66;
    wire [6:0] signal_const_89;
    wire signal_eq_67;
    wire signal_and_74;
    wire signal_and_75;
    wire signal_mux_40;
    wire signal_mux_41;
    wire signal_wire_20;
    reg configs$1$out_shift_right;
    wire signal_select_26;
    wire signal_eq_68;
    wire [6:0] signal_const_92;
    wire signal_eq_69;
    wire signal_and_76;
    wire signal_and_77;
    wire signal_mux_42;
    wire signal_mux_43;
    wire signal_wire_21;
    reg configs$1$in_shift_right;
    wire signal_select_27;
    wire signal_eq_70;
    wire [6:0] signal_const_95;
    wire signal_eq_71;
    wire signal_and_78;
    wire signal_and_79;
    wire signal_mux_44;
    wire signal_mux_45;
    wire signal_wire_22;
    reg configs$1$capture_rising;
    wire [4:0] signal_select_28;
    wire signal_eq_72;
    wire [6:0] signal_const_98;
    wire signal_eq_73;
    wire signal_and_80;
    wire signal_and_81;
    wire [4:0] signal_mux_46;
    wire [4:0] signal_mux_47;
    wire [4:0] signal_wire_23;
    reg [4:0] configs$1$capture_pin;
    wire [4:0] signal_select_29;
    wire signal_eq_74;
    wire [6:0] signal_const_101;
    wire signal_eq_75;
    wire signal_and_82;
    wire signal_and_83;
    wire [4:0] signal_mux_48;
    wire [4:0] signal_mux_49;
    wire [4:0] signal_wire_24;
    reg [4:0] configs$1$jmp_pin;
    wire [2:0] signal_const_102;
    wire [2:0] signal_select_30;
    wire signal_eq_76;
    wire [6:0] signal_const_104;
    wire signal_eq_77;
    wire signal_and_84;
    wire signal_and_85;
    wire [2:0] signal_mux_50;
    wire [2:0] signal_mux_51;
    wire [2:0] signal_wire_25;
    reg [2:0] configs$1$set_count;
    wire [4:0] signal_select_31;
    wire signal_eq_78;
    wire [6:0] signal_const_107;
    wire signal_eq_79;
    wire signal_and_86;
    wire signal_and_87;
    wire [4:0] signal_mux_52;
    wire [4:0] signal_mux_53;
    wire [4:0] signal_wire_26;
    reg [4:0] configs$1$set_base;
    wire [4:0] signal_select_32;
    wire signal_eq_80;
    wire [6:0] signal_const_110;
    wire signal_eq_81;
    wire signal_and_88;
    wire signal_and_89;
    wire [4:0] signal_mux_54;
    wire [4:0] signal_mux_55;
    wire [4:0] signal_wire_27;
    reg [4:0] configs$1$out_count;
    wire [4:0] signal_select_33;
    wire signal_eq_82;
    wire [6:0] signal_const_113;
    wire signal_eq_83;
    wire signal_and_90;
    wire signal_and_91;
    wire [4:0] signal_mux_56;
    wire [4:0] signal_mux_57;
    wire [4:0] signal_wire_28;
    reg [4:0] configs$1$out_base;
    wire [4:0] signal_select_34;
    wire signal_eq_84;
    wire [6:0] signal_const_116;
    wire signal_eq_85;
    wire signal_and_92;
    wire signal_and_93;
    wire [4:0] signal_mux_58;
    wire [4:0] signal_mux_59;
    wire [4:0] signal_wire_29;
    reg [4:0] configs$1$in_count;
    wire [4:0] signal_select_35;
    wire signal_eq_86;
    wire [6:0] signal_const_119;
    wire signal_eq_87;
    wire signal_and_94;
    wire signal_and_95;
    wire [4:0] signal_mux_60;
    wire [4:0] signal_mux_61;
    wire [4:0] signal_wire_30;
    reg [4:0] configs$1$in_base;
    wire signal_select_36;
    wire signal_eq_88;
    wire [6:0] signal_const_122;
    wire signal_eq_89;
    wire signal_and_96;
    wire signal_and_97;
    wire signal_mux_62;
    wire signal_mux_63;
    wire signal_wire_31;
    reg configs$1$side_set_pindirs;
    wire [4:0] signal_select_37;
    wire signal_eq_90;
    wire [6:0] signal_const_125;
    wire signal_eq_91;
    wire signal_and_98;
    wire signal_and_99;
    wire [4:0] signal_mux_64;
    wire [4:0] signal_mux_65;
    wire [4:0] signal_wire_32;
    reg [4:0] configs$1$side_set_base;
    wire [1:0] signal_const_126;
    wire [1:0] signal_select_38;
    wire signal_eq_92;
    wire [6:0] signal_const_128;
    wire signal_eq_93;
    wire signal_and_100;
    wire signal_and_101;
    wire [1:0] signal_mux_66;
    wire [1:0] signal_mux_67;
    wire [1:0] signal_wire_33;
    reg [1:0] configs$1$side_set_count;
    wire signal_eq_94;
    wire signal_eq_95;
    wire signal_and_102;
    wire signal_and_103;
    wire signal_eq_96;
    wire signal_eq_97;
    wire signal_eq_98;
    wire signal_eq_99;
    wire signal_eq_100;
    wire signal_eq_101;
    wire signal_eq_102;
    wire signal_eq_103;
    wire signal_eq_104;
    wire signal_eq_105;
    wire signal_eq_106;
    wire signal_eq_107;
    wire signal_eq_108;
    wire signal_eq_109;
    wire signal_eq_110;
    wire signal_eq_111;
    wire signal_eq_112;
    wire signal_eq_113;
    wire signal_eq_114;
    wire signal_eq_115;
    wire signal_eq_116;
    wire signal_eq_117;
    wire signal_eq_118;
    wire signal_eq_119;
    wire signal_eq_120;
    wire signal_eq_121;
    wire signal_eq_122;
    wire signal_eq_123;
    wire signal_eq_124;
    wire signal_eq_125;
    wire signal_eq_126;
    wire signal_eq_127;
    wire signal_eq_128;
    wire signal_eq_129;
    wire signal_eq_130;
    wire signal_or_1;
    wire signal_or_2;
    wire signal_or_3;
    wire signal_or_4;
    wire signal_or_5;
    wire signal_or_6;
    wire signal_or_7;
    wire signal_or_8;
    wire signal_or_9;
    wire signal_or_10;
    wire signal_or_11;
    wire signal_or_12;
    wire signal_or_13;
    wire signal_or_14;
    wire signal_or_15;
    wire signal_or_16;
    wire signal_or_17;
    wire signal_or_18;
    wire signal_or_19;
    wire signal_or_20;
    wire signal_or_21;
    wire signal_or_22;
    wire signal_or_23;
    wire signal_or_24;
    wire signal_or_25;
    wire signal_or_26;
    wire signal_or_27;
    wire signal_or_28;
    wire signal_or_29;
    wire signal_or_30;
    wire signal_or_31;
    wire signal_or_32;
    wire signal_or_33;
    wire writes_config;
    wire signal_and_104;
    wire signal_and_105;
    wire signal_eq_131;
    wire signal_select_39;
    wire signal_eq_132;
    wire signal_and_106;
    wire signal_and_107;
    wire signal_and_108;
    wire signal_eq_133;
    wire signal_select_40;
    wire signal_eq_134;
    wire signal_and_109;
    wire signal_and_110;
    wire signal_and_111;
    wire signal_eq_135;
    wire signal_select_41;
    wire signal_eq_136;
    wire signal_and_112;
    wire signal_and_113;
    wire signal_and_114;
    wire signal_eq_137;
    wire signal_select_42;
    wire signal_eq_138;
    wire signal_and_115;
    wire signal_and_116;
    wire signal_and_117;
    wire signal_eq_139;
    wire signal_eq_140;
    wire signal_and_118;
    wire signal_and_119;
    wire signal_eq_141;
    wire signal_eq_142;
    wire signal_and_120;
    wire signal_and_121;
    wire signal_eq_143;
    wire signal_eq_144;
    wire signal_and_122;
    wire signal_and_123;
    wire signal_eq_145;
    wire signal_eq_146;
    wire signal_and_124;
    wire signal_and_125;
    wire signal_eq_147;
    wire signal_select_43;
    wire signal_eq_148;
    wire signal_and_126;
    wire signal_and_127;
    wire signal_and_128;
    wire signal_select_44;
    wire signal_eq_149;
    wire signal_eq_150;
    wire signal_and_129;
    wire signal_and_130;
    wire signal_mux_68;
    wire signal_mux_69;
    wire signal_wire_34;
    reg configs$0$crc_complement;
    wire signal_eq_151;
    wire signal_eq_152;
    wire signal_and_131;
    wire signal_and_132;
    wire [15:0] signal_mux_70;
    wire [15:0] signal_mux_71;
    wire [15:0] signal_wire_35;
    reg [15:0] configs$0$crc_init_high;
    wire signal_eq_153;
    wire signal_eq_154;
    wire signal_and_133;
    wire signal_and_134;
    wire [15:0] signal_mux_72;
    wire [15:0] signal_mux_73;
    wire [15:0] signal_wire_36;
    reg [15:0] configs$0$crc_poly_high;
    wire signal_select_45;
    wire signal_eq_155;
    wire signal_eq_156;
    wire signal_and_135;
    wire signal_and_136;
    wire signal_mux_74;
    wire signal_mux_75;
    wire signal_wire_37;
    reg configs$0$route;
    wire signal_select_46;
    wire signal_eq_157;
    wire signal_eq_158;
    wire signal_and_137;
    wire signal_and_138;
    wire signal_mux_76;
    wire signal_mux_77;
    wire signal_wire_38;
    reg configs$0$line_code;
    wire signal_select_47;
    wire signal_eq_159;
    wire signal_eq_160;
    wire signal_and_139;
    wire signal_and_140;
    wire signal_mux_78;
    wire signal_mux_79;
    wire signal_wire_39;
    reg configs$0$manchester;
    wire signal_select_48;
    wire signal_eq_161;
    wire signal_eq_162;
    wire signal_and_141;
    wire signal_and_142;
    wire signal_mux_80;
    wire signal_mux_81;
    wire signal_wire_40;
    reg configs$0$autopull_data;
    wire signal_eq_163;
    wire signal_eq_164;
    wire signal_and_143;
    wire signal_and_144;
    wire [15:0] signal_mux_82;
    wire [15:0] signal_mux_83;
    wire [15:0] signal_wire_41;
    reg [15:0] configs$0$period_fraction;
    wire [8:0] signal_select_49;
    wire signal_eq_165;
    wire signal_eq_166;
    wire signal_and_145;
    wire signal_and_146;
    wire [8:0] signal_mux_84;
    wire [8:0] signal_mux_85;
    wire [8:0] signal_wire_42;
    reg [8:0] configs$0$wrap_top;
    wire [8:0] signal_select_50;
    wire signal_eq_167;
    wire signal_eq_168;
    wire signal_and_147;
    wire signal_and_148;
    wire [8:0] signal_mux_86;
    wire [8:0] signal_mux_87;
    wire [8:0] signal_wire_43;
    reg [8:0] configs$0$wrap_bottom;
    wire signal_select_51;
    wire signal_eq_169;
    wire signal_eq_170;
    wire signal_and_149;
    wire signal_and_150;
    wire signal_mux_88;
    wire signal_mux_89;
    wire signal_wire_44;
    reg configs$0$stuff_level;
    wire [4:0] signal_select_52;
    wire signal_eq_171;
    wire signal_eq_172;
    wire signal_and_151;
    wire signal_and_152;
    wire [4:0] signal_mux_90;
    wire [4:0] signal_mux_91;
    wire [4:0] signal_wire_45;
    reg [4:0] configs$0$stuff_threshold;
    wire signal_select_53;
    wire signal_eq_173;
    wire signal_eq_174;
    wire signal_and_153;
    wire signal_and_154;
    wire signal_mux_92;
    wire signal_mux_93;
    wire signal_wire_46;
    reg configs$0$crc_reflect;
    wire signal_eq_175;
    wire signal_eq_176;
    wire signal_and_155;
    wire signal_and_156;
    wire [15:0] signal_mux_94;
    wire [15:0] signal_mux_95;
    wire [15:0] signal_wire_47;
    reg [15:0] configs$0$crc_init;
    wire signal_eq_177;
    wire signal_eq_178;
    wire signal_and_157;
    wire signal_and_158;
    wire [15:0] signal_mux_96;
    wire [15:0] signal_mux_97;
    wire [15:0] signal_wire_48;
    reg [15:0] configs$0$crc_poly;
    wire [5:0] signal_select_54;
    wire signal_eq_179;
    wire signal_eq_180;
    wire signal_and_159;
    wire signal_and_160;
    wire [5:0] signal_mux_98;
    wire [5:0] signal_mux_99;
    wire [5:0] signal_wire_49;
    reg [5:0] configs$0$crc_width;
    wire [4:0] signal_select_55;
    wire signal_eq_181;
    wire signal_eq_182;
    wire signal_and_161;
    wire signal_and_162;
    wire [4:0] signal_mux_100;
    wire [4:0] signal_mux_101;
    wire [4:0] signal_wire_50;
    reg [4:0] configs$0$pull_threshold;
    wire signal_select_56;
    wire signal_eq_183;
    wire signal_eq_184;
    wire signal_and_163;
    wire signal_and_164;
    wire signal_mux_102;
    wire signal_mux_103;
    wire signal_wire_51;
    reg configs$0$autopull;
    wire [4:0] signal_select_57;
    wire signal_eq_185;
    wire signal_eq_186;
    wire signal_and_165;
    wire signal_and_166;
    wire [4:0] signal_mux_104;
    wire [4:0] signal_mux_105;
    wire [4:0] signal_wire_52;
    reg [4:0] configs$0$push_threshold;
    wire signal_select_58;
    wire signal_eq_187;
    wire signal_eq_188;
    wire signal_and_167;
    wire signal_and_168;
    wire signal_mux_106;
    wire signal_mux_107;
    wire signal_wire_53;
    reg configs$0$autopush;
    wire signal_select_59;
    wire signal_eq_189;
    wire signal_eq_190;
    wire signal_and_169;
    wire signal_and_170;
    wire signal_mux_108;
    wire signal_mux_109;
    wire signal_wire_54;
    reg configs$0$out_shift_right;
    wire signal_select_60;
    wire signal_eq_191;
    wire signal_eq_192;
    wire signal_and_171;
    wire signal_and_172;
    wire signal_mux_110;
    wire signal_mux_111;
    wire signal_wire_55;
    reg configs$0$in_shift_right;
    wire signal_select_61;
    wire signal_eq_193;
    wire signal_eq_194;
    wire signal_and_173;
    wire signal_and_174;
    wire signal_mux_112;
    wire signal_mux_113;
    wire signal_wire_56;
    reg configs$0$capture_rising;
    wire [4:0] signal_select_62;
    wire signal_eq_195;
    wire signal_eq_196;
    wire signal_and_175;
    wire signal_and_176;
    wire [4:0] signal_mux_114;
    wire [4:0] signal_mux_115;
    wire [4:0] signal_wire_57;
    reg [4:0] configs$0$capture_pin;
    wire [4:0] signal_select_63;
    wire signal_eq_197;
    wire signal_eq_198;
    wire signal_and_177;
    wire signal_and_178;
    wire [4:0] signal_mux_116;
    wire [4:0] signal_mux_117;
    wire [4:0] signal_wire_58;
    reg [4:0] configs$0$jmp_pin;
    wire [2:0] signal_select_64;
    wire signal_eq_199;
    wire signal_eq_200;
    wire signal_and_179;
    wire signal_and_180;
    wire [2:0] signal_mux_118;
    wire [2:0] signal_mux_119;
    wire [2:0] signal_wire_59;
    reg [2:0] configs$0$set_count;
    wire [4:0] signal_select_65;
    wire signal_eq_201;
    wire signal_eq_202;
    wire signal_and_181;
    wire signal_and_182;
    wire [4:0] signal_mux_120;
    wire [4:0] signal_mux_121;
    wire [4:0] signal_wire_60;
    reg [4:0] configs$0$set_base;
    wire [4:0] signal_select_66;
    wire signal_eq_203;
    wire signal_eq_204;
    wire signal_and_183;
    wire signal_and_184;
    wire [4:0] signal_mux_122;
    wire [4:0] signal_mux_123;
    wire [4:0] signal_wire_61;
    reg [4:0] configs$0$out_count;
    wire [4:0] signal_select_67;
    wire signal_eq_205;
    wire signal_eq_206;
    wire signal_and_185;
    wire signal_and_186;
    wire [4:0] signal_mux_124;
    wire [4:0] signal_mux_125;
    wire [4:0] signal_wire_62;
    reg [4:0] configs$0$out_base;
    wire [4:0] signal_select_68;
    wire signal_eq_207;
    wire signal_eq_208;
    wire signal_and_187;
    wire signal_and_188;
    wire [4:0] signal_mux_126;
    wire [4:0] signal_mux_127;
    wire [4:0] signal_wire_63;
    reg [4:0] configs$0$in_count;
    wire [4:0] signal_select_69;
    wire signal_eq_209;
    wire signal_eq_210;
    wire signal_and_189;
    wire signal_and_190;
    wire [4:0] signal_mux_128;
    wire [4:0] signal_mux_129;
    wire [4:0] signal_wire_64;
    reg [4:0] configs$0$in_base;
    wire signal_select_70;
    wire signal_eq_211;
    wire signal_eq_212;
    wire signal_and_191;
    wire signal_and_192;
    wire signal_mux_130;
    wire signal_mux_131;
    wire signal_wire_65;
    reg configs$0$side_set_pindirs;
    wire [4:0] signal_select_71;
    wire signal_eq_213;
    wire signal_eq_214;
    wire signal_and_193;
    wire signal_and_194;
    wire [4:0] signal_mux_132;
    wire [4:0] signal_mux_133;
    wire [4:0] signal_wire_66;
    reg [4:0] configs$0$side_set_base;
    wire [1:0] signal_select_72;
    wire signal_eq_215;
    wire signal_eq_216;
    wire signal_and_195;
    wire signal_and_196;
    wire [1:0] signal_mux_134;
    wire [1:0] signal_mux_135;
    wire [1:0] signal_wire_67;
    reg [1:0] configs$0$side_set_count;
    wire [7:0] signal_select_73;
    wire [15:0] rx_head;
    wire [15:0] signal_wire_68;
    wire [7:0] signal_select_74;
    wire [7:0] signal_const_289;
    wire [15:0] signal_cat;
    wire [23:0] signal_wire_69;
    wire [15:0] signal_select_75;
    wire [7:0] signal_select_76;
    wire [15:0] signal_cat_1;
    wire [23:0] signal_wire_70;
    wire [15:0] signal_select_77;
    wire [8:0] signal_wire_71;
    wire [15:0] signal_cat_2;
    wire signal_wire_72;
    wire signal_wire_73;
    wire signal_wire_74;
    wire signal_wire_75;
    wire signal_wire_76;
    wire [3:0] signal_wire_77;
    wire [3:0] signal_wire_78;
    wire signal_wire_79;
    wire [15:0] signal_cat_3;
    reg [15:0] signal_cases;
    wire [15:0] signal_wire_80;
    wire [7:0] signal_select_78;
    wire [15:0] signal_cat_4;
    wire [23:0] signal_wire_81;
    wire [15:0] signal_select_79;
    wire [7:0] signal_select_80;
    wire [15:0] signal_cat_5;
    wire [23:0] signal_wire_82;
    wire [15:0] signal_select_81;
    wire [8:0] signal_wire_83;
    wire [15:0] signal_cat_6;
    wire signal_wire_84;
    wire signal_wire_85;
    wire signal_wire_86;
    wire signal_wire_87;
    wire signal_wire_88;
    wire signal_wire_89;
    wire [3:0] signal_wire_90;
    wire [3:0] signal_wire_91;
    wire signal_wire_92;
    wire signal_wire_93;
    wire [15:0] signal_cat_7;
    reg [15:0] signal_cases_1;
    wire [15:0] signal_mux_136;
    wire [14:0] signal_const_309;
    wire [15:0] signal_cat_8;
    wire [3:0] signal_select_82;
    wire [11:0] signal_const_311;
    wire [15:0] stamp_pins_hi;
    wire [19:0] signal_wire_94;
    wire [15:0] signal_select_83;
    wire [7:0] signal_select_84;
    wire [2:0] signal_wire_95;
    wire [3:0] signal_const_314;
    wire signal_wire_96;
    wire [15:0] signal_cat_9;
    wire [23:0] signal_wire_97;
    wire [15:0] signal_select_85;
    wire [3:0] signal_select_86;
    wire signal_select_87;
    wire signal_mux_137;
    wire signal_mux_138;
    wire signal_wire_98;
    reg stamp_engine;
    wire [4:0] signal_cat_10;
    wire [10:0] signal_const_318;
    wire [15:0] signal_cat_11;
    wire [19:0] signal_const_320;
    wire [15:0] signal_select_88;
    wire [3:0] signal_select_89;
    wire [19:0] signal_cat_12;
    wire [3:0] signal_select_90;
    wire [19:0] signal_cat_13;
    wire signal_eq_217;
    wire [19:0] signal_mux_139;
    wire signal_eq_218;
    wire [19:0] signal_mux_140;
    wire [19:0] signal_mux_141;
    wire [19:0] signal_wire_99;
    reg [19:0] stamp_mask;
    wire [15:0] signal_select_91;
    wire signal_wire_100;
    wire signal_wire_101;
    wire signal_wire_102;
    wire [3:0] signal_cat_14;
    wire [15:0] signal_cat_15;
    wire [9:0] signal_wire_103;
    wire [9:0] signal_wire_104;
    wire [9:0] signal_mux_142;
    wire signal_wire_105;
    wire signal_wire_106;
    wire signal_mux_143;
    wire signal_wire_107;
    wire signal_wire_108;
    wire signal_mux_144;
    wire signal_wire_109;
    wire signal_wire_110;
    wire signal_mux_145;
    wire signal_wire_111;
    wire signal_wire_112;
    wire signal_mux_146;
    wire signal_wire_113;
    wire signal_wire_114;
    wire signal_mux_147;
    wire signal_wire_115;
    wire signal_wire_116;
    wire signal_mux_148;
    wire [15:0] signal_cat_16;
    wire [8:0] signal_select_92;
    wire [6:0] signal_const_328;
    wire signal_eq_219;
    wire [8:0] signal_mux_149;
    wire [8:0] signal_mux_150;
    wire [8:0] signal_wire_117;
    reg [8:0] frame_base;
    wire [15:0] signal_cat_17;
    wire signal_select_93;
    wire signal_mux_151;
    wire signal_mux_152;
    wire signal_wire_118;
    reg frame_fifty;
    wire [4:0] signal_select_94;
    wire [4:0] signal_mux_153;
    wire [4:0] signal_mux_154;
    wire [4:0] signal_wire_119;
    reg [4:0] frame_pin_0;
    wire signal_select_95;
    wire signal_mux_155;
    wire signal_mux_156;
    wire signal_wire_120;
    reg frame_usb_0;
    wire signal_select_96;
    wire signal_eq_220;
    wire signal_mux_157;
    wire signal_mux_158;
    wire signal_wire_121;
    reg frame_owner_0;
    wire [8:0] signal_cat_18;
    wire [15:0] signal_cat_19;
    wire [4:0] signal_const_339;
    wire [4:0] signal_add;
    wire [4:0] signal_select_97;
    wire [6:0] signal_const_340;
    wire signal_eq_221;
    wire [4:0] signal_mux_159;
    wire signal_eq_222;
    wire [4:0] signal_mux_160;
    wire [4:0] signal_mux_161;
    wire [4:0] signal_wire_122;
    reg [4:0] line_addr;
    wire [15:0] signal_cat_20;
    wire [4:0] signal_wire_123;
    wire [4:0] signal_wire_124;
    wire [4:0] signal_mux_162;
    wire [15:0] signal_cat_21;
    wire [9:0] signal_wire_125;
    wire [9:0] signal_wire_126;
    wire [9:0] signal_mux_163;
    wire [15:0] signal_cat_22;
    wire signal_wire_127;
    wire signal_wire_128;
    wire signal_mux_164;
    wire signal_wire_129;
    wire signal_wire_130;
    wire signal_mux_165;
    wire signal_wire_131;
    wire signal_wire_132;
    wire signal_mux_166;
    wire signal_wire_133;
    wire signal_wire_134;
    wire signal_select_98;
    wire [6:0] signal_const_349;
    wire signal_eq_223;
    wire signal_mux_167;
    wire signal_mux_168;
    wire signal_wire_135;
    reg select;
    wire signal_mux_169;
    wire [3:0] check_status;
    wire [15:0] signal_cat_23;
    wire [2:0] signal_select_99;
    wire [6:0] signal_const_353;
    wire signal_eq_224;
    wire [2:0] signal_mux_170;
    wire [2:0] signal_mux_171;
    wire [2:0] signal_wire_136;
    reg [2:0] check_flags;
    wire [12:0] signal_const_354;
    wire [15:0] signal_cat_24;
    wire [6:0] signal_const_357;
    wire signal_eq_225;
    wire [15:0] signal_mux_172;
    wire [15:0] signal_mux_173;
    wire [15:0] signal_wire_137;
    reg [15:0] check_loaded;
    wire [8:0] signal_select_100;
    wire [6:0] signal_const_360;
    wire signal_eq_226;
    wire [8:0] signal_mux_174;
    wire [8:0] signal_mux_175;
    wire [8:0] signal_wire_138;
    reg [8:0] check_base;
    wire [15:0] signal_cat_25;
    wire [8:0] signal_const_364;
    wire [8:0] signal_add_1;
    wire [8:0] signal_select_101;
    wire [6:0] signal_const_365;
    wire signal_eq_227;
    wire [8:0] signal_mux_176;
    wire signal_eq_228;
    wire [8:0] signal_mux_177;
    wire [8:0] signal_mux_178;
    wire [8:0] signal_wire_139;
    reg [8:0] data_addr;
    wire [15:0] signal_cat_26;
    wire [8:0] signal_add_2;
    reg [7:0] signal_cases_2;
    wire [7:0] signal_mux_179;
    wire [7:0] signal_wire_140;
    reg [7:0] high;
    wire [15:0] value;
    wire [8:0] signal_select_102;
    wire [6:0] signal_const_372;
    wire signal_eq_229;
    wire [8:0] signal_mux_180;
    wire signal_eq_230;
    wire [8:0] signal_mux_181;
    wire signal_mux_182;
    reg signal_cases_3;
    wire signal_mux_183;
    wire write;
    wire [8:0] signal_mux_184;
    wire [8:0] signal_wire_141;
    reg [8:0] program_addr;
    wire [15:0] signal_cat_27;
    wire [7:0] spi_rx_byte;
    wire [6:0] signal_select_103;
    wire signal_eq_231;
    wire [6:0] read_addr;
    reg [15:0] read_value;
    reg [15:0] signal_cases_4;
    wire [15:0] signal_mux_185;
    wire vdd;
    wire is_write;
    wire signal_mux_186;
    reg signal_cases_5;
    wire gnd;
    wire signal_mux_187;
    wire read_done;
    wire [15:0] signal_mux_188;
    wire [15:0] signal_wire_142;
    reg [15:0] word;
    wire signal_eq_232;
    wire [15:0] signal_mux_189;
    wire [7:0] signal_select_104;
    reg [7:0] signal_cases_6;
    wire [7:0] signal_mux_190;
    wire [7:0] signal_wire_143;
    reg [7:0] cmd;
    wire [6:0] addr;
    wire signal_eq_233;
    wire [15:0] tx_word;
    wire [7:0] signal_select_105;
    wire [1:0] signal_const_380;
    reg [1:0] signal_cases_7;
    wire signal_select_106;
    wire [1:0] signal_mux_191;
    wire signal_select_107;
    wire [1:0] signal_mux_192;
    wire [1:0] signal_wire_144;
    (* fsm_encoding="one_hot" *)
    reg [1:0] sm;
    wire [1:0] signal_const_382;
    wire signal_eq_234;
    wire [7:0] signal_mux_193;
    wire signal_wire_145;
    wire signal_wire_146;
    wire signal_wire_147;
    wire signal_wire_148;
    wire signal_wire_149;
    wire [11:0] signal_inst;
    wire signal_select_108;
    assign signal_const = 7'b1010001;
    assign signal_eq = addr == signal_const;
    assign signal_and = read_done & signal_eq;
    assign signal_const_1 = 7'b1001101;
    assign signal_eq_1 = addr == signal_const_1;
    assign signal_and_1 = write & signal_eq_1;
    assign signal_const_2 = 7'b1001100;
    assign signal_eq_2 = addr == signal_const_2;
    assign signal_and_2 = write & signal_eq_2;
    assign signal_or = signal_and_2 | signal_and_1;
    assign signal_const_3 = 1'b0;
    assign signal_select = value[0:0];
    assign signal_const_4 = 7'b1001000;
    assign signal_eq_3 = addr == signal_const_4;
    assign signal_and_3 = write & signal_eq_3;
    assign signal_and_4 = signal_and_3 & signal_select;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            signal_reg <= signal_const_3;
        else
            signal_reg <= signal_and_4;
    end
    assign signal_select_1 = value[5:5];
    assign signal_const_5 = 7'b0000000;
    assign signal_eq_4 = addr == signal_const_5;
    assign signal_and_5 = write & signal_eq_4;
    assign signal_and_6 = signal_and_5 & signal_select_1;
    assign signal_select_2 = check_flags[1:1];
    assign signal_select_3 = check_flags[2:2];
    assign signal_select_4 = check_flags[0:0];
    assign signal_const_6 = 1'b1;
    assign signal_eq_5 = select == signal_const_6;
    assign signal_const_7 = 7'b1000111;
    assign signal_eq_6 = addr == signal_const_7;
    assign signal_and_7 = write & signal_eq_6;
    assign signal_and_8 = signal_and_7 & signal_eq_5;
    assign signal_eq_7 = select == signal_const_6;
    assign signal_and_9 = writes_config & signal_eq_7;
    assign signal_and_10 = signal_and_9 & signal_wire_72;
    assign signal_eq_8 = select == signal_const_6;
    assign signal_select_5 = value[4:4];
    assign signal_eq_9 = addr == signal_const_5;
    assign signal_and_11 = write & signal_eq_9;
    assign signal_and_12 = signal_and_11 & signal_select_5;
    assign signal_and_13 = signal_and_12 & signal_eq_8;
    assign signal_eq_10 = select == signal_const_6;
    assign signal_select_6 = value[3:3];
    assign signal_eq_11 = addr == signal_const_5;
    assign signal_and_14 = write & signal_eq_11;
    assign signal_and_15 = signal_and_14 & signal_select_6;
    assign signal_and_16 = signal_and_15 & signal_eq_10;
    assign signal_eq_12 = select == signal_const_6;
    assign signal_select_7 = value[2:2];
    assign signal_eq_13 = addr == signal_const_5;
    assign signal_and_17 = write & signal_eq_13;
    assign signal_and_18 = signal_and_17 & signal_select_7;
    assign signal_and_19 = signal_and_18 & signal_eq_12;
    assign signal_eq_14 = select == signal_const_6;
    assign signal_select_8 = value[1:1];
    assign signal_eq_15 = addr == signal_const_5;
    assign signal_and_20 = write & signal_eq_15;
    assign signal_and_21 = signal_and_20 & signal_select_8;
    assign signal_and_22 = signal_and_21 & signal_eq_14;
    assign signal_eq_16 = select == signal_const_6;
    assign signal_const_18 = 7'b0001000;
    assign signal_eq_17 = addr == signal_const_18;
    assign signal_and_23 = read_done & signal_eq_17;
    assign signal_and_24 = signal_and_23 & signal_eq_16;
    assign signal_eq_18 = select == signal_const_6;
    assign signal_const_20 = 7'b0000111;
    assign signal_eq_19 = addr == signal_const_20;
    assign signal_and_25 = write & signal_eq_19;
    assign signal_and_26 = signal_and_25 & signal_eq_18;
    assign signal_eq_20 = select == signal_const_6;
    assign signal_const_22 = 7'b0001101;
    assign signal_eq_21 = addr == signal_const_22;
    assign signal_and_27 = write & signal_eq_21;
    assign signal_and_28 = signal_and_27 & signal_eq_20;
    assign signal_eq_22 = select == signal_const_6;
    assign signal_const_24 = 7'b0001010;
    assign signal_eq_23 = addr == signal_const_24;
    assign signal_and_29 = write & signal_eq_23;
    assign signal_and_30 = signal_and_29 & signal_eq_22;
    assign signal_eq_24 = select == signal_const_6;
    assign signal_select_9 = value[0:0];
    assign signal_eq_25 = addr == signal_const_5;
    assign signal_and_31 = write & signal_eq_25;
    assign signal_and_32 = signal_and_31 & signal_select_9;
    assign signal_and_33 = signal_and_32 & signal_eq_24;
    assign signal_select_10 = value[0:0];
    assign signal_eq_26 = select == signal_const_6;
    assign signal_const_29 = 7'b0110011;
    assign signal_eq_27 = addr == signal_const_29;
    assign signal_and_34 = signal_eq_27 & signal_eq_26;
    assign signal_and_35 = signal_and_34 & signal_wire_72;
    assign signal_mux = signal_and_35 ? signal_select_10 : configs$1$crc_complement;
    assign signal_mux_1 = write ? signal_mux : configs$1$crc_complement;
    assign signal_wire = signal_mux_1;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$crc_complement <= signal_const_3;
        else
            configs$1$crc_complement <= signal_wire;
    end
    assign signal_const_30 = 16'b0000000000000000;
    assign signal_eq_28 = select == signal_const_6;
    assign signal_const_32 = 7'b0110010;
    assign signal_eq_29 = addr == signal_const_32;
    assign signal_and_36 = signal_eq_29 & signal_eq_28;
    assign signal_and_37 = signal_and_36 & signal_wire_72;
    assign signal_mux_2 = signal_and_37 ? value : configs$1$crc_init_high;
    assign signal_mux_3 = write ? signal_mux_2 : configs$1$crc_init_high;
    assign signal_wire_1 = signal_mux_3;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$crc_init_high <= signal_const_30;
        else
            configs$1$crc_init_high <= signal_wire_1;
    end
    assign signal_eq_30 = select == signal_const_6;
    assign signal_const_35 = 7'b0110001;
    assign signal_eq_31 = addr == signal_const_35;
    assign signal_and_38 = signal_eq_31 & signal_eq_30;
    assign signal_and_39 = signal_and_38 & signal_wire_72;
    assign signal_mux_4 = signal_and_39 ? value : configs$1$crc_poly_high;
    assign signal_mux_5 = write ? signal_mux_4 : configs$1$crc_poly_high;
    assign signal_wire_2 = signal_mux_5;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$crc_poly_high <= signal_const_30;
        else
            configs$1$crc_poly_high <= signal_wire_2;
    end
    assign signal_select_11 = value[0:0];
    assign signal_eq_32 = select == signal_const_6;
    assign signal_const_38 = 7'b0110000;
    assign signal_eq_33 = addr == signal_const_38;
    assign signal_and_40 = signal_eq_33 & signal_eq_32;
    assign signal_and_41 = signal_and_40 & signal_wire_72;
    assign signal_mux_6 = signal_and_41 ? signal_select_11 : configs$1$route;
    assign signal_mux_7 = write ? signal_mux_6 : configs$1$route;
    assign signal_wire_3 = signal_mux_7;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$route <= signal_const_3;
        else
            configs$1$route <= signal_wire_3;
    end
    assign signal_select_12 = value[0:0];
    assign signal_eq_34 = select == signal_const_6;
    assign signal_const_41 = 7'b0101111;
    assign signal_eq_35 = addr == signal_const_41;
    assign signal_and_42 = signal_eq_35 & signal_eq_34;
    assign signal_and_43 = signal_and_42 & signal_wire_72;
    assign signal_mux_8 = signal_and_43 ? signal_select_12 : configs$1$line_code;
    assign signal_mux_9 = write ? signal_mux_8 : configs$1$line_code;
    assign signal_wire_4 = signal_mux_9;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$line_code <= signal_const_3;
        else
            configs$1$line_code <= signal_wire_4;
    end
    assign signal_select_13 = value[0:0];
    assign signal_eq_36 = select == signal_const_6;
    assign signal_const_44 = 7'b0101110;
    assign signal_eq_37 = addr == signal_const_44;
    assign signal_and_44 = signal_eq_37 & signal_eq_36;
    assign signal_and_45 = signal_and_44 & signal_wire_72;
    assign signal_mux_10 = signal_and_45 ? signal_select_13 : configs$1$manchester;
    assign signal_mux_11 = write ? signal_mux_10 : configs$1$manchester;
    assign signal_wire_5 = signal_mux_11;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$manchester <= signal_const_3;
        else
            configs$1$manchester <= signal_wire_5;
    end
    assign signal_select_14 = value[0:0];
    assign signal_eq_38 = select == signal_const_6;
    assign signal_const_47 = 7'b0101101;
    assign signal_eq_39 = addr == signal_const_47;
    assign signal_and_46 = signal_eq_39 & signal_eq_38;
    assign signal_and_47 = signal_and_46 & signal_wire_72;
    assign signal_mux_12 = signal_and_47 ? signal_select_14 : configs$1$autopull_data;
    assign signal_mux_13 = write ? signal_mux_12 : configs$1$autopull_data;
    assign signal_wire_6 = signal_mux_13;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$autopull_data <= signal_const_3;
        else
            configs$1$autopull_data <= signal_wire_6;
    end
    assign signal_eq_40 = select == signal_const_6;
    assign signal_const_50 = 7'b0101010;
    assign signal_eq_41 = addr == signal_const_50;
    assign signal_and_48 = signal_eq_41 & signal_eq_40;
    assign signal_and_49 = signal_and_48 & signal_wire_72;
    assign signal_mux_14 = signal_and_49 ? value : configs$1$period_fraction;
    assign signal_mux_15 = write ? signal_mux_14 : configs$1$period_fraction;
    assign signal_wire_7 = signal_mux_15;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$period_fraction <= signal_const_30;
        else
            configs$1$period_fraction <= signal_wire_7;
    end
    assign signal_const_51 = 9'b000000000;
    assign signal_select_15 = value[8:0];
    assign signal_eq_42 = select == signal_const_6;
    assign signal_const_53 = 7'b0101001;
    assign signal_eq_43 = addr == signal_const_53;
    assign signal_and_50 = signal_eq_43 & signal_eq_42;
    assign signal_and_51 = signal_and_50 & signal_wire_72;
    assign signal_mux_16 = signal_and_51 ? signal_select_15 : configs$1$wrap_top;
    assign signal_mux_17 = write ? signal_mux_16 : configs$1$wrap_top;
    assign signal_wire_8 = signal_mux_17;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$wrap_top <= signal_const_51;
        else
            configs$1$wrap_top <= signal_wire_8;
    end
    assign signal_select_16 = value[8:0];
    assign signal_eq_44 = select == signal_const_6;
    assign signal_const_56 = 7'b0101000;
    assign signal_eq_45 = addr == signal_const_56;
    assign signal_and_52 = signal_eq_45 & signal_eq_44;
    assign signal_and_53 = signal_and_52 & signal_wire_72;
    assign signal_mux_18 = signal_and_53 ? signal_select_16 : configs$1$wrap_bottom;
    assign signal_mux_19 = write ? signal_mux_18 : configs$1$wrap_bottom;
    assign signal_wire_9 = signal_mux_19;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$wrap_bottom <= signal_const_51;
        else
            configs$1$wrap_bottom <= signal_wire_9;
    end
    assign signal_select_17 = value[0:0];
    assign signal_eq_46 = select == signal_const_6;
    assign signal_const_59 = 7'b0100111;
    assign signal_eq_47 = addr == signal_const_59;
    assign signal_and_54 = signal_eq_47 & signal_eq_46;
    assign signal_and_55 = signal_and_54 & signal_wire_72;
    assign signal_mux_20 = signal_and_55 ? signal_select_17 : configs$1$stuff_level;
    assign signal_mux_21 = write ? signal_mux_20 : configs$1$stuff_level;
    assign signal_wire_10 = signal_mux_21;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$stuff_level <= signal_const_3;
        else
            configs$1$stuff_level <= signal_wire_10;
    end
    assign signal_const_60 = 5'b00000;
    assign signal_select_18 = value[4:0];
    assign signal_eq_48 = select == signal_const_6;
    assign signal_const_62 = 7'b0100110;
    assign signal_eq_49 = addr == signal_const_62;
    assign signal_and_56 = signal_eq_49 & signal_eq_48;
    assign signal_and_57 = signal_and_56 & signal_wire_72;
    assign signal_mux_22 = signal_and_57 ? signal_select_18 : configs$1$stuff_threshold;
    assign signal_mux_23 = write ? signal_mux_22 : configs$1$stuff_threshold;
    assign signal_wire_11 = signal_mux_23;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$stuff_threshold <= signal_const_60;
        else
            configs$1$stuff_threshold <= signal_wire_11;
    end
    assign signal_select_19 = value[0:0];
    assign signal_eq_50 = select == signal_const_6;
    assign signal_const_65 = 7'b0100101;
    assign signal_eq_51 = addr == signal_const_65;
    assign signal_and_58 = signal_eq_51 & signal_eq_50;
    assign signal_and_59 = signal_and_58 & signal_wire_72;
    assign signal_mux_24 = signal_and_59 ? signal_select_19 : configs$1$crc_reflect;
    assign signal_mux_25 = write ? signal_mux_24 : configs$1$crc_reflect;
    assign signal_wire_12 = signal_mux_25;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$crc_reflect <= signal_const_3;
        else
            configs$1$crc_reflect <= signal_wire_12;
    end
    assign signal_eq_52 = select == signal_const_6;
    assign signal_const_68 = 7'b0100100;
    assign signal_eq_53 = addr == signal_const_68;
    assign signal_and_60 = signal_eq_53 & signal_eq_52;
    assign signal_and_61 = signal_and_60 & signal_wire_72;
    assign signal_mux_26 = signal_and_61 ? value : configs$1$crc_init;
    assign signal_mux_27 = write ? signal_mux_26 : configs$1$crc_init;
    assign signal_wire_13 = signal_mux_27;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$crc_init <= signal_const_30;
        else
            configs$1$crc_init <= signal_wire_13;
    end
    assign signal_eq_54 = select == signal_const_6;
    assign signal_const_71 = 7'b0100011;
    assign signal_eq_55 = addr == signal_const_71;
    assign signal_and_62 = signal_eq_55 & signal_eq_54;
    assign signal_and_63 = signal_and_62 & signal_wire_72;
    assign signal_mux_28 = signal_and_63 ? value : configs$1$crc_poly;
    assign signal_mux_29 = write ? signal_mux_28 : configs$1$crc_poly;
    assign signal_wire_14 = signal_mux_29;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$crc_poly <= signal_const_30;
        else
            configs$1$crc_poly <= signal_wire_14;
    end
    assign signal_const_72 = 6'b000000;
    assign signal_select_20 = value[5:0];
    assign signal_eq_56 = select == signal_const_6;
    assign signal_const_74 = 7'b0100010;
    assign signal_eq_57 = addr == signal_const_74;
    assign signal_and_64 = signal_eq_57 & signal_eq_56;
    assign signal_and_65 = signal_and_64 & signal_wire_72;
    assign signal_mux_30 = signal_and_65 ? signal_select_20 : configs$1$crc_width;
    assign signal_mux_31 = write ? signal_mux_30 : configs$1$crc_width;
    assign signal_wire_15 = signal_mux_31;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$crc_width <= signal_const_72;
        else
            configs$1$crc_width <= signal_wire_15;
    end
    assign signal_select_21 = value[4:0];
    assign signal_eq_58 = select == signal_const_6;
    assign signal_const_77 = 7'b0100001;
    assign signal_eq_59 = addr == signal_const_77;
    assign signal_and_66 = signal_eq_59 & signal_eq_58;
    assign signal_and_67 = signal_and_66 & signal_wire_72;
    assign signal_mux_32 = signal_and_67 ? signal_select_21 : configs$1$pull_threshold;
    assign signal_mux_33 = write ? signal_mux_32 : configs$1$pull_threshold;
    assign signal_wire_16 = signal_mux_33;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$pull_threshold <= signal_const_60;
        else
            configs$1$pull_threshold <= signal_wire_16;
    end
    assign signal_select_22 = value[0:0];
    assign signal_eq_60 = select == signal_const_6;
    assign signal_const_80 = 7'b0100000;
    assign signal_eq_61 = addr == signal_const_80;
    assign signal_and_68 = signal_eq_61 & signal_eq_60;
    assign signal_and_69 = signal_and_68 & signal_wire_72;
    assign signal_mux_34 = signal_and_69 ? signal_select_22 : configs$1$autopull;
    assign signal_mux_35 = write ? signal_mux_34 : configs$1$autopull;
    assign signal_wire_17 = signal_mux_35;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$autopull <= signal_const_3;
        else
            configs$1$autopull <= signal_wire_17;
    end
    assign signal_select_23 = value[4:0];
    assign signal_eq_62 = select == signal_const_6;
    assign signal_const_83 = 7'b0011111;
    assign signal_eq_63 = addr == signal_const_83;
    assign signal_and_70 = signal_eq_63 & signal_eq_62;
    assign signal_and_71 = signal_and_70 & signal_wire_72;
    assign signal_mux_36 = signal_and_71 ? signal_select_23 : configs$1$push_threshold;
    assign signal_mux_37 = write ? signal_mux_36 : configs$1$push_threshold;
    assign signal_wire_18 = signal_mux_37;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$push_threshold <= signal_const_60;
        else
            configs$1$push_threshold <= signal_wire_18;
    end
    assign signal_select_24 = value[0:0];
    assign signal_eq_64 = select == signal_const_6;
    assign signal_const_86 = 7'b0011110;
    assign signal_eq_65 = addr == signal_const_86;
    assign signal_and_72 = signal_eq_65 & signal_eq_64;
    assign signal_and_73 = signal_and_72 & signal_wire_72;
    assign signal_mux_38 = signal_and_73 ? signal_select_24 : configs$1$autopush;
    assign signal_mux_39 = write ? signal_mux_38 : configs$1$autopush;
    assign signal_wire_19 = signal_mux_39;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$autopush <= signal_const_3;
        else
            configs$1$autopush <= signal_wire_19;
    end
    assign signal_select_25 = value[0:0];
    assign signal_eq_66 = select == signal_const_6;
    assign signal_const_89 = 7'b0011101;
    assign signal_eq_67 = addr == signal_const_89;
    assign signal_and_74 = signal_eq_67 & signal_eq_66;
    assign signal_and_75 = signal_and_74 & signal_wire_72;
    assign signal_mux_40 = signal_and_75 ? signal_select_25 : configs$1$out_shift_right;
    assign signal_mux_41 = write ? signal_mux_40 : configs$1$out_shift_right;
    assign signal_wire_20 = signal_mux_41;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$out_shift_right <= signal_const_3;
        else
            configs$1$out_shift_right <= signal_wire_20;
    end
    assign signal_select_26 = value[0:0];
    assign signal_eq_68 = select == signal_const_6;
    assign signal_const_92 = 7'b0011100;
    assign signal_eq_69 = addr == signal_const_92;
    assign signal_and_76 = signal_eq_69 & signal_eq_68;
    assign signal_and_77 = signal_and_76 & signal_wire_72;
    assign signal_mux_42 = signal_and_77 ? signal_select_26 : configs$1$in_shift_right;
    assign signal_mux_43 = write ? signal_mux_42 : configs$1$in_shift_right;
    assign signal_wire_21 = signal_mux_43;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$in_shift_right <= signal_const_3;
        else
            configs$1$in_shift_right <= signal_wire_21;
    end
    assign signal_select_27 = value[0:0];
    assign signal_eq_70 = select == signal_const_6;
    assign signal_const_95 = 7'b0011011;
    assign signal_eq_71 = addr == signal_const_95;
    assign signal_and_78 = signal_eq_71 & signal_eq_70;
    assign signal_and_79 = signal_and_78 & signal_wire_72;
    assign signal_mux_44 = signal_and_79 ? signal_select_27 : configs$1$capture_rising;
    assign signal_mux_45 = write ? signal_mux_44 : configs$1$capture_rising;
    assign signal_wire_22 = signal_mux_45;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$capture_rising <= signal_const_3;
        else
            configs$1$capture_rising <= signal_wire_22;
    end
    assign signal_select_28 = value[4:0];
    assign signal_eq_72 = select == signal_const_6;
    assign signal_const_98 = 7'b0011010;
    assign signal_eq_73 = addr == signal_const_98;
    assign signal_and_80 = signal_eq_73 & signal_eq_72;
    assign signal_and_81 = signal_and_80 & signal_wire_72;
    assign signal_mux_46 = signal_and_81 ? signal_select_28 : configs$1$capture_pin;
    assign signal_mux_47 = write ? signal_mux_46 : configs$1$capture_pin;
    assign signal_wire_23 = signal_mux_47;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$capture_pin <= signal_const_60;
        else
            configs$1$capture_pin <= signal_wire_23;
    end
    assign signal_select_29 = value[4:0];
    assign signal_eq_74 = select == signal_const_6;
    assign signal_const_101 = 7'b0011001;
    assign signal_eq_75 = addr == signal_const_101;
    assign signal_and_82 = signal_eq_75 & signal_eq_74;
    assign signal_and_83 = signal_and_82 & signal_wire_72;
    assign signal_mux_48 = signal_and_83 ? signal_select_29 : configs$1$jmp_pin;
    assign signal_mux_49 = write ? signal_mux_48 : configs$1$jmp_pin;
    assign signal_wire_24 = signal_mux_49;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$jmp_pin <= signal_const_60;
        else
            configs$1$jmp_pin <= signal_wire_24;
    end
    assign signal_const_102 = 3'b000;
    assign signal_select_30 = value[2:0];
    assign signal_eq_76 = select == signal_const_6;
    assign signal_const_104 = 7'b0011000;
    assign signal_eq_77 = addr == signal_const_104;
    assign signal_and_84 = signal_eq_77 & signal_eq_76;
    assign signal_and_85 = signal_and_84 & signal_wire_72;
    assign signal_mux_50 = signal_and_85 ? signal_select_30 : configs$1$set_count;
    assign signal_mux_51 = write ? signal_mux_50 : configs$1$set_count;
    assign signal_wire_25 = signal_mux_51;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$set_count <= signal_const_102;
        else
            configs$1$set_count <= signal_wire_25;
    end
    assign signal_select_31 = value[4:0];
    assign signal_eq_78 = select == signal_const_6;
    assign signal_const_107 = 7'b0010111;
    assign signal_eq_79 = addr == signal_const_107;
    assign signal_and_86 = signal_eq_79 & signal_eq_78;
    assign signal_and_87 = signal_and_86 & signal_wire_72;
    assign signal_mux_52 = signal_and_87 ? signal_select_31 : configs$1$set_base;
    assign signal_mux_53 = write ? signal_mux_52 : configs$1$set_base;
    assign signal_wire_26 = signal_mux_53;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$set_base <= signal_const_60;
        else
            configs$1$set_base <= signal_wire_26;
    end
    assign signal_select_32 = value[4:0];
    assign signal_eq_80 = select == signal_const_6;
    assign signal_const_110 = 7'b0010110;
    assign signal_eq_81 = addr == signal_const_110;
    assign signal_and_88 = signal_eq_81 & signal_eq_80;
    assign signal_and_89 = signal_and_88 & signal_wire_72;
    assign signal_mux_54 = signal_and_89 ? signal_select_32 : configs$1$out_count;
    assign signal_mux_55 = write ? signal_mux_54 : configs$1$out_count;
    assign signal_wire_27 = signal_mux_55;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$out_count <= signal_const_60;
        else
            configs$1$out_count <= signal_wire_27;
    end
    assign signal_select_33 = value[4:0];
    assign signal_eq_82 = select == signal_const_6;
    assign signal_const_113 = 7'b0010101;
    assign signal_eq_83 = addr == signal_const_113;
    assign signal_and_90 = signal_eq_83 & signal_eq_82;
    assign signal_and_91 = signal_and_90 & signal_wire_72;
    assign signal_mux_56 = signal_and_91 ? signal_select_33 : configs$1$out_base;
    assign signal_mux_57 = write ? signal_mux_56 : configs$1$out_base;
    assign signal_wire_28 = signal_mux_57;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$out_base <= signal_const_60;
        else
            configs$1$out_base <= signal_wire_28;
    end
    assign signal_select_34 = value[4:0];
    assign signal_eq_84 = select == signal_const_6;
    assign signal_const_116 = 7'b0010100;
    assign signal_eq_85 = addr == signal_const_116;
    assign signal_and_92 = signal_eq_85 & signal_eq_84;
    assign signal_and_93 = signal_and_92 & signal_wire_72;
    assign signal_mux_58 = signal_and_93 ? signal_select_34 : configs$1$in_count;
    assign signal_mux_59 = write ? signal_mux_58 : configs$1$in_count;
    assign signal_wire_29 = signal_mux_59;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$in_count <= signal_const_60;
        else
            configs$1$in_count <= signal_wire_29;
    end
    assign signal_select_35 = value[4:0];
    assign signal_eq_86 = select == signal_const_6;
    assign signal_const_119 = 7'b0010011;
    assign signal_eq_87 = addr == signal_const_119;
    assign signal_and_94 = signal_eq_87 & signal_eq_86;
    assign signal_and_95 = signal_and_94 & signal_wire_72;
    assign signal_mux_60 = signal_and_95 ? signal_select_35 : configs$1$in_base;
    assign signal_mux_61 = write ? signal_mux_60 : configs$1$in_base;
    assign signal_wire_30 = signal_mux_61;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$in_base <= signal_const_60;
        else
            configs$1$in_base <= signal_wire_30;
    end
    assign signal_select_36 = value[0:0];
    assign signal_eq_88 = select == signal_const_6;
    assign signal_const_122 = 7'b0010010;
    assign signal_eq_89 = addr == signal_const_122;
    assign signal_and_96 = signal_eq_89 & signal_eq_88;
    assign signal_and_97 = signal_and_96 & signal_wire_72;
    assign signal_mux_62 = signal_and_97 ? signal_select_36 : configs$1$side_set_pindirs;
    assign signal_mux_63 = write ? signal_mux_62 : configs$1$side_set_pindirs;
    assign signal_wire_31 = signal_mux_63;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$side_set_pindirs <= signal_const_3;
        else
            configs$1$side_set_pindirs <= signal_wire_31;
    end
    assign signal_select_37 = value[4:0];
    assign signal_eq_90 = select == signal_const_6;
    assign signal_const_125 = 7'b0010001;
    assign signal_eq_91 = addr == signal_const_125;
    assign signal_and_98 = signal_eq_91 & signal_eq_90;
    assign signal_and_99 = signal_and_98 & signal_wire_72;
    assign signal_mux_64 = signal_and_99 ? signal_select_37 : configs$1$side_set_base;
    assign signal_mux_65 = write ? signal_mux_64 : configs$1$side_set_base;
    assign signal_wire_32 = signal_mux_65;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$side_set_base <= signal_const_60;
        else
            configs$1$side_set_base <= signal_wire_32;
    end
    assign signal_const_126 = 2'b00;
    assign signal_select_38 = value[1:0];
    assign signal_eq_92 = select == signal_const_6;
    assign signal_const_128 = 7'b0010000;
    assign signal_eq_93 = addr == signal_const_128;
    assign signal_and_100 = signal_eq_93 & signal_eq_92;
    assign signal_and_101 = signal_and_100 & signal_wire_72;
    assign signal_mux_66 = signal_and_101 ? signal_select_38 : configs$1$side_set_count;
    assign signal_mux_67 = write ? signal_mux_66 : configs$1$side_set_count;
    assign signal_wire_33 = signal_mux_67;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$1$side_set_count <= signal_const_126;
        else
            configs$1$side_set_count <= signal_wire_33;
    end
    assign signal_eq_94 = select == signal_const_3;
    assign signal_eq_95 = addr == signal_const_7;
    assign signal_and_102 = write & signal_eq_95;
    assign signal_and_103 = signal_and_102 & signal_eq_94;
    assign signal_eq_96 = select == signal_const_3;
    assign signal_eq_97 = addr == signal_const_29;
    assign signal_eq_98 = addr == signal_const_32;
    assign signal_eq_99 = addr == signal_const_35;
    assign signal_eq_100 = addr == signal_const_38;
    assign signal_eq_101 = addr == signal_const_41;
    assign signal_eq_102 = addr == signal_const_44;
    assign signal_eq_103 = addr == signal_const_47;
    assign signal_eq_104 = addr == signal_const_50;
    assign signal_eq_105 = addr == signal_const_53;
    assign signal_eq_106 = addr == signal_const_56;
    assign signal_eq_107 = addr == signal_const_59;
    assign signal_eq_108 = addr == signal_const_62;
    assign signal_eq_109 = addr == signal_const_65;
    assign signal_eq_110 = addr == signal_const_68;
    assign signal_eq_111 = addr == signal_const_71;
    assign signal_eq_112 = addr == signal_const_74;
    assign signal_eq_113 = addr == signal_const_77;
    assign signal_eq_114 = addr == signal_const_80;
    assign signal_eq_115 = addr == signal_const_83;
    assign signal_eq_116 = addr == signal_const_86;
    assign signal_eq_117 = addr == signal_const_89;
    assign signal_eq_118 = addr == signal_const_92;
    assign signal_eq_119 = addr == signal_const_95;
    assign signal_eq_120 = addr == signal_const_98;
    assign signal_eq_121 = addr == signal_const_101;
    assign signal_eq_122 = addr == signal_const_104;
    assign signal_eq_123 = addr == signal_const_107;
    assign signal_eq_124 = addr == signal_const_110;
    assign signal_eq_125 = addr == signal_const_113;
    assign signal_eq_126 = addr == signal_const_116;
    assign signal_eq_127 = addr == signal_const_119;
    assign signal_eq_128 = addr == signal_const_122;
    assign signal_eq_129 = addr == signal_const_125;
    assign signal_eq_130 = addr == signal_const_128;
    assign signal_or_1 = signal_eq_130 | signal_eq_129;
    assign signal_or_2 = signal_or_1 | signal_eq_128;
    assign signal_or_3 = signal_or_2 | signal_eq_127;
    assign signal_or_4 = signal_or_3 | signal_eq_126;
    assign signal_or_5 = signal_or_4 | signal_eq_125;
    assign signal_or_6 = signal_or_5 | signal_eq_124;
    assign signal_or_7 = signal_or_6 | signal_eq_123;
    assign signal_or_8 = signal_or_7 | signal_eq_122;
    assign signal_or_9 = signal_or_8 | signal_eq_121;
    assign signal_or_10 = signal_or_9 | signal_eq_120;
    assign signal_or_11 = signal_or_10 | signal_eq_119;
    assign signal_or_12 = signal_or_11 | signal_eq_118;
    assign signal_or_13 = signal_or_12 | signal_eq_117;
    assign signal_or_14 = signal_or_13 | signal_eq_116;
    assign signal_or_15 = signal_or_14 | signal_eq_115;
    assign signal_or_16 = signal_or_15 | signal_eq_114;
    assign signal_or_17 = signal_or_16 | signal_eq_113;
    assign signal_or_18 = signal_or_17 | signal_eq_112;
    assign signal_or_19 = signal_or_18 | signal_eq_111;
    assign signal_or_20 = signal_or_19 | signal_eq_110;
    assign signal_or_21 = signal_or_20 | signal_eq_109;
    assign signal_or_22 = signal_or_21 | signal_eq_108;
    assign signal_or_23 = signal_or_22 | signal_eq_107;
    assign signal_or_24 = signal_or_23 | signal_eq_106;
    assign signal_or_25 = signal_or_24 | signal_eq_105;
    assign signal_or_26 = signal_or_25 | signal_eq_104;
    assign signal_or_27 = signal_or_26 | signal_eq_103;
    assign signal_or_28 = signal_or_27 | signal_eq_102;
    assign signal_or_29 = signal_or_28 | signal_eq_101;
    assign signal_or_30 = signal_or_29 | signal_eq_100;
    assign signal_or_31 = signal_or_30 | signal_eq_99;
    assign signal_or_32 = signal_or_31 | signal_eq_98;
    assign signal_or_33 = signal_or_32 | signal_eq_97;
    assign writes_config = write & signal_or_33;
    assign signal_and_104 = writes_config & signal_eq_96;
    assign signal_and_105 = signal_and_104 & signal_wire_84;
    assign signal_eq_131 = select == signal_const_3;
    assign signal_select_39 = value[4:4];
    assign signal_eq_132 = addr == signal_const_5;
    assign signal_and_106 = write & signal_eq_132;
    assign signal_and_107 = signal_and_106 & signal_select_39;
    assign signal_and_108 = signal_and_107 & signal_eq_131;
    assign signal_eq_133 = select == signal_const_3;
    assign signal_select_40 = value[3:3];
    assign signal_eq_134 = addr == signal_const_5;
    assign signal_and_109 = write & signal_eq_134;
    assign signal_and_110 = signal_and_109 & signal_select_40;
    assign signal_and_111 = signal_and_110 & signal_eq_133;
    assign signal_eq_135 = select == signal_const_3;
    assign signal_select_41 = value[2:2];
    assign signal_eq_136 = addr == signal_const_5;
    assign signal_and_112 = write & signal_eq_136;
    assign signal_and_113 = signal_and_112 & signal_select_41;
    assign signal_and_114 = signal_and_113 & signal_eq_135;
    assign signal_eq_137 = select == signal_const_3;
    assign signal_select_42 = value[1:1];
    assign signal_eq_138 = addr == signal_const_5;
    assign signal_and_115 = write & signal_eq_138;
    assign signal_and_116 = signal_and_115 & signal_select_42;
    assign signal_and_117 = signal_and_116 & signal_eq_137;
    assign signal_eq_139 = select == signal_const_3;
    assign signal_eq_140 = addr == signal_const_18;
    assign signal_and_118 = read_done & signal_eq_140;
    assign signal_and_119 = signal_and_118 & signal_eq_139;
    assign signal_eq_141 = select == signal_const_3;
    assign signal_eq_142 = addr == signal_const_20;
    assign signal_and_120 = write & signal_eq_142;
    assign signal_and_121 = signal_and_120 & signal_eq_141;
    assign signal_eq_143 = select == signal_const_3;
    assign signal_eq_144 = addr == signal_const_22;
    assign signal_and_122 = write & signal_eq_144;
    assign signal_and_123 = signal_and_122 & signal_eq_143;
    assign signal_eq_145 = select == signal_const_3;
    assign signal_eq_146 = addr == signal_const_24;
    assign signal_and_124 = write & signal_eq_146;
    assign signal_and_125 = signal_and_124 & signal_eq_145;
    assign signal_eq_147 = select == signal_const_3;
    assign signal_select_43 = value[0:0];
    assign signal_eq_148 = addr == signal_const_5;
    assign signal_and_126 = write & signal_eq_148;
    assign signal_and_127 = signal_and_126 & signal_select_43;
    assign signal_and_128 = signal_and_127 & signal_eq_147;
    assign signal_select_44 = value[0:0];
    assign signal_eq_149 = select == signal_const_3;
    assign signal_eq_150 = addr == signal_const_29;
    assign signal_and_129 = signal_eq_150 & signal_eq_149;
    assign signal_and_130 = signal_and_129 & signal_wire_84;
    assign signal_mux_68 = signal_and_130 ? signal_select_44 : configs$0$crc_complement;
    assign signal_mux_69 = write ? signal_mux_68 : configs$0$crc_complement;
    assign signal_wire_34 = signal_mux_69;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$crc_complement <= signal_const_3;
        else
            configs$0$crc_complement <= signal_wire_34;
    end
    assign signal_eq_151 = select == signal_const_3;
    assign signal_eq_152 = addr == signal_const_32;
    assign signal_and_131 = signal_eq_152 & signal_eq_151;
    assign signal_and_132 = signal_and_131 & signal_wire_84;
    assign signal_mux_70 = signal_and_132 ? value : configs$0$crc_init_high;
    assign signal_mux_71 = write ? signal_mux_70 : configs$0$crc_init_high;
    assign signal_wire_35 = signal_mux_71;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$crc_init_high <= signal_const_30;
        else
            configs$0$crc_init_high <= signal_wire_35;
    end
    assign signal_eq_153 = select == signal_const_3;
    assign signal_eq_154 = addr == signal_const_35;
    assign signal_and_133 = signal_eq_154 & signal_eq_153;
    assign signal_and_134 = signal_and_133 & signal_wire_84;
    assign signal_mux_72 = signal_and_134 ? value : configs$0$crc_poly_high;
    assign signal_mux_73 = write ? signal_mux_72 : configs$0$crc_poly_high;
    assign signal_wire_36 = signal_mux_73;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$crc_poly_high <= signal_const_30;
        else
            configs$0$crc_poly_high <= signal_wire_36;
    end
    assign signal_select_45 = value[0:0];
    assign signal_eq_155 = select == signal_const_3;
    assign signal_eq_156 = addr == signal_const_38;
    assign signal_and_135 = signal_eq_156 & signal_eq_155;
    assign signal_and_136 = signal_and_135 & signal_wire_84;
    assign signal_mux_74 = signal_and_136 ? signal_select_45 : configs$0$route;
    assign signal_mux_75 = write ? signal_mux_74 : configs$0$route;
    assign signal_wire_37 = signal_mux_75;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$route <= signal_const_3;
        else
            configs$0$route <= signal_wire_37;
    end
    assign signal_select_46 = value[0:0];
    assign signal_eq_157 = select == signal_const_3;
    assign signal_eq_158 = addr == signal_const_41;
    assign signal_and_137 = signal_eq_158 & signal_eq_157;
    assign signal_and_138 = signal_and_137 & signal_wire_84;
    assign signal_mux_76 = signal_and_138 ? signal_select_46 : configs$0$line_code;
    assign signal_mux_77 = write ? signal_mux_76 : configs$0$line_code;
    assign signal_wire_38 = signal_mux_77;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$line_code <= signal_const_3;
        else
            configs$0$line_code <= signal_wire_38;
    end
    assign signal_select_47 = value[0:0];
    assign signal_eq_159 = select == signal_const_3;
    assign signal_eq_160 = addr == signal_const_44;
    assign signal_and_139 = signal_eq_160 & signal_eq_159;
    assign signal_and_140 = signal_and_139 & signal_wire_84;
    assign signal_mux_78 = signal_and_140 ? signal_select_47 : configs$0$manchester;
    assign signal_mux_79 = write ? signal_mux_78 : configs$0$manchester;
    assign signal_wire_39 = signal_mux_79;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$manchester <= signal_const_3;
        else
            configs$0$manchester <= signal_wire_39;
    end
    assign signal_select_48 = value[0:0];
    assign signal_eq_161 = select == signal_const_3;
    assign signal_eq_162 = addr == signal_const_47;
    assign signal_and_141 = signal_eq_162 & signal_eq_161;
    assign signal_and_142 = signal_and_141 & signal_wire_84;
    assign signal_mux_80 = signal_and_142 ? signal_select_48 : configs$0$autopull_data;
    assign signal_mux_81 = write ? signal_mux_80 : configs$0$autopull_data;
    assign signal_wire_40 = signal_mux_81;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$autopull_data <= signal_const_3;
        else
            configs$0$autopull_data <= signal_wire_40;
    end
    assign signal_eq_163 = select == signal_const_3;
    assign signal_eq_164 = addr == signal_const_50;
    assign signal_and_143 = signal_eq_164 & signal_eq_163;
    assign signal_and_144 = signal_and_143 & signal_wire_84;
    assign signal_mux_82 = signal_and_144 ? value : configs$0$period_fraction;
    assign signal_mux_83 = write ? signal_mux_82 : configs$0$period_fraction;
    assign signal_wire_41 = signal_mux_83;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$period_fraction <= signal_const_30;
        else
            configs$0$period_fraction <= signal_wire_41;
    end
    assign signal_select_49 = value[8:0];
    assign signal_eq_165 = select == signal_const_3;
    assign signal_eq_166 = addr == signal_const_53;
    assign signal_and_145 = signal_eq_166 & signal_eq_165;
    assign signal_and_146 = signal_and_145 & signal_wire_84;
    assign signal_mux_84 = signal_and_146 ? signal_select_49 : configs$0$wrap_top;
    assign signal_mux_85 = write ? signal_mux_84 : configs$0$wrap_top;
    assign signal_wire_42 = signal_mux_85;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$wrap_top <= signal_const_51;
        else
            configs$0$wrap_top <= signal_wire_42;
    end
    assign signal_select_50 = value[8:0];
    assign signal_eq_167 = select == signal_const_3;
    assign signal_eq_168 = addr == signal_const_56;
    assign signal_and_147 = signal_eq_168 & signal_eq_167;
    assign signal_and_148 = signal_and_147 & signal_wire_84;
    assign signal_mux_86 = signal_and_148 ? signal_select_50 : configs$0$wrap_bottom;
    assign signal_mux_87 = write ? signal_mux_86 : configs$0$wrap_bottom;
    assign signal_wire_43 = signal_mux_87;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$wrap_bottom <= signal_const_51;
        else
            configs$0$wrap_bottom <= signal_wire_43;
    end
    assign signal_select_51 = value[0:0];
    assign signal_eq_169 = select == signal_const_3;
    assign signal_eq_170 = addr == signal_const_59;
    assign signal_and_149 = signal_eq_170 & signal_eq_169;
    assign signal_and_150 = signal_and_149 & signal_wire_84;
    assign signal_mux_88 = signal_and_150 ? signal_select_51 : configs$0$stuff_level;
    assign signal_mux_89 = write ? signal_mux_88 : configs$0$stuff_level;
    assign signal_wire_44 = signal_mux_89;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$stuff_level <= signal_const_3;
        else
            configs$0$stuff_level <= signal_wire_44;
    end
    assign signal_select_52 = value[4:0];
    assign signal_eq_171 = select == signal_const_3;
    assign signal_eq_172 = addr == signal_const_62;
    assign signal_and_151 = signal_eq_172 & signal_eq_171;
    assign signal_and_152 = signal_and_151 & signal_wire_84;
    assign signal_mux_90 = signal_and_152 ? signal_select_52 : configs$0$stuff_threshold;
    assign signal_mux_91 = write ? signal_mux_90 : configs$0$stuff_threshold;
    assign signal_wire_45 = signal_mux_91;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$stuff_threshold <= signal_const_60;
        else
            configs$0$stuff_threshold <= signal_wire_45;
    end
    assign signal_select_53 = value[0:0];
    assign signal_eq_173 = select == signal_const_3;
    assign signal_eq_174 = addr == signal_const_65;
    assign signal_and_153 = signal_eq_174 & signal_eq_173;
    assign signal_and_154 = signal_and_153 & signal_wire_84;
    assign signal_mux_92 = signal_and_154 ? signal_select_53 : configs$0$crc_reflect;
    assign signal_mux_93 = write ? signal_mux_92 : configs$0$crc_reflect;
    assign signal_wire_46 = signal_mux_93;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$crc_reflect <= signal_const_3;
        else
            configs$0$crc_reflect <= signal_wire_46;
    end
    assign signal_eq_175 = select == signal_const_3;
    assign signal_eq_176 = addr == signal_const_68;
    assign signal_and_155 = signal_eq_176 & signal_eq_175;
    assign signal_and_156 = signal_and_155 & signal_wire_84;
    assign signal_mux_94 = signal_and_156 ? value : configs$0$crc_init;
    assign signal_mux_95 = write ? signal_mux_94 : configs$0$crc_init;
    assign signal_wire_47 = signal_mux_95;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$crc_init <= signal_const_30;
        else
            configs$0$crc_init <= signal_wire_47;
    end
    assign signal_eq_177 = select == signal_const_3;
    assign signal_eq_178 = addr == signal_const_71;
    assign signal_and_157 = signal_eq_178 & signal_eq_177;
    assign signal_and_158 = signal_and_157 & signal_wire_84;
    assign signal_mux_96 = signal_and_158 ? value : configs$0$crc_poly;
    assign signal_mux_97 = write ? signal_mux_96 : configs$0$crc_poly;
    assign signal_wire_48 = signal_mux_97;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$crc_poly <= signal_const_30;
        else
            configs$0$crc_poly <= signal_wire_48;
    end
    assign signal_select_54 = value[5:0];
    assign signal_eq_179 = select == signal_const_3;
    assign signal_eq_180 = addr == signal_const_74;
    assign signal_and_159 = signal_eq_180 & signal_eq_179;
    assign signal_and_160 = signal_and_159 & signal_wire_84;
    assign signal_mux_98 = signal_and_160 ? signal_select_54 : configs$0$crc_width;
    assign signal_mux_99 = write ? signal_mux_98 : configs$0$crc_width;
    assign signal_wire_49 = signal_mux_99;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$crc_width <= signal_const_72;
        else
            configs$0$crc_width <= signal_wire_49;
    end
    assign signal_select_55 = value[4:0];
    assign signal_eq_181 = select == signal_const_3;
    assign signal_eq_182 = addr == signal_const_77;
    assign signal_and_161 = signal_eq_182 & signal_eq_181;
    assign signal_and_162 = signal_and_161 & signal_wire_84;
    assign signal_mux_100 = signal_and_162 ? signal_select_55 : configs$0$pull_threshold;
    assign signal_mux_101 = write ? signal_mux_100 : configs$0$pull_threshold;
    assign signal_wire_50 = signal_mux_101;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$pull_threshold <= signal_const_60;
        else
            configs$0$pull_threshold <= signal_wire_50;
    end
    assign signal_select_56 = value[0:0];
    assign signal_eq_183 = select == signal_const_3;
    assign signal_eq_184 = addr == signal_const_80;
    assign signal_and_163 = signal_eq_184 & signal_eq_183;
    assign signal_and_164 = signal_and_163 & signal_wire_84;
    assign signal_mux_102 = signal_and_164 ? signal_select_56 : configs$0$autopull;
    assign signal_mux_103 = write ? signal_mux_102 : configs$0$autopull;
    assign signal_wire_51 = signal_mux_103;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$autopull <= signal_const_3;
        else
            configs$0$autopull <= signal_wire_51;
    end
    assign signal_select_57 = value[4:0];
    assign signal_eq_185 = select == signal_const_3;
    assign signal_eq_186 = addr == signal_const_83;
    assign signal_and_165 = signal_eq_186 & signal_eq_185;
    assign signal_and_166 = signal_and_165 & signal_wire_84;
    assign signal_mux_104 = signal_and_166 ? signal_select_57 : configs$0$push_threshold;
    assign signal_mux_105 = write ? signal_mux_104 : configs$0$push_threshold;
    assign signal_wire_52 = signal_mux_105;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$push_threshold <= signal_const_60;
        else
            configs$0$push_threshold <= signal_wire_52;
    end
    assign signal_select_58 = value[0:0];
    assign signal_eq_187 = select == signal_const_3;
    assign signal_eq_188 = addr == signal_const_86;
    assign signal_and_167 = signal_eq_188 & signal_eq_187;
    assign signal_and_168 = signal_and_167 & signal_wire_84;
    assign signal_mux_106 = signal_and_168 ? signal_select_58 : configs$0$autopush;
    assign signal_mux_107 = write ? signal_mux_106 : configs$0$autopush;
    assign signal_wire_53 = signal_mux_107;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$autopush <= signal_const_3;
        else
            configs$0$autopush <= signal_wire_53;
    end
    assign signal_select_59 = value[0:0];
    assign signal_eq_189 = select == signal_const_3;
    assign signal_eq_190 = addr == signal_const_89;
    assign signal_and_169 = signal_eq_190 & signal_eq_189;
    assign signal_and_170 = signal_and_169 & signal_wire_84;
    assign signal_mux_108 = signal_and_170 ? signal_select_59 : configs$0$out_shift_right;
    assign signal_mux_109 = write ? signal_mux_108 : configs$0$out_shift_right;
    assign signal_wire_54 = signal_mux_109;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$out_shift_right <= signal_const_3;
        else
            configs$0$out_shift_right <= signal_wire_54;
    end
    assign signal_select_60 = value[0:0];
    assign signal_eq_191 = select == signal_const_3;
    assign signal_eq_192 = addr == signal_const_92;
    assign signal_and_171 = signal_eq_192 & signal_eq_191;
    assign signal_and_172 = signal_and_171 & signal_wire_84;
    assign signal_mux_110 = signal_and_172 ? signal_select_60 : configs$0$in_shift_right;
    assign signal_mux_111 = write ? signal_mux_110 : configs$0$in_shift_right;
    assign signal_wire_55 = signal_mux_111;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$in_shift_right <= signal_const_3;
        else
            configs$0$in_shift_right <= signal_wire_55;
    end
    assign signal_select_61 = value[0:0];
    assign signal_eq_193 = select == signal_const_3;
    assign signal_eq_194 = addr == signal_const_95;
    assign signal_and_173 = signal_eq_194 & signal_eq_193;
    assign signal_and_174 = signal_and_173 & signal_wire_84;
    assign signal_mux_112 = signal_and_174 ? signal_select_61 : configs$0$capture_rising;
    assign signal_mux_113 = write ? signal_mux_112 : configs$0$capture_rising;
    assign signal_wire_56 = signal_mux_113;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$capture_rising <= signal_const_3;
        else
            configs$0$capture_rising <= signal_wire_56;
    end
    assign signal_select_62 = value[4:0];
    assign signal_eq_195 = select == signal_const_3;
    assign signal_eq_196 = addr == signal_const_98;
    assign signal_and_175 = signal_eq_196 & signal_eq_195;
    assign signal_and_176 = signal_and_175 & signal_wire_84;
    assign signal_mux_114 = signal_and_176 ? signal_select_62 : configs$0$capture_pin;
    assign signal_mux_115 = write ? signal_mux_114 : configs$0$capture_pin;
    assign signal_wire_57 = signal_mux_115;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$capture_pin <= signal_const_60;
        else
            configs$0$capture_pin <= signal_wire_57;
    end
    assign signal_select_63 = value[4:0];
    assign signal_eq_197 = select == signal_const_3;
    assign signal_eq_198 = addr == signal_const_101;
    assign signal_and_177 = signal_eq_198 & signal_eq_197;
    assign signal_and_178 = signal_and_177 & signal_wire_84;
    assign signal_mux_116 = signal_and_178 ? signal_select_63 : configs$0$jmp_pin;
    assign signal_mux_117 = write ? signal_mux_116 : configs$0$jmp_pin;
    assign signal_wire_58 = signal_mux_117;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$jmp_pin <= signal_const_60;
        else
            configs$0$jmp_pin <= signal_wire_58;
    end
    assign signal_select_64 = value[2:0];
    assign signal_eq_199 = select == signal_const_3;
    assign signal_eq_200 = addr == signal_const_104;
    assign signal_and_179 = signal_eq_200 & signal_eq_199;
    assign signal_and_180 = signal_and_179 & signal_wire_84;
    assign signal_mux_118 = signal_and_180 ? signal_select_64 : configs$0$set_count;
    assign signal_mux_119 = write ? signal_mux_118 : configs$0$set_count;
    assign signal_wire_59 = signal_mux_119;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$set_count <= signal_const_102;
        else
            configs$0$set_count <= signal_wire_59;
    end
    assign signal_select_65 = value[4:0];
    assign signal_eq_201 = select == signal_const_3;
    assign signal_eq_202 = addr == signal_const_107;
    assign signal_and_181 = signal_eq_202 & signal_eq_201;
    assign signal_and_182 = signal_and_181 & signal_wire_84;
    assign signal_mux_120 = signal_and_182 ? signal_select_65 : configs$0$set_base;
    assign signal_mux_121 = write ? signal_mux_120 : configs$0$set_base;
    assign signal_wire_60 = signal_mux_121;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$set_base <= signal_const_60;
        else
            configs$0$set_base <= signal_wire_60;
    end
    assign signal_select_66 = value[4:0];
    assign signal_eq_203 = select == signal_const_3;
    assign signal_eq_204 = addr == signal_const_110;
    assign signal_and_183 = signal_eq_204 & signal_eq_203;
    assign signal_and_184 = signal_and_183 & signal_wire_84;
    assign signal_mux_122 = signal_and_184 ? signal_select_66 : configs$0$out_count;
    assign signal_mux_123 = write ? signal_mux_122 : configs$0$out_count;
    assign signal_wire_61 = signal_mux_123;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$out_count <= signal_const_60;
        else
            configs$0$out_count <= signal_wire_61;
    end
    assign signal_select_67 = value[4:0];
    assign signal_eq_205 = select == signal_const_3;
    assign signal_eq_206 = addr == signal_const_113;
    assign signal_and_185 = signal_eq_206 & signal_eq_205;
    assign signal_and_186 = signal_and_185 & signal_wire_84;
    assign signal_mux_124 = signal_and_186 ? signal_select_67 : configs$0$out_base;
    assign signal_mux_125 = write ? signal_mux_124 : configs$0$out_base;
    assign signal_wire_62 = signal_mux_125;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$out_base <= signal_const_60;
        else
            configs$0$out_base <= signal_wire_62;
    end
    assign signal_select_68 = value[4:0];
    assign signal_eq_207 = select == signal_const_3;
    assign signal_eq_208 = addr == signal_const_116;
    assign signal_and_187 = signal_eq_208 & signal_eq_207;
    assign signal_and_188 = signal_and_187 & signal_wire_84;
    assign signal_mux_126 = signal_and_188 ? signal_select_68 : configs$0$in_count;
    assign signal_mux_127 = write ? signal_mux_126 : configs$0$in_count;
    assign signal_wire_63 = signal_mux_127;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$in_count <= signal_const_60;
        else
            configs$0$in_count <= signal_wire_63;
    end
    assign signal_select_69 = value[4:0];
    assign signal_eq_209 = select == signal_const_3;
    assign signal_eq_210 = addr == signal_const_119;
    assign signal_and_189 = signal_eq_210 & signal_eq_209;
    assign signal_and_190 = signal_and_189 & signal_wire_84;
    assign signal_mux_128 = signal_and_190 ? signal_select_69 : configs$0$in_base;
    assign signal_mux_129 = write ? signal_mux_128 : configs$0$in_base;
    assign signal_wire_64 = signal_mux_129;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$in_base <= signal_const_60;
        else
            configs$0$in_base <= signal_wire_64;
    end
    assign signal_select_70 = value[0:0];
    assign signal_eq_211 = select == signal_const_3;
    assign signal_eq_212 = addr == signal_const_122;
    assign signal_and_191 = signal_eq_212 & signal_eq_211;
    assign signal_and_192 = signal_and_191 & signal_wire_84;
    assign signal_mux_130 = signal_and_192 ? signal_select_70 : configs$0$side_set_pindirs;
    assign signal_mux_131 = write ? signal_mux_130 : configs$0$side_set_pindirs;
    assign signal_wire_65 = signal_mux_131;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$side_set_pindirs <= signal_const_3;
        else
            configs$0$side_set_pindirs <= signal_wire_65;
    end
    assign signal_select_71 = value[4:0];
    assign signal_eq_213 = select == signal_const_3;
    assign signal_eq_214 = addr == signal_const_125;
    assign signal_and_193 = signal_eq_214 & signal_eq_213;
    assign signal_and_194 = signal_and_193 & signal_wire_84;
    assign signal_mux_132 = signal_and_194 ? signal_select_71 : configs$0$side_set_base;
    assign signal_mux_133 = write ? signal_mux_132 : configs$0$side_set_base;
    assign signal_wire_66 = signal_mux_133;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$side_set_base <= signal_const_60;
        else
            configs$0$side_set_base <= signal_wire_66;
    end
    assign signal_select_72 = value[1:0];
    assign signal_eq_215 = select == signal_const_3;
    assign signal_eq_216 = addr == signal_const_128;
    assign signal_and_195 = signal_eq_216 & signal_eq_215;
    assign signal_and_196 = signal_and_195 & signal_wire_84;
    assign signal_mux_134 = signal_and_196 ? signal_select_72 : configs$0$side_set_count;
    assign signal_mux_135 = write ? signal_mux_134 : configs$0$side_set_count;
    assign signal_wire_67 = signal_mux_135;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            configs$0$side_set_count <= signal_const_126;
        else
            configs$0$side_set_count <= signal_wire_67;
    end
    assign signal_select_73 = tx_word[7:0];
    assign rx_head = select ? signal_wire_68 : signal_wire_80;
    assign signal_wire_68 = status$rx_head_1;
    assign signal_select_74 = signal_wire_69[23:16];
    assign signal_const_289 = 8'b00000000;
    assign signal_cat = { signal_const_289,
                          signal_select_74 };
    assign signal_wire_69 = status$capture_1;
    assign signal_select_75 = signal_wire_69[15:0];
    assign signal_select_76 = signal_wire_70[23:16];
    assign signal_cat_1 = { signal_const_289,
                            signal_select_76 };
    assign signal_wire_70 = status$now_1;
    assign signal_select_77 = signal_wire_70[15:0];
    assign signal_wire_71 = status$pc_1;
    assign signal_cat_2 = { signal_const_5,
                            signal_wire_71 };
    assign signal_wire_72 = status$halted_1;
    assign signal_wire_73 = status$fault$underflow_1;
    assign signal_wire_74 = status$fault$overflow_1;
    assign signal_wire_75 = status$fault$missed_deadline_1;
    assign signal_wire_76 = status$fault$decode_1;
    assign signal_wire_77 = status$tx_level_1;
    assign signal_wire_78 = status$rx_level_1;
    assign signal_wire_79 = status$fault$assumption_1;
    assign signal_cat_3 = { signal_wire_85,
                            signal_wire_79,
                            signal_wire_78,
                            signal_wire_77,
                            signal_wire_76,
                            signal_wire_75,
                            signal_wire_74,
                            signal_wire_73,
                            signal_wire_93,
                            signal_wire_72 };
    always @* begin
        case (read_addr)
        7'b0000001:
            signal_cases <= signal_cat_3;
        7'b0000010:
            signal_cases <= signal_cat_2;
        7'b0000011:
            signal_cases <= signal_select_77;
        7'b0000100:
            signal_cases <= signal_cat_1;
        7'b0000101:
            signal_cases <= signal_select_75;
        7'b0000110:
            signal_cases <= signal_cat;
        7'b0001000:
            signal_cases <= signal_wire_68;
        default:
            signal_cases <= signal_const_30;
        endcase
    end
    assign signal_wire_80 = status$rx_head_0;
    assign signal_select_78 = signal_wire_81[23:16];
    assign signal_cat_4 = { signal_const_289,
                            signal_select_78 };
    assign signal_wire_81 = status$capture_0;
    assign signal_select_79 = signal_wire_81[15:0];
    assign signal_select_80 = signal_wire_82[23:16];
    assign signal_cat_5 = { signal_const_289,
                            signal_select_80 };
    assign signal_wire_82 = status$now_0;
    assign signal_select_81 = signal_wire_82[15:0];
    assign signal_wire_83 = status$pc_0;
    assign signal_cat_6 = { signal_const_5,
                            signal_wire_83 };
    assign signal_wire_84 = status$halted_0;
    assign signal_wire_85 = status$irq_0;
    assign signal_wire_86 = status$fault$underflow_0;
    assign signal_wire_87 = status$fault$overflow_0;
    assign signal_wire_88 = status$fault$missed_deadline_0;
    assign signal_wire_89 = status$fault$decode_0;
    assign signal_wire_90 = status$tx_level_0;
    assign signal_wire_91 = status$rx_level_0;
    assign signal_wire_92 = status$fault$assumption_0;
    assign signal_wire_93 = status$irq_1;
    assign signal_cat_7 = { signal_wire_93,
                            signal_wire_92,
                            signal_wire_91,
                            signal_wire_90,
                            signal_wire_89,
                            signal_wire_88,
                            signal_wire_87,
                            signal_wire_86,
                            signal_wire_85,
                            signal_wire_84 };
    always @* begin
        case (read_addr)
        7'b0000001:
            signal_cases_1 <= signal_cat_7;
        7'b0000010:
            signal_cases_1 <= signal_cat_6;
        7'b0000011:
            signal_cases_1 <= signal_select_81;
        7'b0000100:
            signal_cases_1 <= signal_cat_5;
        7'b0000101:
            signal_cases_1 <= signal_select_79;
        7'b0000110:
            signal_cases_1 <= signal_cat_4;
        7'b0001000:
            signal_cases_1 <= signal_wire_80;
        default:
            signal_cases_1 <= signal_const_30;
        endcase
    end
    assign signal_mux_136 = select ? signal_cases : signal_cases_1;
    assign signal_const_309 = 15'b000000000000000;
    assign signal_cat_8 = { signal_const_309,
                            select };
    assign signal_select_82 = signal_wire_94[19:16];
    assign signal_const_311 = 12'b000000000000;
    assign stamp_pins_hi = { signal_const_311,
                             signal_select_82 };
    assign signal_wire_94 = stamps$head$pins;
    assign signal_select_83 = signal_wire_94[15:0];
    assign signal_select_84 = signal_wire_97[23:16];
    assign signal_wire_95 = stamps$level;
    assign signal_const_314 = 4'b0000;
    assign signal_wire_96 = stamps$lost;
    assign signal_cat_9 = { signal_wire_96,
                            signal_const_314,
                            signal_wire_95,
                            signal_select_84 };
    assign signal_wire_97 = stamps$head$time;
    assign signal_select_85 = signal_wire_97[15:0];
    assign signal_select_86 = stamp_mask[19:16];
    assign signal_select_87 = value[4:4];
    assign signal_mux_137 = signal_eq_218 ? signal_select_87 : stamp_engine;
    assign signal_mux_138 = write ? signal_mux_137 : stamp_engine;
    assign signal_wire_98 = signal_mux_138;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            stamp_engine <= signal_const_3;
        else
            stamp_engine <= signal_wire_98;
    end
    assign signal_cat_10 = { stamp_engine,
                             signal_select_86 };
    assign signal_const_318 = 11'b00000000000;
    assign signal_cat_11 = { signal_const_318,
                             signal_cat_10 };
    assign signal_const_320 = 20'b00000000000000000000;
    assign signal_select_88 = stamp_mask[15:0];
    assign signal_select_89 = value[3:0];
    assign signal_cat_12 = { signal_select_89,
                             signal_select_88 };
    assign signal_select_90 = stamp_mask[19:16];
    assign signal_cat_13 = { signal_select_90,
                             value };
    assign signal_eq_217 = addr == signal_const_2;
    assign signal_mux_139 = signal_eq_217 ? signal_cat_13 : stamp_mask;
    assign signal_eq_218 = addr == signal_const_1;
    assign signal_mux_140 = signal_eq_218 ? signal_cat_12 : signal_mux_139;
    assign signal_mux_141 = write ? signal_mux_140 : stamp_mask;
    assign signal_wire_99 = signal_mux_141;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            stamp_mask <= signal_const_320;
        else
            stamp_mask <= signal_wire_99;
    end
    assign signal_select_91 = stamp_mask[15:0];
    assign signal_wire_100 = usb$crc5_ok;
    assign signal_wire_101 = usb$stuff_error;
    assign signal_wire_102 = usb$aligned;
    assign signal_cat_14 = { signal_wire_102,
                             signal_wire_101,
                             signal_wire_107,
                             signal_wire_100 };
    assign signal_cat_15 = { signal_const_311,
                             signal_cat_14 };
    assign signal_wire_103 = usb$words;
    assign signal_wire_104 = frame$words;
    assign signal_mux_142 = frame_usb_0 ? signal_wire_103 : signal_wire_104;
    assign signal_wire_105 = usb$finished;
    assign signal_wire_106 = frame$finished;
    assign signal_mux_143 = frame_usb_0 ? signal_wire_105 : signal_wire_106;
    assign signal_wire_107 = usb$crc16_ok;
    assign signal_wire_108 = frame$fcs_ok;
    assign signal_mux_144 = frame_usb_0 ? signal_wire_107 : signal_wire_108;
    assign signal_wire_109 = usb$half;
    assign signal_wire_110 = frame$half;
    assign signal_mux_145 = frame_usb_0 ? signal_wire_109 : signal_wire_110;
    assign signal_wire_111 = usb$dropped;
    assign signal_wire_112 = frame$dropped;
    assign signal_mux_146 = frame_usb_0 ? signal_wire_111 : signal_wire_112;
    assign signal_wire_113 = usb$receiving;
    assign signal_wire_114 = frame$receiving;
    assign signal_mux_147 = frame_usb_0 ? signal_wire_113 : signal_wire_114;
    assign signal_wire_115 = usb$armed;
    assign signal_wire_116 = frame$armed;
    assign signal_mux_148 = frame_usb_0 ? signal_wire_115 : signal_wire_116;
    assign signal_cat_16 = { signal_mux_148,
                             signal_mux_147,
                             signal_mux_146,
                             signal_mux_145,
                             signal_mux_144,
                             signal_mux_143,
                             signal_mux_142 };
    assign signal_select_92 = value[8:0];
    assign signal_const_328 = 7'b1001001;
    assign signal_eq_219 = addr == signal_const_328;
    assign signal_mux_149 = signal_eq_219 ? signal_select_92 : frame_base;
    assign signal_mux_150 = write ? signal_mux_149 : frame_base;
    assign signal_wire_117 = signal_mux_150;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            frame_base <= signal_const_51;
        else
            frame_base <= signal_wire_117;
    end
    assign signal_cat_17 = { signal_const_5,
                             frame_base };
    assign signal_select_93 = value[1:1];
    assign signal_mux_151 = signal_eq_220 ? signal_select_93 : frame_fifty;
    assign signal_mux_152 = write ? signal_mux_151 : frame_fifty;
    assign signal_wire_118 = signal_mux_152;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            frame_fifty <= signal_const_3;
        else
            frame_fifty <= signal_wire_118;
    end
    assign signal_select_94 = value[6:2];
    assign signal_mux_153 = signal_eq_220 ? signal_select_94 : frame_pin_0;
    assign signal_mux_154 = write ? signal_mux_153 : frame_pin_0;
    assign signal_wire_119 = signal_mux_154;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            frame_pin_0 <= signal_const_60;
        else
            frame_pin_0 <= signal_wire_119;
    end
    assign signal_select_95 = value[7:7];
    assign signal_mux_155 = signal_eq_220 ? signal_select_95 : frame_usb_0;
    assign signal_mux_156 = write ? signal_mux_155 : frame_usb_0;
    assign signal_wire_120 = signal_mux_156;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            frame_usb_0 <= signal_const_3;
        else
            frame_usb_0 <= signal_wire_120;
    end
    assign signal_select_96 = value[8:8];
    assign signal_eq_220 = addr == signal_const_4;
    assign signal_mux_157 = signal_eq_220 ? signal_select_96 : frame_owner_0;
    assign signal_mux_158 = write ? signal_mux_157 : frame_owner_0;
    assign signal_wire_121 = signal_mux_158;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            frame_owner_0 <= signal_const_3;
        else
            frame_owner_0 <= signal_wire_121;
    end
    assign signal_cat_18 = { frame_owner_0,
                             frame_usb_0,
                             frame_pin_0,
                             frame_fifty,
                             gnd };
    assign signal_cat_19 = { signal_const_5,
                             signal_cat_18 };
    assign signal_const_339 = 5'b00001;
    assign signal_add = line_addr + signal_const_339;
    assign signal_select_97 = value[4:0];
    assign signal_const_340 = 7'b1000110;
    assign signal_eq_221 = addr == signal_const_340;
    assign signal_mux_159 = signal_eq_221 ? signal_select_97 : line_addr;
    assign signal_eq_222 = addr == signal_const_7;
    assign signal_mux_160 = signal_eq_222 ? signal_add : signal_mux_159;
    assign signal_mux_161 = write ? signal_mux_160 : line_addr;
    assign signal_wire_122 = signal_mux_161;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            line_addr <= signal_const_60;
        else
            line_addr <= signal_wire_122;
    end
    assign signal_cat_20 = { signal_const_318,
                             line_addr };
    assign signal_wire_123 = check$reason_1;
    assign signal_wire_124 = check$reason_0;
    assign signal_mux_162 = select ? signal_wire_123 : signal_wire_124;
    assign signal_cat_21 = { signal_const_318,
                             signal_mux_162 };
    assign signal_wire_125 = check$reject_pc_1;
    assign signal_wire_126 = check$reject_pc_0;
    assign signal_mux_163 = select ? signal_wire_125 : signal_wire_126;
    assign signal_cat_22 = { signal_const_72,
                             signal_mux_163 };
    assign signal_wire_127 = check$busy_1;
    assign signal_wire_128 = check$busy_0;
    assign signal_mux_164 = select ? signal_wire_127 : signal_wire_128;
    assign signal_wire_129 = check$accepted_1;
    assign signal_wire_130 = check$accepted_0;
    assign signal_mux_165 = select ? signal_wire_129 : signal_wire_130;
    assign signal_wire_131 = status$certified_1;
    assign signal_wire_132 = status$certified_0;
    assign signal_mux_166 = select ? signal_wire_131 : signal_wire_132;
    assign signal_wire_133 = status$refused_1;
    assign signal_wire_134 = status$refused_0;
    assign signal_select_98 = value[0:0];
    assign signal_const_349 = 7'b0001011;
    assign signal_eq_223 = addr == signal_const_349;
    assign signal_mux_167 = signal_eq_223 ? signal_select_98 : select;
    assign signal_mux_168 = write ? signal_mux_167 : select;
    assign signal_wire_135 = signal_mux_168;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            select <= signal_const_3;
        else
            select <= signal_wire_135;
    end
    assign signal_mux_169 = select ? signal_wire_133 : signal_wire_134;
    assign check_status = { signal_mux_169,
                            signal_mux_166,
                            signal_mux_165,
                            signal_mux_164 };
    assign signal_cat_23 = { signal_const_311,
                             check_status };
    assign signal_select_99 = value[2:0];
    assign signal_const_353 = 7'b1000010;
    assign signal_eq_224 = addr == signal_const_353;
    assign signal_mux_170 = signal_eq_224 ? signal_select_99 : check_flags;
    assign signal_mux_171 = write ? signal_mux_170 : check_flags;
    assign signal_wire_136 = signal_mux_171;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            check_flags <= signal_const_102;
        else
            check_flags <= signal_wire_136;
    end
    assign signal_const_354 = 13'b0000000000000;
    assign signal_cat_24 = { signal_const_354,
                             check_flags };
    assign signal_const_357 = 7'b1000001;
    assign signal_eq_225 = addr == signal_const_357;
    assign signal_mux_172 = signal_eq_225 ? value : check_loaded;
    assign signal_mux_173 = write ? signal_mux_172 : check_loaded;
    assign signal_wire_137 = signal_mux_173;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            check_loaded <= signal_const_30;
        else
            check_loaded <= signal_wire_137;
    end
    assign signal_select_100 = value[8:0];
    assign signal_const_360 = 7'b1000000;
    assign signal_eq_226 = addr == signal_const_360;
    assign signal_mux_174 = signal_eq_226 ? signal_select_100 : check_base;
    assign signal_mux_175 = write ? signal_mux_174 : check_base;
    assign signal_wire_138 = signal_mux_175;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            check_base <= signal_const_51;
        else
            check_base <= signal_wire_138;
    end
    assign signal_cat_25 = { signal_const_5,
                             check_base };
    assign signal_const_364 = 9'b000000001;
    assign signal_add_1 = data_addr + signal_const_364;
    assign signal_select_101 = value[8:0];
    assign signal_const_365 = 7'b0001100;
    assign signal_eq_227 = addr == signal_const_365;
    assign signal_mux_176 = signal_eq_227 ? signal_select_101 : data_addr;
    assign signal_eq_228 = addr == signal_const_22;
    assign signal_mux_177 = signal_eq_228 ? signal_add_1 : signal_mux_176;
    assign signal_mux_178 = write ? signal_mux_177 : data_addr;
    assign signal_wire_139 = signal_mux_178;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            data_addr <= signal_const_51;
        else
            data_addr <= signal_wire_139;
    end
    assign signal_cat_26 = { signal_const_5,
                             data_addr };
    assign signal_add_2 = program_addr + signal_const_364;
    always @* begin
        case (sm)
        2'b01:
            signal_cases_2 <= signal_select_104;
        default:
            signal_cases_2 <= high;
        endcase
    end
    assign signal_mux_179 = signal_select_107 ? signal_cases_2 : high;
    assign signal_wire_140 = signal_mux_179;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            high <= signal_const_289;
        else
            high <= signal_wire_140;
    end
    assign value = { high,
                     signal_select_104 };
    assign signal_select_102 = value[8:0];
    assign signal_const_372 = 7'b0001001;
    assign signal_eq_229 = addr == signal_const_372;
    assign signal_mux_180 = signal_eq_229 ? signal_select_102 : program_addr;
    assign signal_eq_230 = addr == signal_const_24;
    assign signal_mux_181 = signal_eq_230 ? signal_add_2 : signal_mux_180;
    assign signal_mux_182 = is_write ? vdd : gnd;
    always @* begin
        case (sm)
        2'b10:
            signal_cases_3 <= signal_mux_182;
        default:
            signal_cases_3 <= gnd;
        endcase
    end
    assign signal_mux_183 = signal_select_107 ? signal_cases_3 : gnd;
    assign write = signal_mux_183;
    assign signal_mux_184 = write ? signal_mux_181 : program_addr;
    assign signal_wire_141 = signal_mux_184;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            program_addr <= signal_const_51;
        else
            program_addr <= signal_wire_141;
    end
    assign signal_cat_27 = { signal_const_5,
                             program_addr };
    assign spi_rx_byte = signal_select_104;
    assign signal_select_103 = spi_rx_byte[6:0];
    assign signal_eq_231 = signal_const_126 == sm;
    assign read_addr = signal_eq_231 ? signal_select_103 : addr;
    always @* begin
        case (read_addr)
        7'b0001001:
            read_value <= signal_cat_27;
        7'b0001100:
            read_value <= signal_cat_26;
        7'b1000000:
            read_value <= signal_cat_25;
        7'b1000001:
            read_value <= check_loaded;
        7'b1000010:
            read_value <= signal_cat_24;
        7'b1000011:
            read_value <= signal_cat_23;
        7'b1000100:
            read_value <= signal_cat_22;
        7'b1000101:
            read_value <= signal_cat_21;
        7'b1000110:
            read_value <= signal_cat_20;
        7'b1001000:
            read_value <= signal_cat_19;
        7'b1001001:
            read_value <= signal_cat_17;
        7'b1001010:
            read_value <= signal_cat_16;
        7'b1001011:
            read_value <= signal_cat_15;
        7'b1001100:
            read_value <= signal_select_91;
        7'b1001101:
            read_value <= signal_cat_11;
        7'b1001110:
            read_value <= signal_select_85;
        7'b1001111:
            read_value <= signal_cat_9;
        7'b1010000:
            read_value <= signal_select_83;
        7'b1010001:
            read_value <= stamp_pins_hi;
        7'b0001011:
            read_value <= signal_cat_8;
        default:
            read_value <= signal_mux_136;
        endcase
    end
    always @* begin
        case (sm)
        2'b00:
            signal_cases_4 <= read_value;
        default:
            signal_cases_4 <= word;
        endcase
    end
    assign signal_mux_185 = signal_select_107 ? signal_cases_4 : word;
    assign vdd = 1'b1;
    assign is_write = cmd[7:7];
    assign signal_mux_186 = is_write ? gnd : vdd;
    always @* begin
        case (sm)
        2'b10:
            signal_cases_5 <= signal_mux_186;
        default:
            signal_cases_5 <= gnd;
        endcase
    end
    assign gnd = 1'b0;
    assign signal_mux_187 = signal_select_107 ? signal_cases_5 : gnd;
    assign read_done = signal_mux_187;
    assign signal_mux_188 = read_done ? read_value : signal_mux_185;
    assign signal_wire_142 = signal_mux_188;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            word <= signal_const_30;
        else
            word <= signal_wire_142;
    end
    assign signal_eq_232 = addr == signal_const;
    assign signal_mux_189 = signal_eq_232 ? stamp_pins_hi : word;
    assign signal_select_104 = signal_inst[8:1];
    always @* begin
        case (sm)
        2'b00:
            signal_cases_6 <= signal_select_104;
        default:
            signal_cases_6 <= cmd;
        endcase
    end
    assign signal_mux_190 = signal_select_107 ? signal_cases_6 : cmd;
    assign signal_wire_143 = signal_mux_190;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            cmd <= signal_const_289;
        else
            cmd <= signal_wire_143;
    end
    assign addr = cmd[6:0];
    assign signal_eq_233 = addr == signal_const_18;
    assign tx_word = signal_eq_233 ? rx_head : signal_mux_189;
    assign signal_select_105 = tx_word[15:8];
    assign signal_const_380 = 2'b01;
    always @* begin
        case (sm)
        2'b00:
            signal_cases_7 <= signal_const_380;
        2'b01:
            signal_cases_7 <= signal_const_382;
        2'b10:
            signal_cases_7 <= signal_const_380;
        default:
            signal_cases_7 <= signal_mux_191;
        endcase
    end
    assign signal_select_106 = signal_inst[10:10];
    assign signal_mux_191 = signal_select_106 ? signal_const_126 : sm;
    assign signal_select_107 = signal_inst[9:9];
    assign signal_mux_192 = signal_select_107 ? signal_cases_7 : signal_mux_191;
    assign signal_wire_144 = signal_mux_192;
    always @(posedge signal_wire_149) begin
        if (signal_wire_148)
            sm <= signal_const_126;
        else
            sm <= signal_wire_144;
    end
    assign signal_const_382 = 2'b10;
    assign signal_eq_234 = signal_const_382 == sm;
    assign signal_mux_193 = signal_eq_234 ? signal_select_73 : signal_select_105;
    assign signal_wire_145 = cs_n;
    assign signal_wire_146 = mosi;
    assign signal_wire_147 = sck;
    assign signal_wire_148 = clear;
    assign signal_wire_149 = clock;
    host_spi
        host_spi
        ( .clock(signal_wire_149),
          .clear(signal_wire_148),
          .sck(signal_wire_147),
          .mosi(signal_wire_146),
          .cs_n(signal_wire_145),
          .tx_byte(signal_mux_193),
          .miso(signal_inst[0:0]),
          .rx_byte(signal_inst[8:1]),
          .rx_valid(signal_inst[9:9]),
          .frame_start(signal_inst[10:10]),
          .frame_end(signal_inst[11:11]) );
    assign signal_select_108 = signal_inst[0:0];
    assign miso = signal_select_108;
    assign engines$config$side_set_count_0 = configs$0$side_set_count;
    assign engines$config$side_set_base_0 = configs$0$side_set_base;
    assign engines$config$side_set_pindirs_0 = configs$0$side_set_pindirs;
    assign engines$config$in_base_0 = configs$0$in_base;
    assign engines$config$in_count_0 = configs$0$in_count;
    assign engines$config$out_base_0 = configs$0$out_base;
    assign engines$config$out_count_0 = configs$0$out_count;
    assign engines$config$set_base_0 = configs$0$set_base;
    assign engines$config$set_count_0 = configs$0$set_count;
    assign engines$config$jmp_pin_0 = configs$0$jmp_pin;
    assign engines$config$capture_pin_0 = configs$0$capture_pin;
    assign engines$config$capture_rising_0 = configs$0$capture_rising;
    assign engines$config$in_shift_right_0 = configs$0$in_shift_right;
    assign engines$config$out_shift_right_0 = configs$0$out_shift_right;
    assign engines$config$autopush_0 = configs$0$autopush;
    assign engines$config$push_threshold_0 = configs$0$push_threshold;
    assign engines$config$autopull_0 = configs$0$autopull;
    assign engines$config$pull_threshold_0 = configs$0$pull_threshold;
    assign engines$config$crc_width_0 = configs$0$crc_width;
    assign engines$config$crc_poly_0 = configs$0$crc_poly;
    assign engines$config$crc_init_0 = configs$0$crc_init;
    assign engines$config$crc_reflect_0 = configs$0$crc_reflect;
    assign engines$config$stuff_threshold_0 = configs$0$stuff_threshold;
    assign engines$config$stuff_level_0 = configs$0$stuff_level;
    assign engines$config$wrap_bottom_0 = configs$0$wrap_bottom;
    assign engines$config$wrap_top_0 = configs$0$wrap_top;
    assign engines$config$period_fraction_0 = configs$0$period_fraction;
    assign engines$config$autopull_data_0 = configs$0$autopull_data;
    assign engines$config$manchester_0 = configs$0$manchester;
    assign engines$config$line_code_0 = configs$0$line_code;
    assign engines$config$route_0 = configs$0$route;
    assign engines$config$crc_poly_high_0 = configs$0$crc_poly_high;
    assign engines$config$crc_init_high_0 = configs$0$crc_init_high;
    assign engines$config$crc_complement_0 = configs$0$crc_complement;
    assign engines$start_0 = signal_and_128;
    assign engines$program_write$valid_0 = signal_and_125;
    assign engines$program_write$addr_0 = program_addr;
    assign engines$program_write$data_0 = value;
    assign engines$data_write$valid_0 = signal_and_123;
    assign engines$data_write$addr_0 = data_addr;
    assign engines$data_write$data_0 = value;
    assign engines$tx$valid_0 = signal_and_121;
    assign engines$tx$value_0 = value;
    assign engines$rx_pop_0 = signal_and_119;
    assign engines$clear_irq_0 = signal_and_117;
    assign engines$stop_0 = signal_and_114;
    assign engines$flush_0 = signal_and_111;
    assign engines$check_0 = signal_and_108;
    assign engines$config_written_0 = signal_and_105;
    assign engines$line_write$valid_0 = signal_and_103;
    assign engines$line_write$addr_0 = line_addr;
    assign engines$line_write$data_0 = value;
    assign engines$config$side_set_count_1 = configs$1$side_set_count;
    assign engines$config$side_set_base_1 = configs$1$side_set_base;
    assign engines$config$side_set_pindirs_1 = configs$1$side_set_pindirs;
    assign engines$config$in_base_1 = configs$1$in_base;
    assign engines$config$in_count_1 = configs$1$in_count;
    assign engines$config$out_base_1 = configs$1$out_base;
    assign engines$config$out_count_1 = configs$1$out_count;
    assign engines$config$set_base_1 = configs$1$set_base;
    assign engines$config$set_count_1 = configs$1$set_count;
    assign engines$config$jmp_pin_1 = configs$1$jmp_pin;
    assign engines$config$capture_pin_1 = configs$1$capture_pin;
    assign engines$config$capture_rising_1 = configs$1$capture_rising;
    assign engines$config$in_shift_right_1 = configs$1$in_shift_right;
    assign engines$config$out_shift_right_1 = configs$1$out_shift_right;
    assign engines$config$autopush_1 = configs$1$autopush;
    assign engines$config$push_threshold_1 = configs$1$push_threshold;
    assign engines$config$autopull_1 = configs$1$autopull;
    assign engines$config$pull_threshold_1 = configs$1$pull_threshold;
    assign engines$config$crc_width_1 = configs$1$crc_width;
    assign engines$config$crc_poly_1 = configs$1$crc_poly;
    assign engines$config$crc_init_1 = configs$1$crc_init;
    assign engines$config$crc_reflect_1 = configs$1$crc_reflect;
    assign engines$config$stuff_threshold_1 = configs$1$stuff_threshold;
    assign engines$config$stuff_level_1 = configs$1$stuff_level;
    assign engines$config$wrap_bottom_1 = configs$1$wrap_bottom;
    assign engines$config$wrap_top_1 = configs$1$wrap_top;
    assign engines$config$period_fraction_1 = configs$1$period_fraction;
    assign engines$config$autopull_data_1 = configs$1$autopull_data;
    assign engines$config$manchester_1 = configs$1$manchester;
    assign engines$config$line_code_1 = configs$1$line_code;
    assign engines$config$route_1 = configs$1$route;
    assign engines$config$crc_poly_high_1 = configs$1$crc_poly_high;
    assign engines$config$crc_init_high_1 = configs$1$crc_init_high;
    assign engines$config$crc_complement_1 = configs$1$crc_complement;
    assign engines$start_1 = signal_and_33;
    assign engines$program_write$valid_1 = signal_and_30;
    assign engines$program_write$addr_1 = program_addr;
    assign engines$program_write$data_1 = value;
    assign engines$data_write$valid_1 = signal_and_28;
    assign engines$data_write$addr_1 = data_addr;
    assign engines$data_write$data_1 = value;
    assign engines$tx$valid_1 = signal_and_26;
    assign engines$tx$value_1 = value;
    assign engines$rx_pop_1 = signal_and_24;
    assign engines$clear_irq_1 = signal_and_22;
    assign engines$stop_1 = signal_and_19;
    assign engines$flush_1 = signal_and_16;
    assign engines$check_1 = signal_and_13;
    assign engines$config_written_1 = signal_and_10;
    assign engines$line_write$valid_1 = signal_and_8;
    assign engines$line_write$addr_1 = line_addr;
    assign engines$line_write$data_1 = value;
    assign check_setup$base = check_base;
    assign check_setup$loaded$valid = signal_select_4;
    assign check_setup$loaded$value = check_loaded;
    assign check_setup$floor = signal_select_3;
    assign check_setup$single_edge = signal_select_2;
    assign start_all = signal_and_6;
    assign frame$arm = signal_reg;
    assign frame$base = frame_base;
    assign frame$fifty = frame_fifty;
    assign frame_pin = frame_pin_0;
    assign frame_usb = frame_usb_0;
    assign frame_owner = frame_owner_0;
    assign stamps$mask = stamp_mask;
    assign stamps$engine = stamp_engine;
    assign stamps$flush = signal_or;
    assign stamps$pop = signal_and;

endmodule
module both_edges (
    clock,
    clear,
    falling_clear,
    pad,
    samples
);

    input clock;
    input clear;
    input falling_clear;
    input pad;
    output [1:0] samples;

    wire signal_const;
    wire signal_wire;
    reg signal_reg;
    reg signal_reg_1;
    reg fell;
    wire signal_wire_1;
    wire signal_wire_2;
    wire signal_wire_3;
    reg signal_reg_2;
    reg rising;
    wire [1:0] signal_cat;
    assign signal_const = 1'b0;
    assign signal_wire = falling_clear;
    always @(negedge signal_wire_2) begin
        if (signal_wire)
            signal_reg <= signal_const;
        else
            signal_reg <= signal_wire_3;
    end
    always @(negedge signal_wire_2) begin
        if (signal_wire)
            signal_reg_1 <= signal_const;
        else
            signal_reg_1 <= signal_reg;
    end
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            fell <= signal_const;
        else
            fell <= signal_reg_1;
    end
    assign signal_wire_1 = clear;
    assign signal_wire_2 = clock;
    assign signal_wire_3 = pad;
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            signal_reg_2 <= signal_const;
        else
            signal_reg_2 <= signal_wire_3;
    end
    always @(posedge signal_wire_2) begin
        if (signal_wire_1)
            rising <= signal_const;
        else
            rising <= signal_reg_2;
    end
    assign signal_cat = { rising,
                          fell };
    assign samples = signal_cat;

endmodule
module top (
    clk,
    rst_n,
    ui_in,
    uio_in,
    ena,
    uo_out,
    uio_out,
    uio_oe
);

    input clk;
    input rst_n;
    input [7:0] ui_in;
    input [7:0] uio_in;
    input ena;
    output [7:0] uo_out;
    output [7:0] uio_out;
    output [7:0] uio_oe;

    wire [19:0] signal_select;
    wire [7:0] signal_select_1;
    wire [7:0] signal_select_2;
    wire signal_select_3;
    wire signal_select_4;
    wire signal_select_5;
    wire signal_select_6;
    wire [19:0] signal_select_7;
    wire signal_select_8;
    wire signal_select_9;
    wire signal_select_10;
    wire [8:0] signal_select_11;
    wire signal_select_12;
    wire signal_select_13;
    wire signal_select_14;
    wire signal_select_15;
    wire signal_select_16;
    wire signal_select_17;
    wire signal_select_18;
    wire signal_select_19;
    wire signal_select_20;
    wire signal_select_21;
    wire signal_select_22;
    wire signal_select_23;
    wire signal_select_24;
    wire signal_select_25;
    wire signal_select_26;
    wire signal_select_27;
    wire signal_select_28;
    wire signal_select_29;
    wire signal_select_30;
    wire signal_select_31;
    wire signal_select_32;
    wire [4:0] signal_const;
    wire [4:0] signal_add;
    reg signal_mux;
    wire signal_not;
    wire [1:0] signal_inst;
    wire [1:0] signal_wire;
    wire signal_select_33;
    wire signal_select_34;
    wire signal_select_35;
    wire signal_select_36;
    wire signal_select_37;
    wire signal_select_38;
    wire signal_select_39;
    wire signal_select_40;
    wire signal_select_41;
    wire signal_select_42;
    wire signal_select_43;
    wire signal_select_44;
    wire signal_select_45;
    wire signal_select_46;
    wire signal_select_47;
    wire signal_select_48;
    wire signal_select_49;
    wire signal_select_50;
    wire signal_select_51;
    wire [4:0] signal_select_52;
    wire [6:0] signal_const_1;
    wire [19:0] signal_cat;
    wire signal_select_53;
    wire [4:0] signal_select_54;
    wire [4:0] frame_pin;
    reg signal_mux_1;
    reg reset_late;
    wire signal_not_1;
    wire [1:0] signal_inst_1;
    wire [1:0] signal_wire_1;
    wire signal_select_55;
    wire signal_select_56;
    wire signal_select_57;
    wire [15:0] signal_select_58;
    wire signal_select_59;
    wire [8:0] signal_select_60;
    wire [4:0] signal_const_2;
    wire [4:0] signal_select_61;
    reg [4:0] ui_meta;
    reg [4:0] ui_sync;
    wire [7:0] signal_const_5;
    wire [7:0] signal_wire_2;
    reg [7:0] uio_meta;
    reg [7:0] uio_sync;
    wire [19:0] inputs;
    wire [15:0] signal_select_62;
    wire [4:0] signal_select_63;
    wire signal_select_64;
    wire signal_select_65;
    wire signal_select_66;
    wire signal_select_67;
    wire signal_select_68;
    wire signal_select_69;
    wire signal_select_70;
    wire [15:0] signal_select_71;
    wire signal_select_72;
    wire [15:0] signal_select_73;
    wire [8:0] signal_select_74;
    wire signal_select_75;
    wire [15:0] signal_select_76;
    wire [8:0] signal_select_77;
    wire signal_select_78;
    wire signal_select_79;
    wire signal_select_80;
    wire [15:0] signal_select_81;
    wire [15:0] signal_select_82;
    wire signal_select_83;
    wire signal_select_84;
    wire signal_select_85;
    wire signal_select_86;
    wire [15:0] signal_select_87;
    wire [8:0] signal_select_88;
    wire [8:0] signal_select_89;
    wire signal_select_90;
    wire [4:0] signal_select_91;
    wire signal_select_92;
    wire [15:0] signal_select_93;
    wire [15:0] signal_select_94;
    wire [5:0] signal_select_95;
    wire [4:0] signal_select_96;
    wire signal_select_97;
    wire [4:0] signal_select_98;
    wire signal_select_99;
    wire signal_select_100;
    wire signal_select_101;
    wire signal_select_102;
    wire [4:0] signal_select_103;
    wire [4:0] signal_select_104;
    wire [2:0] signal_select_105;
    wire [4:0] signal_select_106;
    wire [4:0] signal_select_107;
    wire [4:0] signal_select_108;
    wire [4:0] signal_select_109;
    wire [4:0] signal_select_110;
    wire signal_select_111;
    wire [4:0] signal_select_112;
    wire [1:0] signal_select_113;
    wire [15:0] signal_select_114;
    wire [4:0] signal_select_115;
    wire signal_select_116;
    wire signal_select_117;
    wire signal_select_118;
    wire signal_select_119;
    wire signal_select_120;
    wire signal_select_121;
    wire signal_select_122;
    wire [15:0] signal_select_123;
    wire signal_select_124;
    wire [15:0] signal_select_125;
    wire [8:0] signal_select_126;
    wire signal_select_127;
    wire [15:0] signal_select_128;
    wire [8:0] signal_select_129;
    wire signal_select_130;
    wire signal_select_131;
    wire signal_select_132;
    wire [15:0] signal_select_133;
    wire [15:0] signal_select_134;
    wire signal_select_135;
    wire signal_select_136;
    wire signal_select_137;
    wire signal_select_138;
    wire [15:0] signal_select_139;
    wire [8:0] signal_select_140;
    wire [8:0] signal_select_141;
    wire signal_select_142;
    wire [4:0] signal_select_143;
    wire signal_select_144;
    wire [15:0] signal_select_145;
    wire [15:0] signal_select_146;
    wire [5:0] signal_select_147;
    wire [4:0] signal_select_148;
    wire signal_select_149;
    wire [4:0] signal_select_150;
    wire signal_select_151;
    wire signal_select_152;
    wire signal_select_153;
    wire signal_select_154;
    wire [4:0] signal_select_155;
    wire [4:0] signal_select_156;
    wire [2:0] signal_select_157;
    wire [4:0] signal_select_158;
    wire [4:0] signal_select_159;
    wire [4:0] signal_select_160;
    wire [4:0] signal_select_161;
    wire [4:0] signal_select_162;
    wire signal_select_163;
    wire [4:0] signal_select_164;
    wire signal_select_165;
    wire signal_wire_3;
    wire [2:0] signal_select_166;
    wire [2:0] signal_wire_4;
    wire [19:0] signal_select_167;
    wire [19:0] signal_wire_5;
    wire [23:0] signal_select_168;
    wire [23:0] signal_wire_6;
    wire signal_select_169;
    wire signal_wire_7;
    wire signal_select_170;
    wire signal_wire_8;
    wire signal_select_171;
    wire signal_wire_9;
    wire signal_select_172;
    wire signal_wire_10;
    wire signal_select_173;
    wire signal_wire_11;
    wire signal_select_174;
    wire signal_wire_12;
    wire signal_select_175;
    wire signal_wire_13;
    wire signal_select_176;
    wire signal_wire_14;
    wire signal_select_177;
    wire signal_wire_15;
    wire signal_select_178;
    wire signal_wire_16;
    wire [9:0] signal_select_179;
    wire [9:0] signal_wire_17;
    wire signal_select_180;
    wire signal_wire_18;
    wire signal_select_181;
    wire signal_wire_19;
    wire signal_select_182;
    wire signal_wire_20;
    wire signal_select_183;
    wire signal_wire_21;
    wire signal_select_184;
    wire signal_wire_22;
    wire signal_select_185;
    wire signal_wire_23;
    wire [9:0] signal_select_186;
    wire [9:0] signal_wire_24;
    wire [4:0] signal_select_187;
    wire [4:0] signal_wire_25;
    wire [9:0] signal_select_188;
    wire [9:0] signal_wire_26;
    wire signal_select_189;
    wire signal_wire_27;
    wire signal_select_190;
    wire signal_wire_28;
    wire [4:0] signal_select_191;
    wire [4:0] signal_wire_29;
    wire [9:0] signal_select_192;
    wire [9:0] signal_wire_30;
    wire signal_select_193;
    wire signal_wire_31;
    wire signal_select_194;
    wire signal_wire_32;
    wire signal_select_195;
    wire signal_wire_33;
    wire signal_select_196;
    wire signal_wire_34;
    wire [15:0] signal_select_197;
    wire [15:0] signal_wire_35;
    wire [3:0] signal_select_198;
    wire [3:0] signal_wire_36;
    wire [3:0] signal_select_199;
    wire [3:0] signal_wire_37;
    wire signal_select_200;
    wire signal_wire_38;
    wire signal_select_201;
    wire signal_wire_39;
    wire signal_select_202;
    wire signal_wire_40;
    wire signal_select_203;
    wire signal_wire_41;
    wire signal_select_204;
    wire signal_wire_42;
    wire signal_select_205;
    wire signal_wire_43;
    wire signal_select_206;
    wire signal_wire_44;
    wire [23:0] signal_select_207;
    wire [23:0] signal_wire_45;
    wire [23:0] signal_select_208;
    wire [23:0] signal_wire_46;
    wire [8:0] signal_select_209;
    wire [8:0] signal_wire_47;
    wire signal_select_210;
    wire signal_wire_48;
    wire signal_select_211;
    wire signal_wire_49;
    wire [15:0] signal_select_212;
    wire [15:0] signal_wire_50;
    wire [3:0] signal_select_213;
    wire [3:0] signal_wire_51;
    wire [3:0] signal_select_214;
    wire [3:0] signal_wire_52;
    wire signal_select_215;
    wire signal_wire_53;
    wire signal_select_216;
    wire signal_wire_54;
    wire signal_select_217;
    wire signal_wire_55;
    wire signal_select_218;
    wire signal_wire_56;
    wire signal_select_219;
    wire signal_wire_57;
    wire signal_select_220;
    wire signal_wire_58;
    wire signal_select_221;
    wire signal_wire_59;
    wire [23:0] signal_select_222;
    wire [23:0] signal_wire_60;
    wire [23:0] signal_select_223;
    wire [23:0] signal_wire_61;
    wire [8:0] signal_select_224;
    wire [8:0] signal_wire_62;
    wire signal_select_225;
    wire signal_select_226;
    wire [7:0] signal_wire_63;
    wire signal_select_227;
    wire [620:0] signal_inst_2;
    wire [1:0] signal_select_228;
    wire signal_const_7;
    wire signal_wire_64;
    wire signal_not_2;
    wire vdd;
    reg reset_meta;
    reg reset_done;
    wire signal_not_3;
    wire signal_wire_65;
    wire [1101:0] signal_inst_3;
    wire [19:0] signal_select_229;
    wire [6:0] signal_select_230;
    wire [7:0] signal_cat_1;
    assign signal_select = signal_inst_3[979:960];
    assign signal_select_1 = signal_select[19:12];
    assign signal_select_2 = signal_select_229[19:12];
    assign signal_select_3 = signal_inst_2[0:0];
    assign signal_select_4 = signal_inst_2[620:620];
    assign signal_select_5 = signal_inst_2[619:619];
    assign signal_select_6 = signal_inst_2[618:618];
    assign signal_select_7 = signal_inst_2[617:598];
    assign signal_select_8 = signal_inst_2[597:597];
    assign signal_select_9 = signal_inst_2[596:596];
    assign signal_select_10 = signal_inst_2[590:590];
    assign signal_select_11 = signal_inst_2[589:581];
    assign signal_select_12 = signal_inst_2[580:580];
    assign signal_select_13 = signal_cat[19:19];
    assign signal_select_14 = signal_cat[18:18];
    assign signal_select_15 = signal_cat[17:17];
    assign signal_select_16 = signal_cat[16:16];
    assign signal_select_17 = signal_cat[15:15];
    assign signal_select_18 = signal_cat[14:14];
    assign signal_select_19 = signal_cat[13:13];
    assign signal_select_20 = signal_cat[12:12];
    assign signal_select_21 = signal_cat[11:11];
    assign signal_select_22 = signal_cat[10:10];
    assign signal_select_23 = signal_cat[9:9];
    assign signal_select_24 = signal_cat[8:8];
    assign signal_select_25 = signal_cat[7:7];
    assign signal_select_26 = signal_cat[6:6];
    assign signal_select_27 = signal_cat[5:5];
    assign signal_select_28 = signal_cat[4:4];
    assign signal_select_29 = signal_cat[3:3];
    assign signal_select_30 = signal_cat[2:2];
    assign signal_select_31 = signal_cat[1:1];
    assign signal_select_32 = signal_cat[0:0];
    assign signal_const = 5'b00001;
    assign signal_add = frame_pin + signal_const;
    always @* begin
        case (signal_add)
        0:
            signal_mux <= signal_select_32;
        1:
            signal_mux <= signal_select_31;
        2:
            signal_mux <= signal_select_30;
        3:
            signal_mux <= signal_select_29;
        4:
            signal_mux <= signal_select_28;
        5:
            signal_mux <= signal_select_27;
        6:
            signal_mux <= signal_select_26;
        7:
            signal_mux <= signal_select_25;
        8:
            signal_mux <= signal_select_24;
        9:
            signal_mux <= signal_select_23;
        10:
            signal_mux <= signal_select_22;
        11:
            signal_mux <= signal_select_21;
        12:
            signal_mux <= signal_select_20;
        13:
            signal_mux <= signal_select_19;
        14:
            signal_mux <= signal_select_18;
        15:
            signal_mux <= signal_select_17;
        16:
            signal_mux <= signal_select_16;
        17:
            signal_mux <= signal_select_15;
        18:
            signal_mux <= signal_select_14;
        default:
            signal_mux <= signal_select_13;
        endcase
    end
    assign signal_not = ~ reset_late;
    both_edges
        both_edges_1
        ( .clock(signal_wire_65),
          .clear(signal_not_3),
          .falling_clear(signal_not),
          .pad(signal_mux),
          .samples(signal_inst[1:0]) );
    assign signal_wire = signal_inst;
    assign signal_select_33 = signal_cat[19:19];
    assign signal_select_34 = signal_cat[18:18];
    assign signal_select_35 = signal_cat[17:17];
    assign signal_select_36 = signal_cat[16:16];
    assign signal_select_37 = signal_cat[15:15];
    assign signal_select_38 = signal_cat[14:14];
    assign signal_select_39 = signal_cat[13:13];
    assign signal_select_40 = signal_cat[12:12];
    assign signal_select_41 = signal_cat[11:11];
    assign signal_select_42 = signal_cat[10:10];
    assign signal_select_43 = signal_cat[9:9];
    assign signal_select_44 = signal_cat[8:8];
    assign signal_select_45 = signal_cat[7:7];
    assign signal_select_46 = signal_cat[6:6];
    assign signal_select_47 = signal_cat[5:5];
    assign signal_select_48 = signal_cat[4:4];
    assign signal_select_49 = signal_cat[3:3];
    assign signal_select_50 = signal_cat[2:2];
    assign signal_select_51 = signal_cat[1:1];
    assign signal_select_52 = signal_wire_63[7:3];
    assign signal_const_1 = 7'b0000000;
    assign signal_cat = { signal_wire_2,
                          signal_const_1,
                          signal_select_52 };
    assign signal_select_53 = signal_cat[0:0];
    assign signal_select_54 = signal_inst_2[595:591];
    assign frame_pin = signal_select_54;
    always @* begin
        case (frame_pin)
        0:
            signal_mux_1 <= signal_select_53;
        1:
            signal_mux_1 <= signal_select_51;
        2:
            signal_mux_1 <= signal_select_50;
        3:
            signal_mux_1 <= signal_select_49;
        4:
            signal_mux_1 <= signal_select_48;
        5:
            signal_mux_1 <= signal_select_47;
        6:
            signal_mux_1 <= signal_select_46;
        7:
            signal_mux_1 <= signal_select_45;
        8:
            signal_mux_1 <= signal_select_44;
        9:
            signal_mux_1 <= signal_select_43;
        10:
            signal_mux_1 <= signal_select_42;
        11:
            signal_mux_1 <= signal_select_41;
        12:
            signal_mux_1 <= signal_select_40;
        13:
            signal_mux_1 <= signal_select_39;
        14:
            signal_mux_1 <= signal_select_38;
        15:
            signal_mux_1 <= signal_select_37;
        16:
            signal_mux_1 <= signal_select_36;
        17:
            signal_mux_1 <= signal_select_35;
        18:
            signal_mux_1 <= signal_select_34;
        default:
            signal_mux_1 <= signal_select_33;
        endcase
    end
    always @(posedge signal_wire_65) begin
        reset_late <= reset_done;
    end
    assign signal_not_1 = ~ reset_late;
    both_edges
        both_edges
        ( .clock(signal_wire_65),
          .clear(signal_not_3),
          .falling_clear(signal_not_1),
          .pad(signal_mux_1),
          .samples(signal_inst_1[1:0]) );
    assign signal_wire_1 = signal_inst_1;
    assign signal_select_55 = signal_inst_2[579:579];
    assign signal_select_56 = signal_inst_2[578:578];
    assign signal_select_57 = signal_inst_2[577:577];
    assign signal_select_58 = signal_inst_2[576:561];
    assign signal_select_59 = signal_inst_2[560:560];
    assign signal_select_60 = signal_inst_2[559:551];
    assign signal_const_2 = 5'b00000;
    assign signal_select_61 = signal_wire_63[7:3];
    always @(posedge signal_wire_65) begin
        if (signal_not_3)
            ui_meta <= signal_const_2;
        else
            ui_meta <= signal_select_61;
    end
    always @(posedge signal_wire_65) begin
        if (signal_not_3)
            ui_sync <= signal_const_2;
        else
            ui_sync <= ui_meta;
    end
    assign signal_const_5 = 8'b00000000;
    assign signal_wire_2 = uio_in;
    always @(posedge signal_wire_65) begin
        if (signal_not_3)
            uio_meta <= signal_const_5;
        else
            uio_meta <= signal_wire_2;
    end
    always @(posedge signal_wire_65) begin
        if (signal_not_3)
            uio_sync <= signal_const_5;
        else
            uio_sync <= uio_meta;
    end
    assign inputs = { uio_sync,
                      signal_const_1,
                      ui_sync };
    assign signal_select_62 = signal_inst_2[550:535];
    assign signal_select_63 = signal_inst_2[534:530];
    assign signal_select_64 = signal_inst_2[529:529];
    assign signal_select_65 = signal_inst_2[528:528];
    assign signal_select_66 = signal_inst_2[527:527];
    assign signal_select_67 = signal_inst_2[526:526];
    assign signal_select_68 = signal_inst_2[525:525];
    assign signal_select_69 = signal_inst_2[524:524];
    assign signal_select_70 = signal_inst_2[523:523];
    assign signal_select_71 = signal_inst_2[522:507];
    assign signal_select_72 = signal_inst_2[506:506];
    assign signal_select_73 = signal_inst_2[505:490];
    assign signal_select_74 = signal_inst_2[489:481];
    assign signal_select_75 = signal_inst_2[480:480];
    assign signal_select_76 = signal_inst_2[479:464];
    assign signal_select_77 = signal_inst_2[463:455];
    assign signal_select_78 = signal_inst_2[454:454];
    assign signal_select_79 = signal_inst_2[453:453];
    assign signal_select_80 = signal_inst_2[452:452];
    assign signal_select_81 = signal_inst_2[451:436];
    assign signal_select_82 = signal_inst_2[435:420];
    assign signal_select_83 = signal_inst_2[419:419];
    assign signal_select_84 = signal_inst_2[418:418];
    assign signal_select_85 = signal_inst_2[417:417];
    assign signal_select_86 = signal_inst_2[416:416];
    assign signal_select_87 = signal_inst_2[415:400];
    assign signal_select_88 = signal_inst_2[399:391];
    assign signal_select_89 = signal_inst_2[390:382];
    assign signal_select_90 = signal_inst_2[381:381];
    assign signal_select_91 = signal_inst_2[380:376];
    assign signal_select_92 = signal_inst_2[375:375];
    assign signal_select_93 = signal_inst_2[374:359];
    assign signal_select_94 = signal_inst_2[358:343];
    assign signal_select_95 = signal_inst_2[342:337];
    assign signal_select_96 = signal_inst_2[336:332];
    assign signal_select_97 = signal_inst_2[331:331];
    assign signal_select_98 = signal_inst_2[330:326];
    assign signal_select_99 = signal_inst_2[325:325];
    assign signal_select_100 = signal_inst_2[324:324];
    assign signal_select_101 = signal_inst_2[323:323];
    assign signal_select_102 = signal_inst_2[322:322];
    assign signal_select_103 = signal_inst_2[321:317];
    assign signal_select_104 = signal_inst_2[316:312];
    assign signal_select_105 = signal_inst_2[311:309];
    assign signal_select_106 = signal_inst_2[308:304];
    assign signal_select_107 = signal_inst_2[303:299];
    assign signal_select_108 = signal_inst_2[298:294];
    assign signal_select_109 = signal_inst_2[293:289];
    assign signal_select_110 = signal_inst_2[288:284];
    assign signal_select_111 = signal_inst_2[283:283];
    assign signal_select_112 = signal_inst_2[282:278];
    assign signal_select_113 = signal_inst_2[277:276];
    assign signal_select_114 = signal_inst_2[275:260];
    assign signal_select_115 = signal_inst_2[259:255];
    assign signal_select_116 = signal_inst_2[254:254];
    assign signal_select_117 = signal_inst_2[253:253];
    assign signal_select_118 = signal_inst_2[252:252];
    assign signal_select_119 = signal_inst_2[251:251];
    assign signal_select_120 = signal_inst_2[250:250];
    assign signal_select_121 = signal_inst_2[249:249];
    assign signal_select_122 = signal_inst_2[248:248];
    assign signal_select_123 = signal_inst_2[247:232];
    assign signal_select_124 = signal_inst_2[231:231];
    assign signal_select_125 = signal_inst_2[230:215];
    assign signal_select_126 = signal_inst_2[214:206];
    assign signal_select_127 = signal_inst_2[205:205];
    assign signal_select_128 = signal_inst_2[204:189];
    assign signal_select_129 = signal_inst_2[188:180];
    assign signal_select_130 = signal_inst_2[179:179];
    assign signal_select_131 = signal_inst_2[178:178];
    assign signal_select_132 = signal_inst_2[177:177];
    assign signal_select_133 = signal_inst_2[176:161];
    assign signal_select_134 = signal_inst_2[160:145];
    assign signal_select_135 = signal_inst_2[144:144];
    assign signal_select_136 = signal_inst_2[143:143];
    assign signal_select_137 = signal_inst_2[142:142];
    assign signal_select_138 = signal_inst_2[141:141];
    assign signal_select_139 = signal_inst_2[140:125];
    assign signal_select_140 = signal_inst_2[124:116];
    assign signal_select_141 = signal_inst_2[115:107];
    assign signal_select_142 = signal_inst_2[106:106];
    assign signal_select_143 = signal_inst_2[105:101];
    assign signal_select_144 = signal_inst_2[100:100];
    assign signal_select_145 = signal_inst_2[99:84];
    assign signal_select_146 = signal_inst_2[83:68];
    assign signal_select_147 = signal_inst_2[67:62];
    assign signal_select_148 = signal_inst_2[61:57];
    assign signal_select_149 = signal_inst_2[56:56];
    assign signal_select_150 = signal_inst_2[55:51];
    assign signal_select_151 = signal_inst_2[50:50];
    assign signal_select_152 = signal_inst_2[49:49];
    assign signal_select_153 = signal_inst_2[48:48];
    assign signal_select_154 = signal_inst_2[47:47];
    assign signal_select_155 = signal_inst_2[46:42];
    assign signal_select_156 = signal_inst_2[41:37];
    assign signal_select_157 = signal_inst_2[36:34];
    assign signal_select_158 = signal_inst_2[33:29];
    assign signal_select_159 = signal_inst_2[28:24];
    assign signal_select_160 = signal_inst_2[23:19];
    assign signal_select_161 = signal_inst_2[18:14];
    assign signal_select_162 = signal_inst_2[13:9];
    assign signal_select_163 = signal_inst_2[8:8];
    assign signal_select_164 = signal_inst_2[7:3];
    assign signal_select_165 = signal_inst_3[1101:1101];
    assign signal_wire_3 = signal_select_165;
    assign signal_select_166 = signal_inst_3[1100:1098];
    assign signal_wire_4 = signal_select_166;
    assign signal_select_167 = signal_inst_3[1097:1078];
    assign signal_wire_5 = signal_select_167;
    assign signal_select_168 = signal_inst_3[1077:1054];
    assign signal_wire_6 = signal_select_168;
    assign signal_select_169 = signal_inst_3[1053:1053];
    assign signal_wire_7 = signal_select_169;
    assign signal_select_170 = signal_inst_3[1052:1052];
    assign signal_wire_8 = signal_select_170;
    assign signal_select_171 = signal_inst_3[1051:1051];
    assign signal_wire_9 = signal_select_171;
    assign signal_select_172 = signal_inst_3[1050:1050];
    assign signal_wire_10 = signal_select_172;
    assign signal_select_173 = signal_inst_3[1049:1049];
    assign signal_wire_11 = signal_select_173;
    assign signal_select_174 = signal_inst_3[1048:1048];
    assign signal_wire_12 = signal_select_174;
    assign signal_select_175 = signal_inst_3[1047:1047];
    assign signal_wire_13 = signal_select_175;
    assign signal_select_176 = signal_inst_3[1046:1046];
    assign signal_wire_14 = signal_select_176;
    assign signal_select_177 = signal_inst_3[1045:1045];
    assign signal_wire_15 = signal_select_177;
    assign signal_select_178 = signal_inst_3[1044:1044];
    assign signal_wire_16 = signal_select_178;
    assign signal_select_179 = signal_inst_3[1043:1034];
    assign signal_wire_17 = signal_select_179;
    assign signal_select_180 = signal_inst_3[1033:1033];
    assign signal_wire_18 = signal_select_180;
    assign signal_select_181 = signal_inst_3[1032:1032];
    assign signal_wire_19 = signal_select_181;
    assign signal_select_182 = signal_inst_3[1031:1031];
    assign signal_wire_20 = signal_select_182;
    assign signal_select_183 = signal_inst_3[1030:1030];
    assign signal_wire_21 = signal_select_183;
    assign signal_select_184 = signal_inst_3[1029:1029];
    assign signal_wire_22 = signal_select_184;
    assign signal_select_185 = signal_inst_3[1028:1028];
    assign signal_wire_23 = signal_select_185;
    assign signal_select_186 = signal_inst_3[1027:1018];
    assign signal_wire_24 = signal_select_186;
    assign signal_select_187 = signal_inst_3[1013:1009];
    assign signal_wire_25 = signal_select_187;
    assign signal_select_188 = signal_inst_3[1008:999];
    assign signal_wire_26 = signal_select_188;
    assign signal_select_189 = signal_inst_3[998:998];
    assign signal_wire_27 = signal_select_189;
    assign signal_select_190 = signal_inst_3[997:997];
    assign signal_wire_28 = signal_select_190;
    assign signal_select_191 = signal_inst_3[996:992];
    assign signal_wire_29 = signal_select_191;
    assign signal_select_192 = signal_inst_3[991:982];
    assign signal_wire_30 = signal_select_192;
    assign signal_select_193 = signal_inst_3[981:981];
    assign signal_wire_31 = signal_select_193;
    assign signal_select_194 = signal_inst_3[980:980];
    assign signal_wire_32 = signal_select_194;
    assign signal_select_195 = signal_inst_3[1017:1017];
    assign signal_wire_33 = signal_select_195;
    assign signal_select_196 = signal_inst_3[1015:1015];
    assign signal_wire_34 = signal_select_196;
    assign signal_select_197 = signal_inst_3[777:762];
    assign signal_wire_35 = signal_select_197;
    assign signal_select_198 = signal_inst_3[761:758];
    assign signal_wire_36 = signal_select_198;
    assign signal_select_199 = signal_inst_3[757:754];
    assign signal_wire_37 = signal_select_199;
    assign signal_select_200 = signal_inst_3[727:727];
    assign signal_wire_38 = signal_select_200;
    assign signal_select_201 = signal_inst_3[726:726];
    assign signal_wire_39 = signal_select_201;
    assign signal_select_202 = signal_inst_3[725:725];
    assign signal_wire_40 = signal_select_202;
    assign signal_select_203 = signal_inst_3[724:724];
    assign signal_wire_41 = signal_select_203;
    assign signal_select_204 = signal_inst_3[723:723];
    assign signal_wire_42 = signal_select_204;
    assign signal_select_205 = signal_inst_3[722:722];
    assign signal_wire_43 = signal_select_205;
    assign signal_select_206 = signal_inst_3[720:720];
    assign signal_wire_44 = signal_select_206;
    assign signal_select_207 = signal_inst_3[752:729];
    assign signal_wire_45 = signal_select_207;
    assign signal_select_208 = signal_inst_3[714:691];
    assign signal_wire_46 = signal_select_208;
    assign signal_select_209 = signal_inst_3[542:534];
    assign signal_wire_47 = signal_select_209;
    assign signal_select_210 = signal_inst_3[1016:1016];
    assign signal_wire_48 = signal_select_210;
    assign signal_select_211 = signal_inst_3[1014:1014];
    assign signal_wire_49 = signal_select_211;
    assign signal_select_212 = signal_inst_3[307:292];
    assign signal_wire_50 = signal_select_212;
    assign signal_select_213 = signal_inst_3[291:288];
    assign signal_wire_51 = signal_select_213;
    assign signal_select_214 = signal_inst_3[287:284];
    assign signal_wire_52 = signal_select_214;
    assign signal_select_215 = signal_inst_3[257:257];
    assign signal_wire_53 = signal_select_215;
    assign signal_select_216 = signal_inst_3[256:256];
    assign signal_wire_54 = signal_select_216;
    assign signal_select_217 = signal_inst_3[255:255];
    assign signal_wire_55 = signal_select_217;
    assign signal_select_218 = signal_inst_3[254:254];
    assign signal_wire_56 = signal_select_218;
    assign signal_select_219 = signal_inst_3[253:253];
    assign signal_wire_57 = signal_select_219;
    assign signal_select_220 = signal_inst_3[252:252];
    assign signal_wire_58 = signal_select_220;
    assign signal_select_221 = signal_inst_3[250:250];
    assign signal_wire_59 = signal_select_221;
    assign signal_select_222 = signal_inst_3[282:259];
    assign signal_wire_60 = signal_select_222;
    assign signal_select_223 = signal_inst_3[244:221];
    assign signal_wire_61 = signal_select_223;
    assign signal_select_224 = signal_inst_3[72:64];
    assign signal_wire_62 = signal_select_224;
    assign signal_select_225 = signal_wire_63[2:2];
    assign signal_select_226 = signal_wire_63[1:1];
    assign signal_wire_63 = ui_in;
    assign signal_select_227 = signal_wire_63[0:0];
    host_port
        host_port
        ( .clock(signal_wire_65),
          .clear(signal_not_3),
          .sck(signal_select_227),
          .mosi(signal_select_226),
          .cs_n(signal_select_225),
          .status$pc_0(signal_wire_62),
          .status$now_0(signal_wire_61),
          .status$capture_0(signal_wire_60),
          .status$halted_0(signal_wire_59),
          .status$irq_0(signal_wire_58),
          .status$fault$underflow_0(signal_wire_57),
          .status$fault$overflow_0(signal_wire_56),
          .status$fault$missed_deadline_0(signal_wire_55),
          .status$fault$decode_0(signal_wire_54),
          .status$fault$assumption_0(signal_wire_53),
          .status$tx_level_0(signal_wire_52),
          .status$rx_level_0(signal_wire_51),
          .status$rx_head_0(signal_wire_50),
          .status$certified_0(signal_wire_49),
          .status$refused_0(signal_wire_48),
          .status$pc_1(signal_wire_47),
          .status$now_1(signal_wire_46),
          .status$capture_1(signal_wire_45),
          .status$halted_1(signal_wire_44),
          .status$irq_1(signal_wire_43),
          .status$fault$underflow_1(signal_wire_42),
          .status$fault$overflow_1(signal_wire_41),
          .status$fault$missed_deadline_1(signal_wire_40),
          .status$fault$decode_1(signal_wire_39),
          .status$fault$assumption_1(signal_wire_38),
          .status$tx_level_1(signal_wire_37),
          .status$rx_level_1(signal_wire_36),
          .status$rx_head_1(signal_wire_35),
          .status$certified_1(signal_wire_34),
          .status$refused_1(signal_wire_33),
          .check$busy_0(signal_wire_32),
          .check$accepted_0(signal_wire_31),
          .check$reject_pc_0(signal_wire_30),
          .check$reason_0(signal_wire_29),
          .check$busy_1(signal_wire_28),
          .check$accepted_1(signal_wire_27),
          .check$reject_pc_1(signal_wire_26),
          .check$reason_1(signal_wire_25),
          .frame$words(signal_wire_24),
          .frame$finished(signal_wire_23),
          .frame$fcs_ok(signal_wire_22),
          .frame$half(signal_wire_21),
          .frame$dropped(signal_wire_20),
          .frame$receiving(signal_wire_19),
          .frame$armed(signal_wire_18),
          .usb$words(signal_wire_17),
          .usb$finished(signal_wire_16),
          .usb$crc5_ok(signal_wire_15),
          .usb$crc16_ok(signal_wire_14),
          .usb$good(signal_wire_13),
          .usb$half(signal_wire_12),
          .usb$aligned(signal_wire_11),
          .usb$stuff_error(signal_wire_10),
          .usb$dropped(signal_wire_9),
          .usb$receiving(signal_wire_8),
          .usb$armed(signal_wire_7),
          .stamps$head$time(signal_wire_6),
          .stamps$head$pins(signal_wire_5),
          .stamps$level(signal_wire_4),
          .stamps$lost(signal_wire_3),
          .miso(signal_inst_2[0:0]),
          .engines$config$side_set_count_0(signal_inst_2[2:1]),
          .engines$config$side_set_base_0(signal_inst_2[7:3]),
          .engines$config$side_set_pindirs_0(signal_inst_2[8:8]),
          .engines$config$in_base_0(signal_inst_2[13:9]),
          .engines$config$in_count_0(signal_inst_2[18:14]),
          .engines$config$out_base_0(signal_inst_2[23:19]),
          .engines$config$out_count_0(signal_inst_2[28:24]),
          .engines$config$set_base_0(signal_inst_2[33:29]),
          .engines$config$set_count_0(signal_inst_2[36:34]),
          .engines$config$jmp_pin_0(signal_inst_2[41:37]),
          .engines$config$capture_pin_0(signal_inst_2[46:42]),
          .engines$config$capture_rising_0(signal_inst_2[47:47]),
          .engines$config$in_shift_right_0(signal_inst_2[48:48]),
          .engines$config$out_shift_right_0(signal_inst_2[49:49]),
          .engines$config$autopush_0(signal_inst_2[50:50]),
          .engines$config$push_threshold_0(signal_inst_2[55:51]),
          .engines$config$autopull_0(signal_inst_2[56:56]),
          .engines$config$pull_threshold_0(signal_inst_2[61:57]),
          .engines$config$crc_width_0(signal_inst_2[67:62]),
          .engines$config$crc_poly_0(signal_inst_2[83:68]),
          .engines$config$crc_init_0(signal_inst_2[99:84]),
          .engines$config$crc_reflect_0(signal_inst_2[100:100]),
          .engines$config$stuff_threshold_0(signal_inst_2[105:101]),
          .engines$config$stuff_level_0(signal_inst_2[106:106]),
          .engines$config$wrap_bottom_0(signal_inst_2[115:107]),
          .engines$config$wrap_top_0(signal_inst_2[124:116]),
          .engines$config$period_fraction_0(signal_inst_2[140:125]),
          .engines$config$autopull_data_0(signal_inst_2[141:141]),
          .engines$config$manchester_0(signal_inst_2[142:142]),
          .engines$config$line_code_0(signal_inst_2[143:143]),
          .engines$config$route_0(signal_inst_2[144:144]),
          .engines$config$crc_poly_high_0(signal_inst_2[160:145]),
          .engines$config$crc_init_high_0(signal_inst_2[176:161]),
          .engines$config$crc_complement_0(signal_inst_2[177:177]),
          .engines$start_0(signal_inst_2[178:178]),
          .engines$program_write$valid_0(signal_inst_2[179:179]),
          .engines$program_write$addr_0(signal_inst_2[188:180]),
          .engines$program_write$data_0(signal_inst_2[204:189]),
          .engines$data_write$valid_0(signal_inst_2[205:205]),
          .engines$data_write$addr_0(signal_inst_2[214:206]),
          .engines$data_write$data_0(signal_inst_2[230:215]),
          .engines$tx$valid_0(signal_inst_2[231:231]),
          .engines$tx$value_0(signal_inst_2[247:232]),
          .engines$rx_pop_0(signal_inst_2[248:248]),
          .engines$clear_irq_0(signal_inst_2[249:249]),
          .engines$stop_0(signal_inst_2[250:250]),
          .engines$flush_0(signal_inst_2[251:251]),
          .engines$check_0(signal_inst_2[252:252]),
          .engines$config_written_0(signal_inst_2[253:253]),
          .engines$line_write$valid_0(signal_inst_2[254:254]),
          .engines$line_write$addr_0(signal_inst_2[259:255]),
          .engines$line_write$data_0(signal_inst_2[275:260]),
          .engines$config$side_set_count_1(signal_inst_2[277:276]),
          .engines$config$side_set_base_1(signal_inst_2[282:278]),
          .engines$config$side_set_pindirs_1(signal_inst_2[283:283]),
          .engines$config$in_base_1(signal_inst_2[288:284]),
          .engines$config$in_count_1(signal_inst_2[293:289]),
          .engines$config$out_base_1(signal_inst_2[298:294]),
          .engines$config$out_count_1(signal_inst_2[303:299]),
          .engines$config$set_base_1(signal_inst_2[308:304]),
          .engines$config$set_count_1(signal_inst_2[311:309]),
          .engines$config$jmp_pin_1(signal_inst_2[316:312]),
          .engines$config$capture_pin_1(signal_inst_2[321:317]),
          .engines$config$capture_rising_1(signal_inst_2[322:322]),
          .engines$config$in_shift_right_1(signal_inst_2[323:323]),
          .engines$config$out_shift_right_1(signal_inst_2[324:324]),
          .engines$config$autopush_1(signal_inst_2[325:325]),
          .engines$config$push_threshold_1(signal_inst_2[330:326]),
          .engines$config$autopull_1(signal_inst_2[331:331]),
          .engines$config$pull_threshold_1(signal_inst_2[336:332]),
          .engines$config$crc_width_1(signal_inst_2[342:337]),
          .engines$config$crc_poly_1(signal_inst_2[358:343]),
          .engines$config$crc_init_1(signal_inst_2[374:359]),
          .engines$config$crc_reflect_1(signal_inst_2[375:375]),
          .engines$config$stuff_threshold_1(signal_inst_2[380:376]),
          .engines$config$stuff_level_1(signal_inst_2[381:381]),
          .engines$config$wrap_bottom_1(signal_inst_2[390:382]),
          .engines$config$wrap_top_1(signal_inst_2[399:391]),
          .engines$config$period_fraction_1(signal_inst_2[415:400]),
          .engines$config$autopull_data_1(signal_inst_2[416:416]),
          .engines$config$manchester_1(signal_inst_2[417:417]),
          .engines$config$line_code_1(signal_inst_2[418:418]),
          .engines$config$route_1(signal_inst_2[419:419]),
          .engines$config$crc_poly_high_1(signal_inst_2[435:420]),
          .engines$config$crc_init_high_1(signal_inst_2[451:436]),
          .engines$config$crc_complement_1(signal_inst_2[452:452]),
          .engines$start_1(signal_inst_2[453:453]),
          .engines$program_write$valid_1(signal_inst_2[454:454]),
          .engines$program_write$addr_1(signal_inst_2[463:455]),
          .engines$program_write$data_1(signal_inst_2[479:464]),
          .engines$data_write$valid_1(signal_inst_2[480:480]),
          .engines$data_write$addr_1(signal_inst_2[489:481]),
          .engines$data_write$data_1(signal_inst_2[505:490]),
          .engines$tx$valid_1(signal_inst_2[506:506]),
          .engines$tx$value_1(signal_inst_2[522:507]),
          .engines$rx_pop_1(signal_inst_2[523:523]),
          .engines$clear_irq_1(signal_inst_2[524:524]),
          .engines$stop_1(signal_inst_2[525:525]),
          .engines$flush_1(signal_inst_2[526:526]),
          .engines$check_1(signal_inst_2[527:527]),
          .engines$config_written_1(signal_inst_2[528:528]),
          .engines$line_write$valid_1(signal_inst_2[529:529]),
          .engines$line_write$addr_1(signal_inst_2[534:530]),
          .engines$line_write$data_1(signal_inst_2[550:535]),
          .check_setup$base(signal_inst_2[559:551]),
          .check_setup$loaded$valid(signal_inst_2[560:560]),
          .check_setup$loaded$value(signal_inst_2[576:561]),
          .check_setup$floor(signal_inst_2[577:577]),
          .check_setup$single_edge(signal_inst_2[578:578]),
          .start_all(signal_inst_2[579:579]),
          .frame$arm(signal_inst_2[580:580]),
          .frame$base(signal_inst_2[589:581]),
          .frame$fifty(signal_inst_2[590:590]),
          .frame_pin(signal_inst_2[595:591]),
          .frame_usb(signal_inst_2[596:596]),
          .frame_owner(signal_inst_2[597:597]),
          .stamps$mask(signal_inst_2[617:598]),
          .stamps$engine(signal_inst_2[618:618]),
          .stamps$flush(signal_inst_2[619:619]),
          .stamps$pop(signal_inst_2[620:620]) );
    assign signal_select_228 = signal_inst_2[2:1];
    assign signal_const_7 = 1'b0;
    assign signal_wire_64 = rst_n;
    assign signal_not_2 = ~ signal_wire_64;
    assign vdd = 1'b1;
    always @(posedge signal_wire_65 or posedge signal_not_2) begin
        if (signal_not_2)
            reset_meta <= signal_const_7;
        else
            reset_meta <= vdd;
    end
    always @(posedge signal_wire_65 or posedge signal_not_2) begin
        if (signal_not_2)
            reset_done <= signal_const_7;
        else
            reset_done <= reset_meta;
    end
    assign signal_not_3 = ~ reset_done;
    assign signal_wire_65 = clk;
    engines
        engines
        ( .clock(signal_wire_65),
          .clear(signal_not_3),
          .hosts$config$side_set_count_0(signal_select_228),
          .hosts$config$side_set_base_0(signal_select_164),
          .hosts$config$side_set_pindirs_0(signal_select_163),
          .hosts$config$in_base_0(signal_select_162),
          .hosts$config$in_count_0(signal_select_161),
          .hosts$config$out_base_0(signal_select_160),
          .hosts$config$out_count_0(signal_select_159),
          .hosts$config$set_base_0(signal_select_158),
          .hosts$config$set_count_0(signal_select_157),
          .hosts$config$jmp_pin_0(signal_select_156),
          .hosts$config$capture_pin_0(signal_select_155),
          .hosts$config$capture_rising_0(signal_select_154),
          .hosts$config$in_shift_right_0(signal_select_153),
          .hosts$config$out_shift_right_0(signal_select_152),
          .hosts$config$autopush_0(signal_select_151),
          .hosts$config$push_threshold_0(signal_select_150),
          .hosts$config$autopull_0(signal_select_149),
          .hosts$config$pull_threshold_0(signal_select_148),
          .hosts$config$crc_width_0(signal_select_147),
          .hosts$config$crc_poly_0(signal_select_146),
          .hosts$config$crc_init_0(signal_select_145),
          .hosts$config$crc_reflect_0(signal_select_144),
          .hosts$config$stuff_threshold_0(signal_select_143),
          .hosts$config$stuff_level_0(signal_select_142),
          .hosts$config$wrap_bottom_0(signal_select_141),
          .hosts$config$wrap_top_0(signal_select_140),
          .hosts$config$period_fraction_0(signal_select_139),
          .hosts$config$autopull_data_0(signal_select_138),
          .hosts$config$manchester_0(signal_select_137),
          .hosts$config$line_code_0(signal_select_136),
          .hosts$config$route_0(signal_select_135),
          .hosts$config$crc_poly_high_0(signal_select_134),
          .hosts$config$crc_init_high_0(signal_select_133),
          .hosts$config$crc_complement_0(signal_select_132),
          .hosts$start_0(signal_select_131),
          .hosts$program_write$valid_0(signal_select_130),
          .hosts$program_write$addr_0(signal_select_129),
          .hosts$program_write$data_0(signal_select_128),
          .hosts$data_write$valid_0(signal_select_127),
          .hosts$data_write$addr_0(signal_select_126),
          .hosts$data_write$data_0(signal_select_125),
          .hosts$tx$valid_0(signal_select_124),
          .hosts$tx$value_0(signal_select_123),
          .hosts$rx_pop_0(signal_select_122),
          .hosts$clear_irq_0(signal_select_121),
          .hosts$stop_0(signal_select_120),
          .hosts$flush_0(signal_select_119),
          .hosts$check_0(signal_select_118),
          .hosts$config_written_0(signal_select_117),
          .hosts$line_write$valid_0(signal_select_116),
          .hosts$line_write$addr_0(signal_select_115),
          .hosts$line_write$data_0(signal_select_114),
          .hosts$config$side_set_count_1(signal_select_113),
          .hosts$config$side_set_base_1(signal_select_112),
          .hosts$config$side_set_pindirs_1(signal_select_111),
          .hosts$config$in_base_1(signal_select_110),
          .hosts$config$in_count_1(signal_select_109),
          .hosts$config$out_base_1(signal_select_108),
          .hosts$config$out_count_1(signal_select_107),
          .hosts$config$set_base_1(signal_select_106),
          .hosts$config$set_count_1(signal_select_105),
          .hosts$config$jmp_pin_1(signal_select_104),
          .hosts$config$capture_pin_1(signal_select_103),
          .hosts$config$capture_rising_1(signal_select_102),
          .hosts$config$in_shift_right_1(signal_select_101),
          .hosts$config$out_shift_right_1(signal_select_100),
          .hosts$config$autopush_1(signal_select_99),
          .hosts$config$push_threshold_1(signal_select_98),
          .hosts$config$autopull_1(signal_select_97),
          .hosts$config$pull_threshold_1(signal_select_96),
          .hosts$config$crc_width_1(signal_select_95),
          .hosts$config$crc_poly_1(signal_select_94),
          .hosts$config$crc_init_1(signal_select_93),
          .hosts$config$crc_reflect_1(signal_select_92),
          .hosts$config$stuff_threshold_1(signal_select_91),
          .hosts$config$stuff_level_1(signal_select_90),
          .hosts$config$wrap_bottom_1(signal_select_89),
          .hosts$config$wrap_top_1(signal_select_88),
          .hosts$config$period_fraction_1(signal_select_87),
          .hosts$config$autopull_data_1(signal_select_86),
          .hosts$config$manchester_1(signal_select_85),
          .hosts$config$line_code_1(signal_select_84),
          .hosts$config$route_1(signal_select_83),
          .hosts$config$crc_poly_high_1(signal_select_82),
          .hosts$config$crc_init_high_1(signal_select_81),
          .hosts$config$crc_complement_1(signal_select_80),
          .hosts$start_1(signal_select_79),
          .hosts$program_write$valid_1(signal_select_78),
          .hosts$program_write$addr_1(signal_select_77),
          .hosts$program_write$data_1(signal_select_76),
          .hosts$data_write$valid_1(signal_select_75),
          .hosts$data_write$addr_1(signal_select_74),
          .hosts$data_write$data_1(signal_select_73),
          .hosts$tx$valid_1(signal_select_72),
          .hosts$tx$value_1(signal_select_71),
          .hosts$rx_pop_1(signal_select_70),
          .hosts$clear_irq_1(signal_select_69),
          .hosts$stop_1(signal_select_68),
          .hosts$flush_1(signal_select_67),
          .hosts$check_1(signal_select_66),
          .hosts$config_written_1(signal_select_65),
          .hosts$line_write$valid_1(signal_select_64),
          .hosts$line_write$addr_1(signal_select_63),
          .hosts$line_write$data_1(signal_select_62),
          .pads(inputs),
          .check_setup$base(signal_select_60),
          .check_setup$loaded$valid(signal_select_59),
          .check_setup$loaded$value(signal_select_58),
          .check_setup$floor(signal_select_57),
          .check_setup$single_edge(signal_select_56),
          .start_all(signal_select_55),
          .rd(signal_wire_1),
          .dm(signal_wire),
          .frame$arm(signal_select_12),
          .frame$base(signal_select_11),
          .frame$fifty(signal_select_10),
          .frame_usb(signal_select_9),
          .frame_owner(signal_select_8),
          .stamps$mask(signal_select_7),
          .stamps$engine(signal_select_6),
          .stamps$flush(signal_select_5),
          .stamps$pop(signal_select_4),
          .engines$pin_out_0(signal_inst_3[31:0]),
          .engines$pin_dir_0(signal_inst_3[63:32]),
          .engines$pc_0(signal_inst_3[72:64]),
          .engines$data_ptr_0(signal_inst_3[81:73]),
          .engines$data_addr_0(signal_inst_3[90:82]),
          .engines$x_0(signal_inst_3[106:91]),
          .engines$y_0(signal_inst_3[122:107]),
          .engines$p_0(signal_inst_3[138:123]),
          .engines$t_0(signal_inst_3[162:139]),
          .engines$t_fraction_0(signal_inst_3[178:163]),
          .engines$osr_0(signal_inst_3[194:179]),
          .engines$osr_count_0(signal_inst_3[199:195]),
          .engines$isr_0(signal_inst_3[215:200]),
          .engines$isr_count_0(signal_inst_3[220:216]),
          .engines$now_0(signal_inst_3[244:221]),
          .engines$stall_0(signal_inst_3[249:245]),
          .engines$halted_0(signal_inst_3[250:250]),
          .engines$free_0(signal_inst_3[251:251]),
          .engines$irq_0(signal_inst_3[252:252]),
          .engines$fault$underflow_0(signal_inst_3[253:253]),
          .engines$fault$overflow_0(signal_inst_3[254:254]),
          .engines$fault$missed_deadline_0(signal_inst_3[255:255]),
          .engines$fault$decode_0(signal_inst_3[256:256]),
          .engines$fault$assumption_0(signal_inst_3[257:257]),
          .engines$faulted_0(signal_inst_3[258:258]),
          .engines$capture_0(signal_inst_3[282:259]),
          .engines$capture_armed_0(signal_inst_3[283:283]),
          .engines$tx_level_0(signal_inst_3[287:284]),
          .engines$rx_level_0(signal_inst_3[291:288]),
          .engines$rx_head_0(signal_inst_3[307:292]),
          .engines$instruction_0(signal_inst_3[323:308]),
          .engines$program_word_0(signal_inst_3[339:324]),
          .engines$decode_ok_0(signal_inst_3[340:340]),
          .engines$opcode_onehot_0(signal_inst_3[348:341]),
          .engines$wait_select_0(signal_inst_3[380:349]),
          .engines$crc_0(signal_inst_3[412:381]),
          .engines$crc_sending_0(signal_inst_3[413:413]),
          .engines$stuff_run_0(signal_inst_3[418:414]),
          .engines$flip_pending_0(signal_inst_3[419:419]),
          .engines$flip_bit_0(signal_inst_3[420:420]),
          .engines$push$valid_0(signal_inst_3[421:421]),
          .engines$push$value_0(signal_inst_3[437:422]),
          .engines$line_tx_0(signal_inst_3[441:438]),
          .engines$line_rx_0(signal_inst_3[445:442]),
          .engines$line_flag_0(signal_inst_3[446:446]),
          .engines$line_last_0(signal_inst_3[447:447]),
          .engines$line_stuff$sent_0(signal_inst_3[448:448]),
          .engines$line_stuff$owed_0(signal_inst_3[449:449]),
          .engines$line_stuff$held_0(signal_inst_3[464:450]),
          .engines$line_stuff$count_0(signal_inst_3[468:465]),
          .engines$line_stuff$draining_0(signal_inst_3[469:469]),
          .engines$pin_out_1(signal_inst_3[501:470]),
          .engines$pin_dir_1(signal_inst_3[533:502]),
          .engines$pc_1(signal_inst_3[542:534]),
          .engines$data_ptr_1(signal_inst_3[551:543]),
          .engines$data_addr_1(signal_inst_3[560:552]),
          .engines$x_1(signal_inst_3[576:561]),
          .engines$y_1(signal_inst_3[592:577]),
          .engines$p_1(signal_inst_3[608:593]),
          .engines$t_1(signal_inst_3[632:609]),
          .engines$t_fraction_1(signal_inst_3[648:633]),
          .engines$osr_1(signal_inst_3[664:649]),
          .engines$osr_count_1(signal_inst_3[669:665]),
          .engines$isr_1(signal_inst_3[685:670]),
          .engines$isr_count_1(signal_inst_3[690:686]),
          .engines$now_1(signal_inst_3[714:691]),
          .engines$stall_1(signal_inst_3[719:715]),
          .engines$halted_1(signal_inst_3[720:720]),
          .engines$free_1(signal_inst_3[721:721]),
          .engines$irq_1(signal_inst_3[722:722]),
          .engines$fault$underflow_1(signal_inst_3[723:723]),
          .engines$fault$overflow_1(signal_inst_3[724:724]),
          .engines$fault$missed_deadline_1(signal_inst_3[725:725]),
          .engines$fault$decode_1(signal_inst_3[726:726]),
          .engines$fault$assumption_1(signal_inst_3[727:727]),
          .engines$faulted_1(signal_inst_3[728:728]),
          .engines$capture_1(signal_inst_3[752:729]),
          .engines$capture_armed_1(signal_inst_3[753:753]),
          .engines$tx_level_1(signal_inst_3[757:754]),
          .engines$rx_level_1(signal_inst_3[761:758]),
          .engines$rx_head_1(signal_inst_3[777:762]),
          .engines$instruction_1(signal_inst_3[793:778]),
          .engines$program_word_1(signal_inst_3[809:794]),
          .engines$decode_ok_1(signal_inst_3[810:810]),
          .engines$opcode_onehot_1(signal_inst_3[818:811]),
          .engines$wait_select_1(signal_inst_3[850:819]),
          .engines$crc_1(signal_inst_3[882:851]),
          .engines$crc_sending_1(signal_inst_3[883:883]),
          .engines$stuff_run_1(signal_inst_3[888:884]),
          .engines$flip_pending_1(signal_inst_3[889:889]),
          .engines$flip_bit_1(signal_inst_3[890:890]),
          .engines$push$valid_1(signal_inst_3[891:891]),
          .engines$push$value_1(signal_inst_3[907:892]),
          .engines$line_tx_1(signal_inst_3[911:908]),
          .engines$line_rx_1(signal_inst_3[915:912]),
          .engines$line_flag_1(signal_inst_3[916:916]),
          .engines$line_last_1(signal_inst_3[917:917]),
          .engines$line_stuff$sent_1(signal_inst_3[918:918]),
          .engines$line_stuff$owed_1(signal_inst_3[919:919]),
          .engines$line_stuff$held_1(signal_inst_3[934:920]),
          .engines$line_stuff$count_1(signal_inst_3[938:935]),
          .engines$line_stuff$draining_1(signal_inst_3[939:939]),
          .pin_out(signal_inst_3[959:940]),
          .pin_dir(signal_inst_3[979:960]),
          .check$verdicts$busy_0(signal_inst_3[980:980]),
          .check$verdicts$accepted_0(signal_inst_3[981:981]),
          .check$verdicts$reject_pc_0(signal_inst_3[991:982]),
          .check$verdicts$reason_0(signal_inst_3[996:992]),
          .check$verdicts$busy_1(signal_inst_3[997:997]),
          .check$verdicts$accepted_1(signal_inst_3[998:998]),
          .check$verdicts$reject_pc_1(signal_inst_3[1008:999]),
          .check$verdicts$reason_1(signal_inst_3[1013:1009]),
          .check$certified_0(signal_inst_3[1014:1014]),
          .check$certified_1(signal_inst_3[1015:1015]),
          .check$refused_0(signal_inst_3[1016:1016]),
          .check$refused_1(signal_inst_3[1017:1017]),
          .frame$words(signal_inst_3[1027:1018]),
          .frame$finished(signal_inst_3[1028:1028]),
          .frame$fcs_ok(signal_inst_3[1029:1029]),
          .frame$half(signal_inst_3[1030:1030]),
          .frame$dropped(signal_inst_3[1031:1031]),
          .frame$receiving(signal_inst_3[1032:1032]),
          .frame$armed(signal_inst_3[1033:1033]),
          .usb$words(signal_inst_3[1043:1034]),
          .usb$finished(signal_inst_3[1044:1044]),
          .usb$crc5_ok(signal_inst_3[1045:1045]),
          .usb$crc16_ok(signal_inst_3[1046:1046]),
          .usb$good(signal_inst_3[1047:1047]),
          .usb$half(signal_inst_3[1048:1048]),
          .usb$aligned(signal_inst_3[1049:1049]),
          .usb$stuff_error(signal_inst_3[1050:1050]),
          .usb$dropped(signal_inst_3[1051:1051]),
          .usb$receiving(signal_inst_3[1052:1052]),
          .usb$armed(signal_inst_3[1053:1053]),
          .stamps$head$time(signal_inst_3[1077:1054]),
          .stamps$head$pins(signal_inst_3[1097:1078]),
          .stamps$level(signal_inst_3[1100:1098]),
          .stamps$lost(signal_inst_3[1101:1101]) );
    assign signal_select_229 = signal_inst_3[959:940];
    assign signal_select_230 = signal_select_229[11:5];
    assign signal_cat_1 = { signal_select_230,
                            signal_select_3 };
    assign uo_out = signal_cat_1;
    assign uio_out = signal_select_2;
    assign uio_oe = signal_select_1;

endmodule
module protocol_emulator (
    clk,
    rst_n,
    ena,
    ui_in,
    uio_in,
    uo_out,
    uio_out,
    uio_oe
);

    input clk;
    input rst_n;
    input ena;
    input [7:0] ui_in;
    input [7:0] uio_in;
    output [7:0] uo_out;
    output [7:0] uio_out;
    output [7:0] uio_oe;

    wire [7:0] signal_select;
    wire [7:0] signal_select_1;
    wire [7:0] signal_wire;
    wire [7:0] signal_wire_1;
    wire signal_wire_2;
    wire signal_wire_3;
    wire signal_wire_4;
    wire [23:0] signal_inst;
    wire [7:0] signal_select_2;
    assign signal_select = signal_inst[23:16];
    assign signal_select_1 = signal_inst[15:8];
    assign signal_wire = uio_in;
    assign signal_wire_1 = ui_in;
    assign signal_wire_2 = ena;
    assign signal_wire_3 = rst_n;
    assign signal_wire_4 = clk;
    top
        top
        ( .clk(signal_wire_4),
          .rst_n(signal_wire_3),
          .ena(signal_wire_2),
          .ui_in(signal_wire_1),
          .uio_in(signal_wire),
          .uo_out(signal_inst[7:0]),
          .uio_out(signal_inst[15:8]),
          .uio_oe(signal_inst[23:16]) );
    assign signal_select_2 = signal_inst[7:0];
    assign uo_out = signal_select_2;
    assign uio_out = signal_select_1;
    assign uio_oe = signal_select;

endmodule

