module apb_rtl_slave #(
    parameter int ADDR_WIDTH = 8
) (
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic [31:0] PADDR,
    input  logic        PWRITE,
    input  logic        PRESET,   // Active-low reset, matching the original interface.
    input  logic [31:0] PWDATA,
    input  logic        PCLK,
    output logic        PREADY,
    output logic [31:0] PRDATA,
    input  logic [3:0]  PSTRB
);

    localparam int DEPTH = 1 << ADDR_WIDTH;
    localparam logic [1:0] IDLE   = 2'b00;
    localparam logic [1:0] SETUP  = 2'b01;
    localparam logic [1:0] ACCESS = 2'b10;

    logic [1:0] state, next_state;
    logic [31:0] mem [0:DEPTH-1];
    logic [ADDR_WIDTH-1:0] word_index;

    // APB addresses are byte addresses; each register occupies four bytes.
    assign word_index = PADDR[ADDR_WIDTH+1:2];

    always_comb begin
        next_state = state;
        PREADY     = 1'b0;
        PRDATA     = 32'b0;

        case (state)
            IDLE: begin
                if (PSEL && !PENABLE)
                    next_state = SETUP;
            end

            SETUP: begin
                if (PSEL && PENABLE)
                    next_state = ACCESS;
                else if (!PSEL)
                    next_state = IDLE;
            end

            ACCESS: begin
                // Zero-wait-state slave: complete transfers in the access phase.
                PREADY = PSEL && PENABLE;
                if (PSEL && PENABLE && !PWRITE)
                    PRDATA = mem[word_index];

                if (!PSEL || !PENABLE) begin
                    if (PSEL && !PENABLE)
                        next_state = SETUP;
                    else
                        next_state = IDLE;
                end
            end

            default: next_state = IDLE;
        endcase
    end

    always_ff @(posedge PCLK) begin
        if (!PRESET) begin
            state <= IDLE;
        end else begin
            state <= next_state;

            if (state == ACCESS && PSEL && PENABLE && PREADY && PWRITE) begin
                for (int lane = 0; lane < 4; lane++) begin
                    if (PSTRB[lane])
                        mem[word_index][lane*8 +: 8] <= PWDATA[lane*8 +: 8];
                end
            end
        end
    end

endmodule
