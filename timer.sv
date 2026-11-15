module timer(
    input logic CLK,
    input logic nRST,
    input logic vuln,
    output logic timer_done
);

    logic [8:0] count, next_count;

always_ff @(posedge CLK, negedge nRST) begin
    if (!nRST) count <= 9'd0;
    else count <= next_count;
end

always_comb begin
    if (vuln) next_count = 9'd0; // If vulnerable, timer is off, hold at 0.
    else if (count == 9'd299) next_count = 9'd0; // Reached 3 seconds, start over.
    else next_count = count + 9'd1; // If not vulnerable, increment by 1.
end

assign timer_done = (!vuln) && (count == 9'd299); //timer_done is high on the last count of the 3 seconds.

endmodule
