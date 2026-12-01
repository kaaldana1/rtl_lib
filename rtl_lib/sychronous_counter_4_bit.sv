module sychronous_counter_4_bit(
  input wire clk,
  input wire rst,
  input wire en,
  output reg[3:0] count
);

  always_ff @(posedge clk) begin
  if (rst)
      count <= 0;
  else if (en)
      count <= count + 4'd1;
  end
endmodule
