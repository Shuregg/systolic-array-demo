module tb_systolic_array_os
    import tb_pkg::*;
();

    // -------------------------------------------------------------------------
    // DUT interface signals
    // -------------------------------------------------------------------------

    logic       clk;
    systolic_array_os_if sa_os_if (
        .clk(clk)
    );

    virtual systolic_array_os_if sa_os_vif;

    // -------------------------------------------------------------------------
    // Testbench local variables & data structures
    // -------------------------------------------------------------------------

    // Input stimulus characteristics
    localparam int unsigned AHeight = 5;
    localparam int unsigned AWidth  = 5;
    localparam int unsigned BHeight = 5;
    localparam int unsigned BWidth  = 5;
    localparam int unsigned CHeight = AHeight;
    localparam int unsigned CWidth  = BWidth;

    // Data for matrix multiplication
    pe_data_t A[AHeight][AWidth] = '{
        '{1, 2, 3, 4, 5}
    ,   '{1, 2, 3, 4, 5}
    ,   '{1, 2, 3, 4, 5}
    ,   '{1, 2, 3, 4, 5}
    ,   '{1, 2, 3, 4, 5}
    };
    pe_weight_t B[BHeight][BWidth] = '{
        '{5, 4, 3, 2, 1}
    ,   '{5, 4, 3, 2, 1}
    ,   '{5, 4, 3, 2, 1}
    ,   '{5, 4, 3, 2, 1}
    ,   '{5, 4, 3, 2, 1}
    };

    localparam int unsigned DataSendDur = AWidth + ARR_H + ARR_W - 2;

    pe_data_t   di_q[ARR_H][$];
    pe_weight_t wi_q[ARR_W][$];
    pe_sum_t    si_q[ARR_H][$];

    pe_data_t   do_q[ARR_H][$];
    pe_weight_t wo_q[ARR_W][$];
    pe_sum_t    so_q[ARR_H][$];

    pe_sum_t C[CHeight][CWidth];

    // -------------------------------------------------------------------------
    // Instances
    // -------------------------------------------------------------------------

    systolic_array_os #(
        .ARR_W      ( ARR_W    )
    ,   .ARR_H      ( ARR_H    )
    ,   .DATA_W     ( DATA_W   )
    ,   .WEIGHT_W   ( WEIGHT_W )
    ,   .SUM_W      ( SUM_W    )
    ) u_sys_arr_os (
        .clk_i      ( sa_os_if.clk    )
    ,   .unload_i   ( sa_os_if.unload )
    ,   .data_i     ( sa_os_if.d_i    )
    ,   .weight_i   ( sa_os_if.w_i    )
    ,   .sum_i      ( sa_os_if.s_i    )
    ,   .data_o     ( sa_os_if.d_o    )
    ,   .weight_o   ( sa_os_if.w_o    )
    ,   .sum_o      ( sa_os_if.s_o    )
    );

    // -------------------------------------------------------------------------
    // Functions & Tasks
    // -------------------------------------------------------------------------

    // Each task starts and ends on a falling edge. The DUT samples on rising edges.
    task automatic init_sum_regs();
        sa_os_vif.unload = 1;
        sa_os_vif.s_i = '0;
        sa_os_vif.d_i = '0;
        sa_os_vif.w_i = '0;
        // Flush the horizontal sum/data paths and the vertical weight path.
        repeat ((ARR_W > ARR_H) ? ARR_W : ARR_H) @(negedge clk);
    endtask : init_sum_regs

    task automatic prepare_data_block(input int unsigned row_base, input int unsigned col_base);
        pe_data_t data_q[$];
        pe_weight_t weight_q[$];
        for (int unsigned r = 0; r < ARR_H; r++) begin
            data_q.delete();
            for (int unsigned t = 0; t < DataSendDur; t++)
                if (row_base + r < AHeight && t >= r && t - r < AWidth)
                    data_q.push_back(A[row_base + r][t - r]);
                else
                    data_q.push_back('0);
            di_q[r] = data_q;
        end
        for (int unsigned c = 0; c < ARR_W; c++) begin
            weight_q.delete();
            for (int unsigned t = 0; t < DataSendDur; t++)
                if (col_base + c < BWidth && t >= c && t - c < BHeight)
                    weight_q.push_back(B[t - c][col_base + c]);
                else
                    weight_q.push_back('0);
            wi_q[c] = weight_q;
        end
    endtask : prepare_data_block

    task automatic drive_data_block();
        sa_data_t data;
        sa_weight_t weights;
        sa_os_vif.unload = 0;
        for (int unsigned t = 0; t < DataSendDur; t++) begin
            // Lane 0 in the DUT is the most significant packed lane in the interface.
            for (int unsigned r = 0; r < ARR_H; r++) begin
                data[ARR_H-1-r] = di_q[r][t];
            end
            for (int unsigned c = 0; c < ARR_W; c++) begin
                weights[ARR_W-1-c] = wi_q[c][t];
            end
            sa_os_vif.d_i = data;
            sa_os_vif.w_i = weights;
            @(negedge clk);
        end
    endtask : drive_data_block

    task automatic unload_result();
        sa_os_vif.unload = 1;
        sa_os_vif.d_i = '0;
        sa_os_vif.w_i = '0;
        // Rightmost column arrives first. Prepending puts column 0 at index 0.
        repeat (ARR_W) begin
            for (int unsigned r = 0; r < ARR_H; r++)
                so_q[r] = {sa_os_vif.s_o[ARR_H-1-r], so_q[r]};
            @(negedge clk);
        end
    endtask : unload_result

    task automatic multiply_matrices();
        @(negedge clk);
        init_sum_regs();
        for (int unsigned row = 0; row < CHeight; row += ARR_H) begin
            for (int unsigned col = 0; col < CWidth; col += ARR_W) begin
                prepare_data_block(row, col);
                drive_data_block();
                // Shifting in ARR_W zero sums also clears the tile for reuse.
                unload_result();
                for (int unsigned r = 0; r < ARR_H; r++) begin
                    for (int unsigned c = 0; c < ARR_W; c++)
                        if (row + r < CHeight && col + c < CWidth)
                            C[row + r][col + c] = so_q[r][c];
                    so_q[r].delete();
                end
            end
        end
    endtask : multiply_matrices

    task automatic check_result();
        pe_sum_t expected;
        foreach (C[r,c]) begin
            expected = '0;
            for (int unsigned k = 0; k < AWidth; k++)
                expected += A[r][k] * B[k][c];
            if (C[r][c] !== expected)
                $fatal(1, "C[%0d][%0d]: got %0d, expected %0d", r, c, C[r][c], expected);
        end
    endtask : check_result

    // -------------------------------------------------------------------------
    // Proccesses
    // -------------------------------------------------------------------------

    initial begin : clock_proc
        clk = 0;
        forever #(CLOCK_PERIOD / 2.0) clk = ~clk;
    end : clock_proc

    initial begin : validate_parameters
        if (AWidth != BHeight)
            $fatal(1, "Incompatible dimensions: AWidth=%0d, BHeight=%0d", AWidth, BHeight);
    end : validate_parameters

    initial begin : main_proc
        sa_os_vif = sa_os_if;
        multiply_matrices();
        check_result();
        $display("PASS: checked all %0d elements of C", CHeight * CWidth);
        $finish();
    end : main_proc

endmodule : tb_systolic_array_os
