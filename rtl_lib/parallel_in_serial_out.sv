module parallel_in_serial_out #(parameter int WIDTH = 8) (
  input wire clk,
  input wire rst,
  input wire load,
  input wire shift,
  input wire [WIDTH-1:0] parallel_in,
  output wire serial_out,
  output wire busy
);
  reg [WIDTH-1:0] buffer;
  reg [$clog2(WIDTH + 1)-1:0] bits_need_transfer;

  initial begin
    if (WIDTH < 1)
      $fatal(1, "WIDTH must be >= 1");
  end

  assign busy = (bits_need_transfer != 0);

  always_ff @(posedge clk) begin
    if (rst) begin
      buffer <= 0;
      bits_need_transfer <= 0;
    end
    else begin
      if (load) begin
        buffer <= parallel_in;
        bits_need_transfer <= WIDTH;
      end
      else if (busy && shift) begin
        buffer <= buffer << 1;
        bits_need_transfer <= bits_need_transfer - 1;
      end
    end
  end

  assign serial_out = (busy) ? buffer[WIDTH-1] : 0; // when idle, output should be 0

endmodule
