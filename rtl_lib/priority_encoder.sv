module priority_encoder #(parameter int N = 4) (
  input wire [N-1:0] decoded,
  output logic [$clog2(N)-1:0] encoded,
  output logic valid
);
  always_comb begin
    encoded = 0;
    valid = 0;
    for (int i = 0; i < N; i++) begin
      if (decoded[i]) begin
        encoded = $clog2(N)'(i);
        valid = 1;
      end
    end
  end
endmodule
