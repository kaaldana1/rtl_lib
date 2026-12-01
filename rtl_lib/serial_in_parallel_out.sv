module serial_in_parallel_out #(parameter int WIDTH = 8) (
  input wire clk,
  input wire rst,
  input wire sample,
  input wire serial_in,
  output reg [WIDTH-1:0] parallel_out,
  output reg valid
);
  reg [WIDTH-1:0] buffer;
  reg [$clog2(WIDTH+1) - 1:0] bits_sampled;

  wire publish_on_next_edge;

  initial begin
    if (WIDTH < 1)
      $fatal(1, "WIDTH must be >= 1");
  end
  // my idea is that bits_sampled will only update on the next edge, so it
  // wont be possible to both load the last bit and publish if
  // we have to wait for the bits_sampled = WIDTH
  // if we raise publish one sample before, it will know to publish on the next cycle along with receiving the last bit
  assign publish_on_next_edge = (bits_sampled == WIDTH - 1 && sample);

  always_ff @(posedge clk) begin
    if (rst) begin
      parallel_out <= 0;
      buffer <= 0;
      bits_sampled <= 0;
      valid <= 0;
    end
    else begin
      if (sample && bits_sampled <= WIDTH) begin
        // MSB first
        // buffer <= { buffer[WIDTH-2:0], serial_in };
        buffer <= buffer << 1;
        buffer[0] <= serial_in;
        bits_sampled <= bits_sampled + 1;
      end

      if (publish_on_next_edge) begin
        // if we did just the buffer, parallel out will see the old buffer (before clock edge)
        // and would then be missing the bit that was also receive on this same edge
        // parallel_out <= { buffer[WIDTH-2:0], serial_in };
        parallel_out <= buffer << 1;
        parallel_out[0] <= serial_in;
        bits_sampled <= 0;
        valid <= 1;
      end
      else valid <= 0;
    end

  end

endmodule
