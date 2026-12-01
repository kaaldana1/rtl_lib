// The dense layer will instantiate the MACS.
// typically id like a shared MAC array and a scheduling system for when several hidden layers
// are involved, but for now a simpler design for a single hidden layer will do

// 782 input x 128 neurons = 100352 MAC operations
// If 20 MACs are instantiated, I think an optimal config is:
  // 4 MACs that do work across inputs (eg MAC_1 does x0 * w0, MAC_2 does x1 * w1 etc...)
    // less serial work for the actual linear expression, so shorter cycles per neuron
  // That gives us max of 5 processing streams
    // More neurons done in parallel
  // A group would have 5 neurons and will need ceil(784/4) = 196 cycles to finish
  // There are 26 groups, so in total 5096 cycles for the entire hidden layer

// If we gave all 20 MACs one neuron at a time, that is 40 cycles to complete a neuron
// But 128 neurons finished sequentually would take 128 * 40 = 5120 cycles

module dense_layer #(parameter int WIDTH = 8,
                   parameter int OUTPUT_PARALLEL_LANES = 4,
                   parameter int REDUCTION_PARALLEL_LANES = 4,
                   parameter int INPUT_COUNT = 784,
                   parameter int NEURON_COUNT = 128)
(
  input wire clk,
  input wire rst,
  input wire signed [WIDTH-1:0] x_input [INPUT_COUNT-1:0],
  input wire signed [WIDTH-1:0] weight [NEURON_COUNT-1:0][INPUT_COUNT-1:0],
  input wire signed [WIDTH-1:0] bias [NEURON_COUNT-1:0],
  output wire signed [WIDTH-1:0] activate [NEURON_COUNT-1:0],
  output wire complete
);
  localparam int FINAL_CYCLE = (INPUT_COUNT + REDUCTION_PARALLEL_LANES - 1) / REDUCTION_PARALLEL_LANES;

  // since this is fully connected, each neuron can share the same input
  wire signed [WIDTH-1:0] one_cycle_x_input [OUTPUT_PARALLEL_LANES-1:0][REDUCTION_PARALLEL_LANES-1:0];
  wire signed [WIDTH-1:0] one_cycle_weight [OUTPUT_PARALLEL_LANES-1:0][REDUCTION_PARALLEL_LANES-1:0];
  wire signed [2*WIDTH-1:0] accumulate [OUTPUT_PARALLEL_LANES-1:0];
  wire process_next;
  logic [$clog2(FINAL_CYCLE)-1:0] cycles;

  for (genvar i = 0; i < OUTPUT_PARALLEL_LANES; i++) begin : g_parallel_output_x_input
    for (genvar j = 0; j < REDUCTION_PARALLEL_LANES; j++) begin : g_subset_x_input
      assign one_cycle_x_input[i][j] = x_input[i][cycles * REDUCTION_PARALLEL_LANES * j];
    end
  end

  for (genvar i = 0; i < OUTPUT_PARALLEL_LANES; i++) begin : g_parallel_output_weight
    for (genvar j = 0; j < REDUCTION_PARALLEL_LANES; j++) begin : g_subset_weight
      assign one_cycle_weight[i][j] = weight[i][cycles * REDUCTION_PARALLEL_LANES * j];
    end
  end

  MAC_array #() mac_array (.clk(clk), .rst(rst), .complete(complete), .cycles(cycles),
                           .one_cycle_operand_1(one_cycle_x_input),
                           .one_cycle_operand_2(one_cycle_weight),
                           .accumulate(accumulate));

  always_ff @(posedge clk) begin
    if (rst) begin
      cycles <= 0;
    end
    else begin
      if (complete) begin

      end
    end
  end

endmodule
