module seg7_decoder(
    input logic [1:0] lives,
    output logic [6:0] seg_lives
);

    always_comb begin
	case(lives)
	    2'd0: seg_lives = 7'b0111111; // 0 on FPGA display
	    2'd1: seg_lives = 7'b0000110; // 1
	    2'd2: seg_lives = 7'b1011011; // 2
	    2'd3: seg_lives = 7'b1001111; // 3
	endcase
    end

endmodule
