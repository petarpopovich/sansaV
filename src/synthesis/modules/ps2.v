module ps2 (
    input clk,
    input rst_n,
    input ps2_clk,
    input ps2_data,
    output [15:0] code
);

    reg [15:0] code_reg, code_next;
    assign code = code_reg;

    reg [1:0] sync_clk;
    reg [1:0] sync_data;

    reg [3:0] bit_cnt, bit_cnt_next;
    reg [7:0] shift_reg, shift_reg_next;

    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            sync_clk <= 2'b11;
            sync_data <= 2'b11;
        end else begin
            sync_clk <= {sync_clk[0], ps2_clk};
            sync_data <= {sync_data[0], ps2_data};
        end
    end

    wire falling_edge = (sync_clk == 2'b10);
    wire data_in = sync_data[1];

    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            bit_cnt <= 4'd0;
            shift_reg <= 8'd0;
            code_reg <= 16'd0;
        end else begin
            bit_cnt <= bit_cnt_next;
            shift_reg <= shift_reg_next;
            code_reg <= code_next;
        end
    end

    always @(*) begin
        bit_cnt_next = bit_cnt;
        shift_reg_next = shift_reg;
        code_next = code_reg;

        if (falling_edge) begin
            case (bit_cnt)
                4'd0: begin
                    bit_cnt_next = 4'd1;
                end
                
                4'd1, 4'd2, 4'd3, 4'd4, 4'd5, 4'd6, 4'd7, 4'd8: begin
                    shift_reg_next = {data_in, shift_reg[7:1]};
                    bit_cnt_next = bit_cnt + 1'b1;
                end
                
                4'd9: begin
                    bit_cnt_next = 4'd10;
                end
                
                4'd10: begin
                    code_next = {code_reg[7:0], shift_reg};
                    bit_cnt_next = 4'd0;
                end

                default: bit_cnt_next = 4'd0;
            endcase
        end
    end

endmodule