interface systolic_array_os_if
    import tb_pkg::*;
(
    input  logic clk
);
    logic       unload;
    sa_data_t   d_i;
    sa_weight_t w_i;
    sa_sum_t    s_i;
    sa_data_t   d_o;
    sa_weight_t w_o;
    sa_sum_t    s_o;
endinterface : systolic_array_os_if
