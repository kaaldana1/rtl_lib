module synchronous_reset(
  input wire rst, // active high synchronous reset
  input wire d,
  input wire clk,
  output reg q
);

  always_ff @(posedge clk) begin
  if (rst)
      q <= 0;
  else
      q <= d;
  end

endmodule
