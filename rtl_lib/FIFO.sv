module FIFO #(parameter int WIDTH=8, parameter int DEPTH=8) (
  input clk,
  input rst,
  input wire in,
  input wire [WIDTH-1:0] write_line,
  input wire out,
  output reg [WIDTH-1:0] read_line,
  output wire full, // will drive LEDs
  output wire empty
);

  // unpacked memory
  reg [WIDTH-1:0] memory_array[DEPTH-1:0];
  reg [$clog2(DEPTH)-1:0] read_address;
  reg [$clog2(DEPTH)-1:0] write_address;

  wire [$clog2(DEPTH)-1:0] next_read_address;
  wire [$clog2(DEPTH)-1:0] next_write_address;

  initial begin
    if (DEPTH < 2)
      $fatal(1, "DEPTH must be >= 2");

    if (WIDTH < 1)
      $fatal(1, "WIDTH must be >= 1");
  end

  /* full is when write catches up with read, so write == read
     empty is when read catches up with read, so read == write
     That makes write == read an ambigious condition
     This system sacrifices one slot to disambiguate the condition:
        full will go high when next_write == read
  */
    assign next_read_address = (read_address + 1 == DEPTH) ? 0 : read_address + 1;
    assign next_write_address = (write_address + 1 == DEPTH) ? 0 : write_address + 1;

    assign empty = (read_address == write_address);
    assign full = (next_write_address == read_address);

  always_ff @(posedge clk) begin
    if (rst) begin
      read_address <= 0;
      write_address <= 0;
    end

    else begin

      if (in) begin
        if (!full) begin
          memory_array[write_address] <= write_line;
          write_address <= next_write_address;
        end
      end

      if (out) begin
        if (!empty) begin
          read_line <= memory_array[read_address];
          read_address <= next_read_address;
        end
      end

    end

  end


endmodule
