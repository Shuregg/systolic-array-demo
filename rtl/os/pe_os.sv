module pe_os #(
    parameter int unsigned DATA_W   = 8
,   parameter int unsigned WEIGHT_W = 8
,   parameter int unsigned SUM_W    = 32
) (
    input  logic                    clk_i
,   input  logic                    unload_i

,   input  logic [DATA_W   - 1 : 0] data_i
,   input  logic [WEIGHT_W - 1 : 0] weight_i
,   input  logic [SUM_W    - 1 : 0] sum_i

,   output logic [DATA_W   - 1 : 0] data_o
,   output logic [WEIGHT_W - 1 : 0] weight_o
,   output logic [SUM_W    - 1 : 0] sum_o
);
    // Local parameters
    localparam int unsigned MulWidth = DATA_W + WEIGHT_W;
`ifdef WIP
    localparam int unsigned minSizeOfPrintedPE = 5;
`endif

    // Declaration of registers
    logic [DATA_W   - 1 : 0] data_ff;
    logic [WEIGHT_W - 1 : 0] weight_ff;
    logic [SUM_W    - 1 : 0] sum_ff;

    // Next state signals of registers
    logic [DATA_W   - 1 : 0] data_next;
    logic [WEIGHT_W - 1 : 0] weight_next;
    logic [SUM_W    - 1 : 0] sum_next;

    // Combinational logic
    logic [MulWidth - 1 : 0] dxw;
    assign dxw = data_i * weight_i;

    logic [SUM_W - 1 : 0] adder_result;
    assign adder_result = dxw + sum_ff;

    // Sequential logic with the next values
    assign sum_next = unload_i ? sum_i : adder_result;
    always_ff @(posedge clk_i) begin : sum_seq_logic
        sum_ff <= sum_next;
    end

    assign data_next = data_i;
    always_ff @(posedge clk_i) begin : data_seq_logic
        data_ff <= data_next;
    end

    assign weight_next = weight_i;
    always_ff @(posedge clk_i) begin : weight_seq_logic
        weight_ff <= weight_next;
    end

    assign data_o   = data_ff;
    assign sum_o    = sum_ff;
    assign weight_o = weight_ff;

    // Functions
`ifdef WIP
    function automatic string print();
        string s = "";
        int unsigned printed_pe_size
        return s;
    endfunction : print
`endif

    initial begin : validate_parameters
        if (!DATA_W)
            $fatal(-1, $sformatf("DATA_W parameter cannot be equal to zero!"));
        if (!WEIGHT_W)
            $fatal(-1, $sformatf("WEIGHT_W parameter cannot be equal to zero!"));
        if (!SUM_W)
            $fatal(-1, $sformatf("SUM_W parameter cannot be equal to zero!"));
    end : validate_parameters

endmodule : pe_os
