module mealy_machine_sequence_detector(
  input wire clk,
  input wire rst,
  input din, // serial line
  output wire detected
);
  localparam s0 = 2'b00, s1 = 2'b01, s2 = 2'b10, s3 = 2'b11;

  reg[1:0] state;
  reg[1:0] next_state;


  always_comb begin
      case(state)
      s0: next_state = (din == 1) ? s1: s0;
      s1: next_state = (din == 1) ? s2: s0;
      s2: next_state = (din == 0) ? s3: s2;
      s3: next_state = (din == 1) ? s1: s0;
      default: next_state = state;
      endcase
  end

  always_ff @(posedge clk) begin
      if (rst)
          state <= s0;
      else
          state <= next_state;
  end

  assign detected = (state == s3) & (din == 1);

endmodule
