`timescale 1ns/100ps
module tb;
    
    reg aclk;
    reg aresetn;   
    reg sclk;
    reg sresetn;

    // address write channel lines
    reg [31:0] awaddr;
    reg awvalid;
    wire awready;

    // write data channel lines
    reg [31:0] data_in;
    reg [3:0] wstrb;
    reg wvalid;
    wire wready;

    // write response channel lines
    wire [1:0] bresp;
    wire bvalid;
    reg bready;

    // address read channel lines
    wire [31:0] araddr;
    wire arvalid;
    reg arready;

    // read data channel lines
    reg [31:0] rdata;
    reg [1:0] rresp;
    reg rvalid;
    wire rready;  

    //external signals
    wire [35:0] Tx_data_out;
    reg  [31:0] Rx_data_in;
    reg Rx_write_en;
    reg Tx_read_en;
    wire Tx_empty;
    wire Rx_full;
	
    top dut ( 
    .aclk(aclk),
	.aresetn(aresetn),
    .sclk(sclk),
    .sresetn(sresetn),

	.awaddr(awaddr),
	.awready(awready),
    .awvalid(awvalid),
    
	.data_in(data_in),
    .wstrb(wstrb),
	.wvalid(wvalid),
	.wready(wready),

	.bresp(bresp),
	.bready(bready),
    .bvalid(bvalid),

    .araddr(araddr),
    .arvalid(arvalid),
    .arready(arready),

    .rdata(rdata),
    .rresp(rresp),
    .rvalid(rvalid),
    .rready(rready),

    .Tx_data_out(Tx_data_out),
    .Tx_empty(Tx_empty),
    .Tx_read_en(Tx_read_en),
    .Rx_data_in(Rx_data_in),
    .Rx_write_en(Rx_write_en),
    .Rx_full(Rx_full)
    );

    task connect();
        Tx_read_en = 1'b1;
        if(Tx_read_en && Tx_empty) begin
            Tx_read_en = 1'b0;
            Rx_write_en = 1'b1;
            Rx_data_in = Tx_data_out[31:0];
        end else 
        Rx_write_en = 1'b0;
    endtask 

    task read();
        
    endtask 
    
    initial begin 
    	aclk = 0;
        sclk = 0;   
    end 

    always #5 aclk = ~aclk;
    always #20 sclk  = ~sclk;

    initial begin 
	    aresetn <= 0;
        sresetn <= 0;
	    repeat(4) @(posedge aclk);
	    aresetn <= 1;
        awaddr  <=  32'h0000_0008;
        repeat (2) @(posedge aclk);
        awvalid <= 1;
         

        $display("awready = %0d, wready = %0d",awready,wready);
        repeat (5) @(posedge aclk);
        data_in <= $urandom;
        repeat (2) @(posedge aclk);
        wvalid <= 1;
        $display("awready = %0d, wready = %0d, fifo_data = %0h",awready,wready,fifo.pop_front());
        repeat (2) @(posedge aclk);
        
        $finish;
    end 
endmodule