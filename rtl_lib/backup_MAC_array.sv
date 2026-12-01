/*

module backup_MAC_array #(parameter int WIDTH = 8,
                   parameter int OUTPUT_PARALLEL_LANES = 4,
                   parameter int REDUCTION_PARALLEL_LANES = 4,
                   parameter int INPUT_COUNT = 784)
(
  input wire clk,
  input wire rst,
  input wire signed [WIDTH-1:0] x_input [OUTPUT_PARALLEL_LANES-1:0][INPUT_COUNT-1:0],
  input wire signed [WIDTH-1:0] weight [OUTPUT_PARALLEL_LANES-1:0][INPUT_COUNT-1:0],
  output reg signed [WIDTH-1:0] accumulate [OUTPUT_PARALLEL_LANES-1:0],
  output reg complete
);

  localparam int FINAL_CYCLE = ceil(INPUT_COUNT / REDUCTION_PARALLEL_LANES);

  wire signed [WIDTH-1:0] one_cycle_x_input [OUTPUT_PARALLEL_LANES-1:0][REDUCTION_PARALLEL_LANES-1:0];
  wire signed [WIDTH-1:0] one_cycle_weight [OUTPUT_PARALLEL_LANES-1:0][REDUCTION_PARALLEL_LANES-1:0];
  wire signed [WIDTH-1:0] one_cycle_accumulate_out [OUTPUT_PARALLEL_LANES-1:0][REDUCTION_PARALLEL_LANES-1:0];
  wire signed [WIDTH-1:0] one_cycle_adder_out [OUTPUT_PARALLEL_LANES-1:0];

  logic [$clog2(FINAL_CYCLE)-1:0] cycle;

  // if reduction parallel = 4, each clock cycle can complete 4 xi*wi per neuron
  for (genvar i = 0; i < OUTPUT_PARALLEL_LANES; i++) begin : g_parallel_output_x_input
    for (genvar j = 0; j < REDUCTION_PARALLEL_LANES; j++) begin : g_subset_x_input
      assign one_cycle_x_input[i][j] = x_input[i][cycle * REDUCTION_PARALLEL_LANES * j];
    end
  end

  for (genvar i = 0; i < OUTPUT_PARALLEL_LANES; i++) begin : g_parallel_output_weight
    for (genvar j = 0; j < REDUCTION_PARALLEL_LANES; j++) begin : g_subset_weight
      assign one_cycle_weight[i][j] = weight[i][cycle * REDUCTION_PARALLEL_LANES * j];
    end
  end

  for (genvar i = 0; i < OUTPUT_PARALLEL_LANES; i++) begin : g_parallel_output
    for (genvar j = 0; j < REDUCTION_PARALLEL_LANES; j++) begin : g_parallel_reduction
      MAC #(.WIDTH(WIDTH)) mac_unit ( .accumulate(accumulate[i]),
                                      .x_input(one_cycle_x_input[i][j]),
                                      .weight(one_cycle_weight[i][j]),
                                      .accumulate_out(one_cycle_accumulate_out[i][j]));
    end
    // one_cycle_accumuate_out[i][j] -> xiwi
    // one_cycle_accumuate_out[i] -> [xiwi, xi+1*wi+1, xi+2*wi+2, xi+3*wi+3]
                                //-> signed_adder_tree -> xnwn
    signed_adder_tree #(.WIDTH(WIDTH), .INPUT_COUNT(REDUCTION_PARALLEL_LANES))
                      add (.in(one_cycle_accumulate_out[i]), .out(one_cycle_adder_out[i]));
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      cycles <= 0;
      accumulate <= '{default: '0};
      complete <= 0;
    end
    else begin
      if (cycle < FINAL_CYCLE) begin
        cycle <= cycles + 1;
        for (int i = 0; i < OUTPUT_PARALLEL_LANES; i++)
            accumulate[i] = accumulate[i] + one_cycle_adder_out[i];
      end
      else begin
        complete <= 1;
      end
    end
  end

endmodule
*/
