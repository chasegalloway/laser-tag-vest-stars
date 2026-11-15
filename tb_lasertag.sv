module tb_lasertag;

  logic tb_clk;
  logic tb_nrst;
  logic tb_start;
  logic tb_hit;
  logic tb_heal;
  logic [1:0] tb_health;
  logic tb_vuln;

  moduleName DUT (
    .clk (tb_clk),
    .nrst (tb_nrst),
    .start (tb_start),
    .hit (tb_hit),
    .heal (tb_heal),
    .health(tb_health),
    .vuln (tb_vuln)
  );

  // Clock?
  localparam CLK_PERIOD = 10;
  always begin
    tb_clk = 1'b0;
    #(CLK_PERIOD / 2);
    tb_clk = 1'b1;
    #(CLK_PERIOD / 2);
  end


  task reset_state;
    begin
      tb_start = 1'b0;
      tb_hit = 1'b0;
      tb_heal = 1'b0;
      tb_nrst = 1'b0;
      repeat(2) @(posedge tb_clk);
      @(negedge tb_clk); 
      tb_nrst = 1'b1;
    end
  endtask

  initial begin
    reset_state;
    $display("tb done");
    $finish;
  end
endmodule