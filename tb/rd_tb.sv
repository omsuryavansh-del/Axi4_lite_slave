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

    always #5 aclk <= ~aclk;

    axi4lite_slave dut (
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
        .empty(empty),
        .Rx_data(Rx_data)
    );

    initial begin
        aclk <= 0;
        aresetn <= 1;
        Rx_data <= 32'hc8;
    end

    initial begin 

        @(posedge aclk);
        @(posedge aclk);
        @(posedge aclk);
        @(posedge aclk);
        @(posedge aclk);
        aresetn <= 0;
        araddr <= 32'hx04;
        arvalid <= 1'b1;
        $monitor("time = %0t || arvalid = %b || arready = %0b",$time,arvalid, arready);
        @(posedge aclk);
        @(posedge aclk);
        @(posedge aclk);
        


    end

endmodule