module top #(
    parameter DIVISOR = 50_000_000,
    parameter FILE_NAME = "mem_init.mif",
    parameter ADDR_WIDTH = 6,
    parameter DATA_WIDTH = 16
)(
    input clk,
    input rst_n,
    input [1:0] kbd,
    input [2:0] btn,
    input [8:0] sw,
    output [13:0] mnt,
    output [9:0] led,
    output [27:0] hex
);

    wire top_clk;
    wire we;
    wire [ADDR_WIDTH-1:0] addr;
    wire [DATA_WIDTH-1:0] data;
    wire [DATA_WIDTH-1:0] mem_out;
    wire [ADDR_WIDTH-1:0] pc, sp;
    wire [DATA_WIDTH-1:0] cpu_in, cpu_out;
    wire [3:0] pc_ones, pc_tens, sp_ones, sp_tens;

    wire [15:0] ps2_code;
    wire [3:0] ps2_num;
    wire status, control;
    wire [5:0] vga_num;
    wire [23:0] vga_code;
    wire vga_clk;

    //assign cpu_in = {{(DATA_WIDTH-4){1'b0}}, sw[3:0]};
    assign cpu_in = {{(DATA_WIDTH-4){1'b0}}, ps2_num};
    //assign led[4:0] = cpu_out[4:0];
    assign vga_num = cpu_out[5:0];

    assign led[5] = status;
    assign led[4:0] = cpu_out[4:0];

    clk_div #(DIVISOR) CLK_DIV (.clk(clk), .rst_n(rst_n), .out(top_clk));
    memory #(FILE_NAME, ADDR_WIDTH, DATA_WIDTH) MEMORY (.clk(top_clk), .rst_n(1'b1), .we(we), .addr(addr), .data(data), .out(mem_out)); //rst_n
    cpu #(ADDR_WIDTH, DATA_WIDTH) CPU (.clk(top_clk), .rst_n(rst_n), .mem(mem_out), .in(cpu_in), .control(control), .status(status), .we(we), .addr(addr), .data(data), .out(cpu_out), .pc(pc), .sp(sp));
    bcd BCD_PC (.in(pc), .ones(pc_ones), .tens(pc_tens));
    bcd BCD_SP (.in(sp), .ones(sp_ones), .tens(sp_tens));
    ssd SSD0 (.in(pc_ones), .out(hex[6:0]));
    ssd SSD1 (.in(pc_tens), .out(hex[13:7]));
    ssd SSD2 (.in(sp_ones), .out(hex[20:14]));
    ssd SSD3 (.in(sp_tens), .out(hex[27:21]));

    ps2 PS2 (.clk(clk), .rst_n(rst_n), .ps2_clk(kbd[0]), .ps2_data(kbd[1]), .code(ps2_code));
    scan_codes SCAN_CODES (.clk(clk), .rst_n(rst_n), .code(ps2_code), .status(status), .control(control), .num(ps2_num));
    color_codes COLOR_CODES (.num(vga_num), .code(vga_code));
    clk_div #(2) VGA_CLK_DIV (.clk(clk), .rst_n(rst_n), .out(vga_clk));
    vga VGA (.clk(vga_clk), .rst_n(rst_n), .code(vga_code), .hsync(mnt[13]), .vsync(mnt[12]), .red(mnt[11:8]), .green(mnt[7:4]), .blue(mnt[3:0]));

endmodule