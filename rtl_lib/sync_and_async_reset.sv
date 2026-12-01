module sync_and_async_reset(
  input wire arst, // active high asynchronous reset
  input wire srst, // active high synchronous reset
  input wire d,
  input wire clk,
  output reg q
);

  always_ff @(posedge clk, posedge arst) begin
  if (arst)
      q <= 0;
  else begin
      if (srst)
          q <= 0;
      else
          q <= d;
  end
  end

endmodule
