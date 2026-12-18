/*
 * four bit register (DFF).  On the rising edge of the `clock`
 * signal, the value of `d` is copied to `q` if `clear_n` is
 * high (inactive).  If `clear_n` is low (active), set the value
 * of `q` to 0.
 */
module Register #(parameter N = 4, parameter START_VALUE = 0)(
    input logic clock,
    input logic clear_n,
	 input logic reset_n,
    input logic [N-1:0] d,
    output logic [N-1:0] q
);
// Update `q` only on the rising edge of `clock`
always_ff @(posedge clock or negedge reset_n) begin
    if (reset_n == 1'b0) begin
        // Set `q` to 0 when `clear_n` is low (active)
        q <= START_VALUE;
		  end 
	 else if (clear_n == 1'b0) begin
		  q <= START_VALUE;
		  end 
    else begin
        // Set `q` to `d` on `clock` rising edge
        q <= d;
    end
end

endmodule
