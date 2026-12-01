// output width =  width + [log2(Input count)],
// since each W-bit signed number requires an output width of at
// least W + 1 bits to prevent overflow
module signed_adder_tree #(parameter int WIDTH = 8, parameter int INPUT_COUNT = 4) (
  input wire signed [WIDTH-1:0] in [INPUT_COUNT-1:0],
  output wire signed [(WIDTH + $clog2(INPUT_COUNT)-1):0] out
);
  localparam int STAGES = $clog2(INPUT_COUNT);
  localparam int MAX_NODES = 1 << STAGES;

  // array of wires
  // Each node gets the final max width insitead of declaring each level progressively wider
  // STAGES + 1 stages,
    // each containing MAX_NODES values,
    //   where each value is WIDTH + STAGES bits wide
  wire signed [(WIDTH+STAGES-1):0] tree_stage [STAGES:0][MAX_NODES-1:0];

    for (genvar i = 0; i < MAX_NODES; i++) begin : g_input_stage
      if (i < INPUT_COUNT) begin
        assign tree_stage[0][i] = in[i]; // sign extend data to node width
      end
      else begin
        // handles any non power of two input counts by zeroing out the extra nodes,
        // which will be added to the sum
        assign tree_stage[0][i] = '0;
      end
    end

  // inner loop accounts for number of additions at each stage
  // Since each stage pairs its inputs, it produces half as many outputs.
  // each inner iteration creates on sum
  for (genvar stage = 0; stage < STAGES; stage++) begin : g_adder_tree
    for (genvar node = 0; node < MAX_NODES >> (stage + 1); node++) begin : g_adder_nodes
      assign tree_stage[stage + 1][node] = tree_stage[stage][node * 2] + tree_stage[stage][node * 2 + 1];
    end
  end

  assign out = tree_stage[STAGES][0];
endmodule
