module moore_machine_sequence_detector(
  input wire clk,
  input wire rst,
  input din, // serial line
  output wire detected // goes high for one full cycle
);
  localparam s0 = 3'b000, s1 = 3'b001, s2 = 3'b010, s3 = 3'b011, s4 = 3'b100;

  reg[2:0] state;
  reg[2:0] next_state;


  always_comb begin
      case(state)
      s0: next_state = (din == 1) ? s1: s0;
      s1: next_state = (din == 1) ? s2: s0;
      s2: next_state = (din == 0) ? s3: s2;
      s3: next_state = (din == 1) ? s4: s0;
      s4: next_state = (din == 0) ? s0: s2;
      default: next_state = state;
      endcase
  end

  always_ff @(posedge clk) begin
      if (rst)
          state <= s0;
      else
          state <= next_state;
  end

  // my idea is that detected will be 1 cycle regardless because state will only be in s4 for one cycle before din changes it out of s4
  assign detected = (state == s4);
endmodule
