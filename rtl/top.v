module top(
    //clock signals
    input aclk,
    input aresetn,

    input sclk,
    input sresetn,

    // address write channel lines
    input [31:0] awaddr,
    input awvalid,
    output awready,

    // write data channel lines
    input [31:0] data_in,
    input [3:0] wstrb,
    input wvalid,
    output wready,

    // write response channel lines
    output [1:0] bresp,
    output bvalid,
    input bready,

    // address read channel lines
    input [31:0] araddr,
    input arvalid,
    output arready,

    // read data channel lines
    output [31:0] rdata,
    output [1:0] rresp,
    output rvalid,
    input rready, 
    
    //external signals
    output [35:0] Tx_data_out,
    output Tx_empty,
    input Tx_read_en,
    output Rx_full,
    input  [31:0] Rx_data_in,
    input Rx_write_en
);

    wire Tx_write_en;
    wire Tx_full;
    wire [35:0] Tx_data_in;

    wire [31:0] Rx_data_out;
    wire Rx_read_en;
    wire Rx_empty;

    axi4lite_slave  slave (
        .aclk(aclk),
        .aresetn(aresetn),    

        // address write channel lines
        .awaddr(awaddr),
        .awvalid(awvalid),
        .awready(awready),

        // write data channel lines
        .data_in(data_in),
        .wstrb(wstrb),
        .wvalid(wvalid),
        .wready(wready),

        // write response channel lines
        .bresp(bresp),
        .bvalid(bvalid),
        .bready(bready),

        // address read channel lines
        .araddr(araddr),
        .arvalid(arvalid),
        .arready(arready),

        // read data channel lines
        .rdata(rdata),
        .rresp(rresp),
        .rvalid(rvalid),
        .rready(rready),

        //async fifo lines
        .full(Tx_full),
        .empty(Rx_empty),
        .Tx_data(Tx_data_in),
        .write_en(Tx_write_en),
        .read_en(Rx_read_en),
        .Rx_data(Rx_data_out)
    );

    Tx_async_fifo #(36,8)write_fifo (
        .clk_wr(aclk),
        .clk_rd(sclk),

        .rst_wr(aresetn),
        .rst_rd(sclk),

        .write_en(Tx_write_en),
        .read_en(Tx_read_en),

        .data_in_top(Tx_data_in),
        .data_out_top(Tx_data_out),

        .full(Tx_full),
        .empty(Tx_empty)
    );

    Rx_async_fifo #(32,8)read_fifo (
        .clk_wr(sclk),
        .clk_rd(aclk),

        .rst_wr(sresetn),
        .rst_rd(aresetn),

        .write_en(Rx_write_en),
        .read_en(Rx_read_en),

        .data_in_top(Rx_data_in),
        .data_out_top(Rx_data_out),

        .full(Rx_full),
        .empty(Rx_empty)
    );
endmodule