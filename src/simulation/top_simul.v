module top();
    
    reg [2:0] oc;
    reg [3:0] a, b;
    wire [3:0] f;
    
    reg clk, rst_n, cl, ld, inc, dec, sr, ir, sl, il;
    reg [3:0] in;
    wire [3:0] out;
    
    integer i;
    
    alu alu1(oc, a, b, f);
    register register1(clk, rst_n, cl, ld, in, inc, dec, sr, ir, sl, il, out);
    
    initial begin
        $monitor("Vreme = %5d, oc = %b, a = %d, b = %d, f = %d", $time, oc, a, b, f);
        
        for (i = 0; i < 1024; i = i + 1) begin
            #10 {oc, a, b} = i;
        end
        #10 $stop;
        for (i = 1024; i < 2048; i = i + 1) begin
            #10 {oc, a, b} = i;
        end
        #10 $stop;
        
        rst_n    = 1'b0; clk    = 1'b0; cl    = 1'b0; ld    = 1'b0; in    = 1'b0; inc    = 1'b0;  inc    = 1'b0; dec    = 1'b0; sr    = 1'b0; ir    = 1'b0; sl    = 1'b0; il    = 1'b0;
        #2 rst_n = 1'b1;
        #5;
        repeat(1000) begin
            #10;
            //rst_n = $urandom_range(1);
            cl      = $urandom_range(1);
            ld      = $urandom_range(1);
            in      = $urandom_range(15);
            inc     = $urandom_range(1);
            dec     = $urandom_range(1);
            sr      = $urandom_range(1);
            ir      = $urandom_range(1);
            sl      = $urandom_range(1);
            il      = $urandom_range(1);
        end
        #10 $finish;
    end
    
    always #5 clk = ~clk;
    
    always @(out) begin
        $display("Vreme = %5d, cl = %b, ld = %b, in = %d, inc = %b, dec = %b, sr = %b, ir = %b, sl = %b, il = %b, out = %d", $time, cl, ld, in, inc, dec, sr, ir, sl, il, out);
    end
    
endmodule
