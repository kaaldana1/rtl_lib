module sychronous_counter_4_bit_with_overflow_v1(
  input wire clk,
  input wire rst,
  input wire en,
  output reg[3:0] count,
  output wire of
);

  always_ff @(posedge clk) begin
  if (rst) begin
      count <= 0;
  end
  else if (en) begin
      count <= count + 4'd1;
  end
  end

  assign of = en && (count == 4'b1111);

endmodule
