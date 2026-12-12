module systolic_array_os #(
    parameter int unsigned ARR_W    = 3
,   parameter int unsigned ARR_H    = 3
,   parameter int unsigned DATA_W   = 8
,   parameter int unsigned WEIGHT_W = 8
,   parameter int unsigned SUM_W    = 32
) (
    input  logic                                   clk_i
,   input  logic                                   unload_i

,   input  logic [0 : ARR_H - 1][DATA_W   - 1 : 0] data_i
,   input  logic [0 : ARR_W - 1][WEIGHT_W - 1 : 0] weight_i
,   input  logic [0 : ARR_H - 1][SUM_W    - 1 : 0] sum_i

,   output logic [0 : ARR_H - 1][DATA_W   - 1 : 0] data_o
,   output logic [0 : ARR_W - 1][WEIGHT_W - 1 : 0] weight_o
,   output logic [0 : ARR_H - 1][SUM_W    - 1 : 0] sum_o

);

    logic [0 : (ARR_H    ) - 1][0 : (ARR_W + 1) - 1][DATA_W   - 1 : 0] data_bus;
    logic [0 : (ARR_H + 1) - 1][0 : (ARR_W    ) - 1][WEIGHT_W - 1 : 0] weight_bus;
    logic [0 : (ARR_H    ) - 1][0 : (ARR_W + 1) - 1][SUM_W    - 1 : 0] sum_bus;

    for (genvar i = 0; i < ARR_H; i++) begin : g_sa_row
        for (genvar j = 0; j < ARR_W; j++) begin : g_sa_col
            pe_os #(
                .DATA_W   ( DATA_W   )
            ,   .WEIGHT_W ( WEIGHT_W )
            ,   .SUM_W    ( SUM_W    )
            ) u_pe (
                .clk_i    ( clk_i                  )
            ,   .unload_i ( unload_i               )
            ,   .data_i   ( data_bus   [i][j]      )
            ,   .weight_i ( weight_bus [i][j]      )
            ,   .sum_i    ( sum_bus    [i][j]      )
            ,   .data_o   ( data_bus   [i][j + 1]  )
            ,   .weight_o ( weight_bus [i + 1][j]  )
            ,   .sum_o    ( sum_bus    [i][j + 1]  )
            );
        end
    end

`ifndef USE_ALWAYS_COMB_WITH_FOR_LOOP_FOR_CONNECTION
    for (genvar i = 0; i < ARR_H; i++) begin : g_connect_hor
        assign data_bus[i][0] = data_i[i];
        assign sum_bus[i][0]  = sum_i[i];
        assign data_o[i]      = data_bus[i][(ARR_W + 1) - 1];
        assign sum_o[i]       = sum_bus[i][(ARR_W + 1) - 1];
    end

    for (genvar j = 0; j < ARR_W; j++) begin : g_connect_ver
        assign weight_bus[0][j] = weight_i[j];
        assign weight_o[j]      = weight_bus[(ARR_H + 1) - 1][j];
    end
`else
    always_comb begin : top_down_signal_connection
        for (int unsigned i = 0; i < ARR_H; i++) begin : connect_hor
            data_bus[i][0] = data_i[i];
            sum_bus[i][0]  = sum_i[i];
            data_o[i]      = data_bus[i][(ARR_W + 1) - 1];
            sum_o[i]       = sum_bus[i][(ARR_W + 1) - 1];
        end
    end
    always_comb begin : left2right_signal_connection
        for (int unsigned j = 0; j < ARR_W; j++) begin : connect_ver
            weight_bus[0][j] = weight_i[j];
            weight_o[j]      = weight_bus[(ARR_H + 1) - 1][j];
        end
    end
`endif

    initial begin : validate_parameters
        if (!ARR_W)
            $fatal(-1, "ARR_W parameter cannot be equal to zero!");
        if (!ARR_H)
            $fatal(-1, "ARR_H parameter cannot be equal to zero!");
    end : validate_parameters

endmodule : systolic_array_os
