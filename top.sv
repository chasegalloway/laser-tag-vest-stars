`default_nettype none
// Empty top module

module top (
  // I/O ports
  input  logic hz100, reset,
  input  logic [20:0] pb,
  output logic [7:0] left, right,
         ss7, ss6, ss5, ss4, ss3, ss2, ss1, ss0,
  output logic red, green, blue,

  // Ports from/to UART
  output logic [7:0] txdata,
  input  logic [7:0] rxdata,
  output logic txclk, rxclk,
  input  logic txready, rxready
);

  // Your code goes here...
  logic timer_done, vuln;
  logic [1:0] lives;
  logic [6:0] disp;
  
  timer ltv_tmr1(.CLK(hz100),.nRST(~reset),.vuln(vuln),.timer_done(timer_done));
  seg7_decoder ltv_dec1(.lives(lives),.seg_lives(disp));
  mainLogicFlow ltv_log1(.clk(hz100),.timer_done(timer_done),.nrst(~reset),.start(pb[2]),.hit(pb[0]),.heal(pb[1]),.health(lives),.vuln(vuln));
  
  assign ss0[6:0] = disp;
  assign green = vuln;
  assign red = ~vuln;
  assign {ss6,ss5,ss4,ss3,ss2} = 40'b00111000_00000110_00111110_01111001_01101101; //displays "LIVES"
  
endmodule
