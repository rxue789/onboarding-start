module spi_peripheral (
    input wire clk,
    input wire rst_n,
    input wire SCLK,
    input wire COPI,
    input wire nCS,

    output reg [7:0] en_reg_out_7_0,
    output reg [7:0] en_reg_out_15_8,
    output reg [7:0] en_reg_pwm_7_0,
    output reg [7:0] en_reg_pwm_15_8,
    output reg [7:0] pwm_duty_cycle
);

    reg sclk_sync1;
    reg sclk_sync2;
    reg sclk_prev;

    reg copi_sync1;
    reg copi_sync2;

    reg ncs_sync1;
    reg ncs_sync2;
    reg ncs_prev;

    reg [15:0] shift_reg;
    reg [4:0] bit_count;

    localparam MAX_ADDRESS = 7'h04;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sclk_sync1 <= 0;
            sclk_sync2 <= 0;
            sclk_prev <= 0;

            copi_sync1 <= 0;
            copi_sync2 <= 0;

            ncs_sync1 <= 1;
            ncs_sync2 <= 1;
            ncs_prev <= 1;
        end else begin
            sclk_sync1 <= SCLK;
            sclk_sync2 <= sclk_sync1;
            sclk_prev <= sclk_sync2;

            copi_sync1 <= COPI;
            copi_sync2 <= copi_sync1;

            ncs_sync1 <= nCS;
            ncs_sync2 <= ncs_sync1;
            ncs_prev <= ncs_sync2;
        end
    end

    wire sclk_posedge = sclk_sync2 & ~sclk_prev;
    wire ncs_negedge = ~ncs_sync2 & ncs_prev;
    wire ncs_posedge = ncs_sync2 & ~ncs_prev;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            shift_reg <= 0;
            bit_count <= 0;

            en_reg_out_7_0 <= 0;
            en_reg_out_15_8 <= 0;
            en_reg_pwm_7_0 <= 0;
            en_reg_pwm_15_8 <= 0;
            pwm_duty_cycle <= 0;

        end else begin

            if (ncs_negedge) begin
                shift_reg <= 0;
                bit_count <= 0;

            end else if (!ncs_sync2 && sclk_posedge) begin

                if (bit_count < 16) begin
                    shift_reg <= {shift_reg[14:0], copi_sync2};
                    bit_count <= bit_count + 1'b1;
                end else begin
                    bit_count <= 5'd17;
                end

            end else if (ncs_posedge) begin

                if (bit_count == 16 &&
                    shift_reg[15] == 1'b1 &&
                    shift_reg[14:8] <= MAX_ADDRESS) begin

                    case (shift_reg[14:8])
                        7'h00: en_reg_out_7_0 <= shift_reg[7:0];
                        7'h01: en_reg_out_15_8 <= shift_reg[7:0];
                        7'h02: en_reg_pwm_7_0 <= shift_reg[7:0];
                        7'h03: en_reg_pwm_15_8 <= shift_reg[7:0];
                        7'h04: pwm_duty_cycle <= shift_reg[7:0];
                        default: ;
                    endcase

                end

                bit_count <= 0;
            end
        end
    end

endmodule
