module MAC_array #(parameter int WIDTH = 8,
                   parameter int OUTPUT_PARALLEL_LANES = 4,
                   parameter int REDUCTION_PARALLEL_LANES = 4,
                   parameter int INPUT_COUNT = 784,
                   parameter int FINAL_CYCLE = (INPUT_COUNT + REDUCTION_PARALLEL_LANES - 1) / REDUCTION_PARALLEL_LANES
                   )
(
  input wire clk,
  input wire rst,
  // x_input can be shared or otherwise, it should be decided by the caller. Caller provides inputs per cycle
  input wire signed [WIDTH-1:0] one_cycle_operand_1 [OUTPUT_PARALLEL_LANES-1:0][REDUCTION_PARALLEL_LANES-1:0],
  input wire signed [WIDTH-1:0] one_cycle_operand_2 [OUTPUT_PARALLEL_LANES-1:0][REDUCTION_PARALLEL_LANES-1:0],
  output reg signed [2*WIDTH-1:0] accumulate [OUTPUT_PARALLEL_LANES-1:0],
  output reg [$clog2(FINAL_CYCLE)-1:0] cycles,
  output wire complete
);


  logic signed [2*WIDTH-1:0] one_cycle_accumulate_out [OUTPUT_PARALLEL_LANES-1:0][REDUCTION_PARALLEL_LANES-1:0];
  wire signed [2*WIDTH-1:0] one_cycle_adder_out [OUTPUT_PARALLEL_LANES-1:0];


  always_comb begin
    for (int output_lane = 0; output_lane < OUTPUT_PARALLEL_LANES; output_lane++) begin
      for (int reduction = 0; reduction < REDUCTION_PARALLEL_LANES; reduction++) begin
        one_cycle_accumulate_out[output_lane][reduction] = (one_cycle_operand_1[output_lane][reduction]
                                                          * one_cycle_operand_2[output_lane][reduction]);
      end
    end
  end
    // one_cycle_accumuate_out[i][j] -> xiwi
    // one_cycle_accumuate_out[i] -> [xiwi, xi+1*wi+1, xi+2*wi+2, xi+3*wi+3]
                                //-> signed_adder_tree -> xnwn
  for (genvar output_lane = 0; output_lane < OUTPUT_PARALLEL_LANES; output_lane++) begin : g_adder_tree
    signed_adder_tree #(.WIDTH(2*WIDTH), .INPUT_COUNT(REDUCTION_PARALLEL_LANES))
                      add (.in(one_cycle_accumulate_out[output_lane]), .out(one_cycle_adder_out[output_lane]));
    // adder tree output would be 2*WIDTH + log2(REDUCTION_PARALLEL_LANES) bits wide
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      cycles <= 0;
      accumulate <= '{default: '0};
    end
    else begin
      if (cycles < FINAL_CYCLE) begin
        cycles <= cycles + 1;
        for (int i = 0; i < OUTPUT_PARALLEL_LANES; i++)
            accumulate[i] <= accumulate[i] + one_cycle_adder_out[i];
      end
    end
  end

  assign complete = (cycles >= FINAL_CYCLE) ? 1 : 0;
endmodule
