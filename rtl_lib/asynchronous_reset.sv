module asynchronous_reset(
  input wire clk,
  input wire reset,
  input wire d,
  output reg q
);

  always_ff @(posedge clk or negedge reset) begin
    if (~reset) begin
      q <= 0;
    end
    else begin
      q <= d;
    end
  end

endmodule
