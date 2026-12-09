`timescale 1ns/1ps

module tb_lasertag;

  logic tb_clk;
  logic tb_nrst;
  logic tb_start;
  logic tb_hit;
  logic tb_heal;
  logic tb_timer_done;
  logic [1:0] tb_health;
  logic tb_vuln;

  int tests_ran;
  int tests_passed;

  mainLogicFlow DUT (
    .clk       (tb_clk),
    .nrst      (tb_nrst),
    .start     (tb_start),
    .hit       (tb_hit),
    .heal      (tb_heal),
    .timer_done(tb_timer_done),
    .health    (tb_health),
    .vuln      (tb_vuln)
  );

  timer TMR (
    .CLK       (tb_clk),
    .nRST      (tb_nrst),
    .vuln      (tb_vuln),
    .timer_done(tb_timer_done)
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
      tb_hit   = 1'b0;
      tb_heal  = 1'b0;
      tb_nrst  = 1'b0;
      repeat(2) @(posedge tb_clk);
      @(negedge tb_clk);
      tb_nrst = 1'b1;
    end
  endtask

  task press_start;
    begin
      @(negedge tb_clk); tb_start = 1'b1;
      @(negedge tb_clk); tb_start = 1'b0;
    end
  endtask

  task press_hit;
    begin
      @(negedge tb_clk); tb_hit = 1'b1;
      @(negedge tb_clk); tb_hit = 1'b0;
    end
  endtask

  task press_heal;
    begin
      @(negedge tb_clk); tb_heal = 1'b1;
      @(negedge tb_clk); tb_heal = 1'b0;
    end
  endtask

  task wait_cycles(int n);
    begin
      repeat(n) @(negedge tb_clk);
    end
  endtask

  //expected is what you hope {tb_health, tb_vuln} to be
  task verify_state(logic [2:0] expected);
    begin
      tests_ran++;
      if ({tb_health, tb_vuln} == expected)
        tests_passed++;
      else
        $display("Error for test %0d: {health, vuln} expected was %b, received %b instead.",
                 tests_ran, expected, {tb_health, tb_vuln});
    end
  endtask

  initial begin
    $dumpfile("waveform.fst");
    $dumpvars;

    tests_ran = 0;
    tests_passed = 0;

    // Test 1: get hit for 2.99 seconds
    $display("Test 1: Invulnerability...");
    reset_state;
    press_start;
    verify_state(3'b111);
    press_hit;
    verify_state(3'b100);
    repeat(10) press_hit;
    verify_state(3'b100);
    wait_cycles(270);
    verify_state(3'b100);
    wait_cycles(15);
    verify_state(3'b101);

    // Test 2: hit, heal, hit
    $display("Test 2: Healing...");
    reset_state;
    press_start;
    press_hit;
    wait_cycles(305);
    verify_state(3'b101);
    press_heal;
    verify_state(3'b111);
    press_heal;
    verify_state(3'b111);
    press_hit;
    verify_state(3'b100);

    // Test 3: eliminated
    $display("Test 3: Elimination...");
    reset_state;
    press_start;
    press_hit;  wait_cycles(305);
    press_hit;  wait_cycles(305);
    verify_state(3'b011);
    @(negedge tb_clk); tb_hit = 1'b1;
    @(negedge tb_clk); tb_hit = 1'b0;
    verify_state(3'b000);
    @(negedge tb_clk);
    verify_state(3'b001);
    press_hit;
    verify_state(3'b001);

    // Test 4: healed while invulnerable
    $display("Test 4: Healing edge case...");
    reset_state;
    press_start;
    press_hit;
    press_heal;
    verify_state(3'b110);
    wait_cycles(305);
    verify_state(3'b111);
    @(negedge tb_clk); tb_hit = 1'b1; tb_heal = 1'b1;
    @(negedge tb_clk); tb_hit = 1'b0; tb_heal = 1'b0;
    verify_state(3'b110);

    $display("Tests passed: %0d out of %0d.", tests_passed, tests_ran);
    $finish;
  end
endmodule