`timescale 1ns/100ps
module rd_tb;

    // global signals
    reg aclk;
    reg aresetn;    

    // address read channel lines
    reg [31:0] araddr;
    reg arvalid;
    wire arready;

    // read data channel lines
    wire [31:0] rdata;
    wire [1:0] rresp;
    wire rvalid;
    reg rready;

    //fifo
    reg empty;
    reg [31:0] Rx_data;
    wire read_en;

    axi4lite_slave dut (
    //clocks
        .aclk(aclk),
        .aresetn(aresetn),

    // address read channel lines
        .araddr(araddr),
        .arvalid(arvalid),
        .arready(arready),

    // read data channel lines
        .rdata(rdata),
        .rresp(rresp),
        .rvalid(rvalid),
        .rready(rready),

    //fifo
        .read_en(read_en),    
        .empty(empty),
        .Rx_data(Rx_data)
    );

    initial begin
        aclk = 0;
        aresetn = 0;
        Rx_data = 32'hc8;
        empty = 0;
        rready = 0;
    end

    always #5 aclk = ~aclk;

    initial begin 

        repeat(4)@(posedge aclk);
        aresetn <= 1;
        araddr <= 32'h0000_0004;
        arvalid <= 1'b1;
        $monitor("time = %0t || arvalid = %b || arready = %0b || output data = %0d",$time,arvalid, arready, rdata);
        repeat(3)@(posedge aclk);
        arvalid <= 1'b0;
        araddr <= 32'h0000_000c;
        $monitor("time = %0t || arvalid = %b || arready = %0b || output data = %0d",$time,arvalid, arready, rdata);
        repeat(3)@(posedge aclk);
        arvalid <= 1'b1;
        $monitor("time = %0t || arvalid = %b || arready = %0b || output data = %0d",$time,arvalid, arready, rdata);
        repeat(5)@(posedge aclk);
        rready <= 1'b1;
        repeat(20)@(posedge aclk);
        $monitor("time = %0t || arvalid = %b || arready = %0b || output data = %0d",$time,arvalid, arready, rdata);
        $finish;
    end

endmodule