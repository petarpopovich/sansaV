module color_codes (
    input [5:0] num,
    output [23:0] code
);

    wire [3:0] tens;
    wire [3:0] ones;

    assign code = {get_color(tens), get_color(ones)};

    bcd bcd (.in(num), .ones(ones), .tens(tens));

    function [11:0] get_color;
        input [3:0] digit;
        begin
            case (digit)
                4'd0: get_color = 12'h000; // Crna
                4'd1: get_color = 12'hF00; // Crvena
                4'd2: get_color = 12'hF80; // Narandzasta
                4'd3: get_color = 12'hFF0; // Zuta
                4'd4: get_color = 12'h0F0; // Zelena
                4'd5: get_color = 12'h0FF; // Cijan
                4'd6: get_color = 12'h08F; // Svetloplava
                4'd7: get_color = 12'h00F; // Plava
                4'd8: get_color = 12'hF0F; // Magenta
                4'd9: get_color = 12'hFFF; // Bela
                default: get_color = 12'h000;
            endcase
        end
    endfunction

endmodule