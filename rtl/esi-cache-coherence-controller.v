module esi_cache_controller (
  input  wire clk,
  input  wire resetn,
  input  wire cpu_read_req,
  input  wire cpu_write_req,
  input  wire ext_read_miss,
  input  wire ext_write_miss,
  input  wire ext_invalidate_req,

  output reg  [1:0] current_state,
  output wire state_i,
  output wire state_s,
  output wire state_e,
  output wire bus_read_req,
  output wire bus_write_req,
  output wire bus_invalidate_req
);

  localparam [1:0] I = 2'd0,
                   S = 2'd1,
                   E = 2'd2,
                   UNUSED_11 = 2'd3;

  reg [1:0] next_state;

  reg next_bus_read_req;
  reg next_bus_write_req;
  reg next_bus_invalidate_req;

  reg bus_read_req_r;
  reg bus_write_req_r;
  reg bus_invalidate_req_r;

  always @(*) begin

    next_state              = current_state;
    next_bus_read_req       = 1'b0;
    next_bus_write_req      = 1'b0;
    next_bus_invalidate_req = 1'b0;

    case (current_state)

      I: begin
        if (ext_write_miss || ext_invalidate_req) begin
          next_state = I;
        end
        else if (ext_read_miss) begin
          next_state = I;
        end
        else if (cpu_write_req) begin
          next_state = E;
          next_bus_write_req = 1'b1;
        end
        else if (cpu_read_req) begin
          next_state = S;
          next_bus_read_req = 1'b1;
        end
        else begin
          next_state = I;
        end
      end

      S: begin
        if (ext_write_miss || ext_invalidate_req) begin
          next_state = I;
        end
        else if (ext_read_miss) begin
          next_state = S;
        end
        else if (cpu_write_req) begin
          next_state = E;
          next_bus_invalidate_req = 1'b1;
        end
        else begin
          next_state = S;
        end
      end

      E: begin
        if (ext_write_miss || ext_invalidate_req) begin
          next_state = I;
        end
        else if (ext_read_miss) begin
          next_state = S;
        end
        else begin
          next_state = E;
        end
      end

      default: begin
        if (ext_write_miss || ext_invalidate_req) begin
          next_state = I;
        end
        else if (ext_read_miss) begin
          next_state = I;
        end
        else begin
          next_state = I;
        end
      end

    endcase
  end

  always @(posedge clk) begin

    if (!resetn) begin
      current_state        <= I;
      bus_read_req_r       <= 1'b0;
      bus_write_req_r      <= 1'b0;
      bus_invalidate_req_r <= 1'b0;
    end
    else begin
      current_state        <= next_state;
      bus_read_req_r       <= next_bus_read_req;
      bus_write_req_r      <= next_bus_write_req;
      bus_invalidate_req_r <= next_bus_invalidate_req;
    end

  end

  assign bus_read_req       = bus_read_req_r;
  assign bus_write_req      = bus_write_req_r;
  assign bus_invalidate_req = bus_invalidate_req_r;

  assign state_i = (current_state == I);
  assign state_s = (current_state == S);
  assign state_e = (current_state == E);

endmodule