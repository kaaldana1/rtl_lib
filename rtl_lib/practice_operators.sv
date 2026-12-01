module practice_operators #(parameter int WIDTH = 8, parameter int NEW_WIDTH = 16,
                            parameter int W = 8, parameter int V = 16) (
    input wire signed [WIDTH-1:0] a,
    input wire [W-1:0] x,
    input wire [V-1:0] y,
    output logic signed [NEW_WIDTH-1:0] out_1,
    output logic signed [(W*3)-1:0] out_2,
    output wire out_3
);
    logic [W-1:0] all_ones;
    logic [2*W-1:0] pad;
    always_comb begin
      // Drill 1: Write a module that takes input wire signed [7:0] a
      // and produces output wire signed [15:0] y equal to a sign-extended,
      // using concatenation and replication explicitly (don’t just write y = a).
      // Then answer: if a were declared unsigned, would assign y = a;
      // still zero-extend or sign-extend, and why?
        // My answer: It would zero-extend
      out_1 = {{(NEW_WIDTH - WIDTH){a[WIDTH-1]}}, a};

      // Drill 2: Write a module with parameter W = 8 that outputs all_ones
      // (W bits, all 1s) and pad (2*W bits, with the input x in the lower
      // half and zeros above), using only replication and concatenation.
      all_ones = {W{1'b1}};
      pad = {{W{1'b0}}, W'(x)};
      out_2 = {all_ones, pad};
  end

      // Drill 3: Write a one-line assign that outputs 1 only when a
      // 16-bit input is all zeros, using a reduction operator rather than == 0.
      assign out_3 = ~|y;
endmodule
