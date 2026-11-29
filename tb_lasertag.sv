module tb_lasertag;

  logic tb_clk;
  logic tb_nrst;
  logic tb_start;
  logic tb_hit;
  logic tb_heal;
  logic [1:0] tb_health;
  logic tb_vuln;

  int tests_ran;
  int tests_passed;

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

  //expect is what you hope {tb_health, tb_vuln} to be
  task verify_state(logic [2:0] expect);
    begin
      if ({tb_health, tb_vuln} == expect)
        tests_passed++;
      else
        $display("Error for test %0d: {health, vuln} expected was %0d, recieved %0d instead.", tests_ran, expect, {tb_health, tb_vuln})
      tests_ran++;
    end
  endtask

  initial begin
    $dumpfile("waveform.fst");
    $dumpvars;

    tests_ran=0;
    tests_passed=0;
 
    // Test 1: get hit for 2.99 seconds
    reset_state;
    tb_hit = 1'b1;
    repeat(299) @(posedge tb_clk);
    tb_hit = 1'b0;
    verify_state(3'b101);

    // Test 2: hit, heal, hit

    // Test 3: eliminated

    // Test 4: healed while invulnerable

    $display("Tests passed: %0d out of %0d.", tests_passed, tests_ran);
    $finish;
  end
endmodule