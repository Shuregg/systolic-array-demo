package tb_pkg;
    // Stimulus parameters
    parameter realtime CLOCK_PERIOD = 1;

    // Systolic array parameters
    parameter int unsigned ARR_W    = 3;
    parameter int unsigned ARR_H    = 3;

    // Processing element (PE) parameters
    parameter int unsigned DATA_W   = 8;
    parameter int unsigned WEIGHT_W = 8;
    parameter int unsigned SUM_W    = 32;

    typedef logic [ARR_H - 1 : 0][DATA_W   - 1 : 0] sa_data_t;
    typedef logic [ARR_W - 1 : 0][WEIGHT_W - 1 : 0] sa_weight_t;
    typedef logic [ARR_H - 1 : 0][SUM_W    - 1 : 0] sa_sum_t;

    typedef logic [DATA_W   - 1 : 0] pe_data_t;
    typedef logic [WEIGHT_W - 1 : 0] pe_weight_t;
    typedef logic [SUM_W    - 1 : 0] pe_sum_t;

endpackage : tb_pkg
