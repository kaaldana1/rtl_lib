module ReLU #(parameter int WIDTH = 16) (
    input wire signed [WIDTH-1:0] x,
    output wire signed [WIDTH-1:0] y
);
    initial begin
      if (WIDTH < 1)
        $fatal(1, "WIDTH must be at least 1");
    end
    // i believe checking the MSB directly is cheaper than a signed comparison
    // This would just be a mux, with x[WIDTH-1] as the selector
    assign y = (x[WIDTH-1]) ? '0 : x;
endmodule
