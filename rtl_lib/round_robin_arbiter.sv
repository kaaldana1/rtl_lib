module round_robin_arbiter #(parameter int N = 4) (
  input wire clk,
  input wire rst,
  input wire [N-1:0] request,
  input wire accept,
  output logic [N-1:0] grant
);
  reg [$clog2(N)-1:0] priority_search_here_reg;
  logic [$clog2(N)-1:0] priority_search_here;

  wire [N-1:0] area_ahead;
  wire [N-1:0] area_behind;
  wire [$clog2(N)-1:0] found_ahead;
  wire [$clog2(N)-1:0] found_behind;
  wire [1:0] valid;
  logic [$clog2(N)-1:0] grant_index;

    /*
    The standard priority encoder
    Start search is at index 1:
        MSB POS:  5 4 3 2 | 1 0
            Req:  0 1 0 0 | 0 1 -> Grant should be 0 0 0 0 0 1
           Area behind|Area ahead
    */

  assign area_ahead = ((request << N - 1 - priority_search_here_reg) >> N - 1 - priority_search_here_reg);
  // area_behind does not need the same truncation as area_ahead
  // Encoder returns MSB so area_ahead is a don't care if anything in area_behind is high
  // If nothing in area_behind is high, but something in aread_ahead is high, encoder for area_behind will return valid[1] = 1
    // But that's okay because found_behind would be a don't care (since there would be a valid found_ahead)
  // If there is neither found ahead nor found behind, then valid[1] = 0
  assign area_behind = request;
  priority_encoder #(.N(N)) pe_ahead (.decoded(area_ahead), .encoded(found_ahead), .valid(valid[0]));
  priority_encoder #(.N(N)) pe_behind (.decoded(area_behind), .encoded(found_behind), .valid(valid[1]));

  always_comb begin
    grant = (N)'(0);
    grant_index = 0;
    priority_search_here = priority_search_here_reg;
    grant_index = (valid[0]) ? found_ahead : found_behind;
    grant[grant_index] = (valid[1]) ? 1 : 0;

    // accept can be pending when grant is already determined. in this case, wait for accept to go high before
    // attempting to seek the next grant, or else we might lose the current grant when accept is currently pending at 0
    if (accept && grant != 0) begin
      priority_search_here = (grant_index == 0) ? ($clog2(N))'(N - 1) : grant_index - 1;
    end
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      priority_search_here_reg <= 0;
    end
    else begin
        priority_search_here_reg <= priority_search_here;
    end
  end

endmodule
