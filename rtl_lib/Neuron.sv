/*
data feeder ---inputs, weights, biases--> dense layer----|
                                               |         |
                                            biases   inputs,weights
                                               |         |
                                               |         |     Mac array
                                               |         |---> output lane 0
                                               |         |---> output lane 1
                                               |         |---> output lane 2
                                               |_________|---> output lane 3
                                               |  accumulate complete
                                               V
                                            neuron -> intermediate value -> ReLU -> output
*/

module Neuron #(parameter int WIDTH = 8,
                parameter int ACCUMULATOR_WIDTH = 8)
(
  input wire signed [WIDTH-1:0] bias, // should bias keep to the same size as everything else?
  input wire signed [ACCUMULATOR_WIDTH-1:0] accumulate,
  output wire signed [WIDTH-1:0] activate
);
    wire signed [ACCUMULATOR_WIDTH-1:0] intermediate_value;
    assign intermediate_value = accumulate + bias;
    ReLU #(.WIDTH(WIDTH)) activation_function (.x(intermediate_value), .y(activate));
endmodule
