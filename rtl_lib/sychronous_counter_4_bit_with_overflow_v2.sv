module sychronous_counter_4_bit_with_overflow_v2(
  input wire clk,
  input wire rst,
  input wire en,
  output reg[3:0] count,
  output reg of
);

  always_ff @(posedge clk) begin
    if (rst) begin
        count <= 0;
        of <= 0;
    end
    else if (en) begin
        // for non-blocking, all RHS is evaluated first, using values that
        // existed BEFORE the clock edge
        count <= count + 4'd1; // old count + 1
        of <= count == 4'b1111;
    end
  end

endmodule
