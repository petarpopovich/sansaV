module cpu #(
    parameter ADDR_WIDTH = 6,
    parameter DATA_WIDTH = 16
)(
    input clk,
    input rst_n,
    input [DATA_WIDTH-1:0] mem,
    input [DATA_WIDTH-1:0] in,
    input control,
    output status,
    output we,
    output [ADDR_WIDTH-1:0] addr,
    output [DATA_WIDTH-1:0] data,
    output [DATA_WIDTH-1:0] out,
    output [ADDR_WIDTH-1:0] pc,
    output [ADDR_WIDTH-1:0] sp
);

    reg pc_cl, pc_ld, pc_inc, pc_dec, pc_sr, pc_ir, pc_sl, pc_il;
    reg [ADDR_WIDTH-1:0] pc_in;

    reg sp_cl, sp_ld, sp_inc, sp_dec, sp_sr, sp_ir, sp_sl, sp_il;
    reg [ADDR_WIDTH-1:0] sp_in;

    reg ir_cl, ir_ld, ir_inc, ir_dec, ir_sr, ir_ir, ir_sl, ir_il;
    reg [2*DATA_WIDTH-1:0] ir_in;
    wire [2*DATA_WIDTH-1:0] ir;

    reg mar_cl, mar_ld, mar_inc, mar_dec, mar_sr, mar_ir, mar_sl, mar_il;
    reg [ADDR_WIDTH-1:0] mar_in;

    reg mdr_cl, mdr_ld, mdr_inc, mdr_dec, mdr_sr, mdr_ir, mdr_sl, mdr_il;
    reg [DATA_WIDTH-1:0] mdr_in;

    reg a_cl, a_ld, a_inc, a_dec, a_sr, a_ir, a_sl, a_il;
    reg [DATA_WIDTH-1:0] a_in;
    wire [DATA_WIDTH-1:0] a;

    reg we_reg;
    reg status_reg;
    reg [DATA_WIDTH-1:0] out_reg, out_next;
    assign status = status_reg;
    assign we = we_reg;
    assign out = out_reg;

    register #(ADDR_WIDTH) PC_REG (
        .clk(clk), .rst_n(rst_n), .cl(pc_cl), .ld(pc_ld), .inc(pc_inc), .dec(pc_dec),
        .sr(pc_sr), .ir(pc_ir), .sl(pc_sl), .il(pc_il), .in(pc_in), .out(pc)
    );

    register #(ADDR_WIDTH) SP_REG (
        .clk(clk), .rst_n(rst_n), .cl(sp_cl), .ld(sp_ld), .inc(sp_inc), .dec(sp_dec),
        .sr(sp_sr), .ir(sp_ir), .sl(sp_sl), .il(sp_il), .in(sp_in), .out(sp)
    );

    register #(2*DATA_WIDTH) IR_REG (
        .clk(clk), .rst_n(rst_n), .cl(ir_cl), .ld(ir_ld), .inc(ir_inc), .dec(ir_dec),
        .sr(ir_sr), .ir(ir_ir), .sl(ir_sl), .il(ir_il), .in(ir_in), .out(ir)
    );

    register #(ADDR_WIDTH) MAR_REG (
        .clk(clk), .rst_n(rst_n), .cl(mar_cl), .ld(mar_ld), .inc(mar_inc), .dec(mar_dec),
        .sr(mar_sr), .ir(mar_ir), .sl(mar_sl), .il(mar_il), .in(mar_in), .out(addr)
    );

    register #(DATA_WIDTH) MDR_REG (
        .clk(clk), .rst_n(rst_n), .cl(mdr_cl), .ld(mdr_ld), .inc(mdr_inc), .dec(mdr_dec),
        .sr(mdr_sr), .ir(mdr_ir), .sl(mdr_sl), .il(mdr_il), .in(mdr_in), .out(data)
    );

    register #(DATA_WIDTH) A_REG (
        .clk(clk), .rst_n(rst_n), .cl(a_cl), .ld(a_ld), .inc(a_inc), .dec(a_dec),
        .sr(a_sr), .ir(a_ir), .sl(a_sl), .il(a_il), .in(a_in), .out(a)
    );

    reg [2:0] alu_oc;
    wire [DATA_WIDTH-1:0] alu_res;

    alu #(DATA_WIDTH) ALU_INST (
        .oc(alu_oc),
        .a(a),
        .b(mem),
        .f(alu_res)
    );

    always @(*) begin
        case (opcode)
            4'b0001: alu_oc = 3'b000; // ADD
            4'b0010: alu_oc = 3'b001; // SUB
            4'b0011: alu_oc = 3'b010; // MUL
            // 4'b0100: alu_oc = 3'b011; // DIV
            default: alu_oc = 3'b000;
        endcase
    end

    localparam  START            = 6'd0,
                IF_SET_ADDR      = 6'd1, IF_WAIT           = 6'd2, IF_READ          = 6'd3,
                ID               = 6'd4,

                // --- STANDARD FLOW (MOV, ALU) ---
                // Operand 2 Fetch
                OF_OP2_SET_ADDR  = 6'd5, OF_OP2_WAIT       = 6'd6, OF_OP2_READ      = 6'd7,
                OF_OP2_IND_WAIT  = 6'd8, OF_OP2_IND_READ   = 6'd9,

                // Operand 3 Fetch
                OF_OP3_SET_ADDR  = 6'd10, OF_OP3_WAIT      = 6'd11, OF_OP3_READ     = 6'd12,
                OF_OP3_IND_WAIT  = 6'd13, OF_OP3_IND_READ  = 6'd14,

                // Execute
                EX_ALU           = 6'd15,

                // Write Back (to Operand 1)
                WB_SET_ADDR      = 6'd16, WB_IND_WAIT      = 6'd17, WB_IND_READ     = 6'd18,
                WB_WRITE         = 6'd19,

                // --- SPECIAL INSTRUCTIONS ---
                // IN
                IN_WAIT_STATE    = 6'd20,
                
                // OUT (Op1 Source)
                OUT_SET_ADDR     = 6'd21, OUT_IND_WAIT     = 6'd22, OUT_IND_READ    = 6'd23,
                OUT_WAIT         = 6'd24, OUT_EXEC         = 6'd25,

                // STOP - Operand 1
                STOP_CHK_OP1     = 6'd26, 
                STOP_OP1_SET     = 6'd27, STOP_OP1_IND_W   = 6'd28, STOP_OP1_IND_R  = 6'd29,
                STOP_OP1_WAIT    = 6'd30, STOP_OP1_OUT     = 6'd31,

                // STOP - Operand 2
                STOP_CHK_OP2     = 6'd32, 
                STOP_OP2_SET     = 6'd33, STOP_OP2_IND_W   = 6'd34, STOP_OP2_IND_R  = 6'd35,
                STOP_OP2_WAIT    = 6'd36, STOP_OP2_OUT     = 6'd37,

                // STOP - Operand 3
                STOP_CHK_OP3     = 6'd38, 
                STOP_OP3_SET     = 6'd39, STOP_OP3_IND_W   = 6'd40, STOP_OP3_IND_R  = 6'd41,
                STOP_OP3_WAIT    = 6'd42, STOP_OP3_OUT     = 6'd43,

                HALT             = 6'd44;

    reg [5:0] state_reg, state_next;

    wire [3:0] opcode = ir[31:28];
    wire [2:0] op1_adr = ir[26:24]; wire op1_ind = ir[27];
    wire [2:0] op2_adr = ir[22:20]; wire op2_ind = ir[23];
    wire [2:0] op3_adr = ir[18:16]; wire op3_ind = ir[19];

    always @(posedge clk, negedge rst_n)
        if (!rst_n) begin
            state_reg <= START;
            out_reg <= {DATA_WIDTH{1'b0}};
        end
        else begin
            state_reg <= state_next;
            out_reg <= out_next;
        end

    always @(*) begin
        state_next = state_reg;
        out_next = out_reg;
        status_reg = 1'b0;
        we_reg = 1'b0;

        {pc_cl, pc_ld, pc_inc, pc_dec, pc_sr, pc_ir, pc_sl, pc_il} = 8'b0;
        pc_in = pc; //{ADDR_WIDTH{1'b0}};

        {sp_cl, sp_ld, sp_inc, sp_dec, sp_sr, sp_ir, sp_sl, sp_il} = 8'b0;
        sp_in = sp; //{ADDR_WIDTH{1'b0}};

        {ir_cl, ir_ld, ir_inc, ir_dec, ir_sr, ir_ir, ir_sl, ir_il} = 8'b0;
        ir_in = ir; //{2*DATA_WIDTH{1'b0}};

        {mar_cl, mar_ld, mar_inc, mar_dec, mar_sr, mar_ir, mar_sl, mar_il} = 8'b0;
        mar_in = addr; //{ADDR_WIDTH{1'b0}};

        {mdr_cl, mdr_ld, mdr_inc, mdr_dec, mdr_sr, mdr_ir, mdr_sl, mdr_il} = 8'b0;
        mdr_in = data; //{DATA_WIDTH{1'b0}};

        {a_cl, a_ld, a_inc, a_dec, a_sr, a_ir, a_sl, a_il} = 8'b0;
        a_in = a; //{DATA_WIDTH{1'b0}};

        case (state_reg)
            
            // =================================================================
            // 1. INSTRUCTION FETCH (IF)
            // =================================================================
            START: begin
                pc_in = 6'd8; pc_ld = 1'b1;
                sp_in = 6'd63; sp_ld = 1'b1;
                state_next = IF_SET_ADDR;
            end

            IF_SET_ADDR: begin 
                mar_in = pc; mar_ld = 1'b1; 
                state_next = IF_WAIT; 
            end
            IF_WAIT: state_next = IF_READ;
            IF_READ: begin
                ir_in = {mem, 16'h0000}; ir_ld = 1'b1; pc_inc = 1'b1;
                state_next = ID;
            end

            // =================================================================
            // 2. INSTRUCTION DECODE (ID)
            // =================================================================
            ID: begin
                case (opcode)
                    4'b0111: state_next = IN_WAIT_STATE;    // IN
                    4'b1000: state_next = OUT_SET_ADDR;     // OUT
                    4'b1111: state_next = STOP_CHK_OP1;     // STOP
                    default: state_next = OF_OP2_SET_ADDR;  // STANDARD FLOW (MOV, ADD, SUB, MUL...)
                endcase
            end

            // =================================================================
            // 3. IN INSTRUCTION
            // =================================================================
            IN_WAIT_STATE: begin
                status_reg = 1'b1;

                if (control) begin
                    mdr_in = in; mdr_ld = 1'b1;
                    state_next = WB_SET_ADDR;
                end else begin
                    state_next = IN_WAIT_STATE;
                end
            end

            // =================================================================
            // 4. OUT INSTRUCTION
            // =================================================================
            OUT_SET_ADDR: begin
                mar_in = {3'b000, op1_adr}; mar_ld = 1'b1;
                if (op1_ind) state_next = OUT_IND_WAIT;
                else         state_next = OUT_WAIT;
            end
            OUT_IND_WAIT: state_next = OUT_IND_READ;
            OUT_IND_READ: begin
                mar_in = mem[ADDR_WIDTH-1:0]; mar_ld = 1'b1;
                state_next = OUT_WAIT;
            end
            OUT_WAIT: state_next = OUT_EXEC;
            OUT_EXEC: begin
                out_next = mem;
                state_next = IF_SET_ADDR;
            end

            // =================================================================
            // 5. STOP INSTRUCTION
            // =================================================================
            
            // --- STOP: Operand 1 ---
            STOP_CHK_OP1: begin
                if ({op1_ind, op1_adr} != 4'b0000) begin
                    mar_in = {3'b000, op1_adr}; mar_ld = 1'b1;
                    if (op1_ind) state_next = STOP_OP1_IND_W;
                    else         state_next = STOP_OP1_WAIT;
                end else begin
                    state_next = STOP_CHK_OP2;
                end
            end
            STOP_OP1_IND_W: state_next = STOP_OP1_IND_R;
            STOP_OP1_IND_R: begin
                mar_in = mem[ADDR_WIDTH-1:0]; mar_ld = 1'b1;
                state_next = STOP_OP1_WAIT;
            end
            STOP_OP1_WAIT: state_next = STOP_OP1_OUT;
            STOP_OP1_OUT: begin
                out_next = mem;
                state_next = STOP_CHK_OP2;
            end

            // --- STOP: Operand 2 ---
            STOP_CHK_OP2: begin
                if ({op2_ind, op2_adr} != 4'b0000) begin
                    mar_in = {3'b000, op2_adr}; mar_ld = 1'b1;
                    if (op2_ind) state_next = STOP_OP2_IND_W;
                    else         state_next = STOP_OP2_WAIT;
                end else begin
                    state_next = STOP_CHK_OP3;
                end
            end
            STOP_OP2_IND_W: state_next = STOP_OP2_IND_R;
            STOP_OP2_IND_R: begin
                mar_in = mem[ADDR_WIDTH-1:0]; mar_ld = 1'b1;
                state_next = STOP_OP2_WAIT;
            end
            STOP_OP2_WAIT: state_next = STOP_OP2_OUT;
            STOP_OP2_OUT: begin
                out_next = mem;
                state_next = STOP_CHK_OP3;
            end

            // --- STOP: Operand 3 ---
            STOP_CHK_OP3: begin
                if ({op3_ind, op3_adr} != 4'b0000) begin
                    mar_in = {3'b000, op3_adr}; mar_ld = 1'b1;
                    if (op3_ind) state_next = STOP_OP3_IND_W;
                    else         state_next = STOP_OP3_WAIT;
                end else begin
                    state_next = HALT;
                end
            end
            STOP_OP3_IND_W: state_next = STOP_OP3_IND_R;
            STOP_OP3_IND_R: begin
                mar_in = mem[ADDR_WIDTH-1:0]; mar_ld = 1'b1;
                state_next = STOP_OP3_WAIT;
            end
            STOP_OP3_WAIT: state_next = STOP_OP3_OUT;
            STOP_OP3_OUT: begin
                out_next = mem;
                state_next = HALT;
            end

            // =================================================================
            // 6. STANDARD FLOW: FETCH OPERAND 2
            // =================================================================
            OF_OP2_SET_ADDR: begin
                mar_in = {3'b000, op2_adr}; mar_ld = 1'b1;
                if (op2_ind) state_next = OF_OP2_IND_WAIT;
                else         state_next = OF_OP2_WAIT;
            end
            OF_OP2_IND_WAIT: state_next = OF_OP2_IND_READ;
            OF_OP2_IND_READ: begin
                mar_in = mem[ADDR_WIDTH-1:0]; mar_ld = 1'b1;
                state_next = OF_OP2_WAIT;
            end
            OF_OP2_WAIT: state_next = OF_OP2_READ;
            OF_OP2_READ: begin
                a_in = mem; a_ld = 1'b1;
                
                if (opcode == 4'b0000) state_next = EX_ALU;
                else                   state_next = OF_OP3_SET_ADDR;
            end

            // =================================================================
            // 7. STANDARD FLOW: FETCH OPERAND 3
            // =================================================================
            OF_OP3_SET_ADDR: begin
                mar_in = {3'b000, op3_adr}; mar_ld = 1'b1;
                if (op3_ind) state_next = OF_OP3_IND_WAIT;
                else         state_next = OF_OP3_WAIT;
            end
            OF_OP3_IND_WAIT: state_next = OF_OP3_IND_READ;
            OF_OP3_IND_READ: begin
                mar_in = mem[ADDR_WIDTH-1:0]; mar_ld = 1'b1;
                state_next = OF_OP3_WAIT;
            end
            OF_OP3_WAIT: state_next = OF_OP3_READ;
            OF_OP3_READ: begin
                state_next = EX_ALU;
            end

            // =================================================================
            // 8. EXECUTE (ALU)
            // =================================================================
            EX_ALU: begin
                if (opcode == 4'b0000) mdr_in = a;
                else                   mdr_in = alu_res;

                mdr_ld = 1'b1;
                state_next = WB_SET_ADDR;
            end

            // =================================================================
            // 9. WRITE BACK (to op1_adr)
            // =================================================================
            WB_SET_ADDR: begin
                mar_in = {3'b000, op1_adr}; mar_ld = 1'b1;
                if (op1_ind) state_next = WB_IND_WAIT;
                else         state_next = WB_WRITE;
            end
            WB_IND_WAIT: state_next = WB_IND_READ;
            WB_IND_READ: begin
                mar_in = mem[ADDR_WIDTH-1:0]; mar_ld = 1'b1;
                state_next = WB_WRITE;
            end
            WB_WRITE: begin
                we_reg = 1'b1;
                state_next = IF_SET_ADDR;
            end

            // =================================================================
            // HALT
            // =================================================================
            HALT: state_next = HALT;
            
            default: state_next = START;
        endcase
    end

endmodule
