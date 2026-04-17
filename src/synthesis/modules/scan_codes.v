module scan_codes (
    input clk,
    input rst_n,
    input [15:0] code,
    input status,
    output control,
    output[3:0] num
);

    reg control_reg, control_next;
    reg [3:0] num_reg, num_next;

    assign control = control_reg;
    assign num = num_reg;

    reg [15:0] prev_code;

    reg [3:0] decoded_digit;
    reg is_digit;

    always @(*) begin
        decoded_digit = 4'd0;
        is_digit = 1'b0;

        case (code[7:0])
            8'h45: begin decoded_digit = 4'd0; is_digit = 1'b1; end
            8'h16: begin decoded_digit = 4'd1; is_digit = 1'b1; end
            8'h1E: begin decoded_digit = 4'd2; is_digit = 1'b1; end
            8'h26: begin decoded_digit = 4'd3; is_digit = 1'b1; end
            8'h25: begin decoded_digit = 4'd4; is_digit = 1'b1; end
            8'h2E: begin decoded_digit = 4'd5; is_digit = 1'b1; end
            8'h36: begin decoded_digit = 4'd6; is_digit = 1'b1; end
            8'h3D: begin decoded_digit = 4'd7; is_digit = 1'b1; end
            8'h3E: begin decoded_digit = 4'd8; is_digit = 1'b1; end
            8'h46: begin decoded_digit = 4'd9; is_digit = 1'b1; end
            default: begin decoded_digit = 4'd0; is_digit = 1'b0; end
        endcase
    end

    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            control_reg <= 1'b0;
            num_reg     <= 4'd0;
            prev_code   <= 16'd0;
        end else begin
            control_reg <= control_next;
            num_reg     <= num_next;
            prev_code   <= code;
        end
    end

    wire code_changed = (code != prev_code);
    wire valid_release = code_changed && (code[15:8] == 8'hF0) && is_digit;

    always @(*) begin
        control_next = control_reg;
        num_next     = num_reg;

        if (status == 1'b0) begin
            control_next = 1'b0;
        end else begin
            if (valid_release) begin
                num_next     = decoded_digit;
                control_next = 1'b1;
            end
        end
    end

endmodule