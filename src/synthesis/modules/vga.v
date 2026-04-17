module vga (
    input clk,
    input rst_n,
    input [23:0] code,
    output hsync,
    output vsync,
    output reg [3:0] red,
    output reg [3:0] green,
    output reg [3:0] blue
);

    localparam H_DISPLAY = 640;
    localparam H_FRONT   = 16;
    localparam H_SYNC    = 96;
    localparam H_BACK    = 48;
    localparam H_TOTAL   = 800;

    localparam V_DISPLAY = 480;
    localparam V_FRONT   = 10;
    localparam V_SYNC    = 2;
    localparam V_BACK    = 33;
    localparam V_TOTAL   = 525;

    reg [9:0] h_cnt, v_cnt;

    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            h_cnt <= 10'd0;
            v_cnt <= 10'd0;
        end else begin
            if (h_cnt == H_TOTAL - 1) begin
                h_cnt <= 10'd0;
                if (v_cnt == V_TOTAL - 1) begin
                    v_cnt <= 10'd0;
                end else begin
                    v_cnt <= v_cnt + 1'b1;
                end
            end else begin
                h_cnt <= h_cnt + 1'b1;
            end
        end
    end
    
    assign hsync = ~(h_cnt >= (H_DISPLAY + H_FRONT) && h_cnt < (H_DISPLAY + H_FRONT + H_SYNC));
    assign vsync = ~(v_cnt >= (V_DISPLAY + V_FRONT) && v_cnt < (V_DISPLAY + V_FRONT + V_SYNC));

    wire video_on = (h_cnt < H_DISPLAY) && (v_cnt < V_DISPLAY);

    always @(*) begin
        red   = 4'd0;
        green = 4'd0;
        blue  = 4'd0;

        if (video_on) begin
            if (h_cnt < (H_DISPLAY / 2)) begin
                red   = code[23:20];
                green = code[19:16];
                blue  = code[15:12];
            end else begin
                red   = code[11:8];
                green = code[7:4];
                blue  = code[3:0];
            end
        end
    end

endmodule