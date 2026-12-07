module mainLogicFlow (
    input logic clk, nrst,
    input logic start,
    input logic hit,
    input logic heal,
    input logic timer_done,
    output logic [1:0] health,
    output logic vuln
);

    typedef enum logic [2:0] { 
        idle,
        h3_I,
        h3_V,
        h2_I,
        h2_V,
        h1_I,
        h1_V,
        elim   
    } state;
  
    state current_state, next_state;

    always_comb begin
        case (current_state)
            idle : next_state = (start ? h3_V : idle);
            h3_I : next_state = (timer_done ? h3_V : h3_I);
            h3_V : next_state = (hit ? (heal ? h3_I : h2_I) : h3_V);
            h2_I : next_state = (timer_done ? (heal ? h3_V : h2_V) : (heal ? h3_I : h2_I));
            h2_V : next_state = (hit ? (heal ? h2_I : h1_I) : (heal ? h3_V : h2_V));
            h1_I : next_state = (timer_done ? (heal ? h2_V : h1_V) : (heal ? h2_I : h1_I));
            h1_V : next_state = (hit ? (heal ? h1_I : elim) : (heal ? h2_V : h1_V));
            elim : next_state = idle;
            default: next_state = idle;
        endcase
    end

    always_ff @(posedge clk, negedge nrst) begin
        if (!nrst) begin
            current_state <= idle;
        end
        else begin
            current_state <= next_state;
        end
    end

    always_comb begin
        case (current_state)
            idle : begin
                health = 2'b00;
                vuln   = 1'b1;
            end
            h3_I : begin
                health = 2'b11;
                vuln   = 1'b0;
            end
            h3_V : begin
                health = 2'b11;
                vuln   = 1'b1;
            end
            h2_I : begin
                health = 2'b10;
                vuln   = 1'b0;
            end
            h2_V : begin
                health = 2'b10;
                vuln   = 1'b1;
            end
            h1_I : begin
                health = 2'b01;
                vuln   = 1'b0;
            end
            h1_V : begin
                health = 2'b01;
                vuln   = 1'b1;
            end
            elim : begin
                health = 2'b00;
                vuln   = 1'b0;
            end
            default : begin
                health = 2'b11;
                vuln = 1'b1;
            end
        endcase
    end

endmodule
