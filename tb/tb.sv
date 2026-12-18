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
    reg [31:0] araddr;
    reg arvalid;
    wire arready;

    // read data channel lines
    wire [31:0] rdata;
    wire [1:0] rresp;
    wire rvalid;
    reg rready;  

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

    task write(reg [31:0] addr);
        begin
            awaddr <= addr;
            data_in <= $random;
            wstrb <= $random;
            repeat(2) @(posedge aclk);
            wvalid <= 1'b1; 
            repeat(3) @(posedge aclk) awvalid <= 1'b1; 
            if (awready && wready) begin
                wvalid <= 1'b0;
                awvalid <= 1'b0;
            end
            $display("Tx_empty signal %0d",Tx_empty);
        end
    endtask 
    
    task write_check();
           @(posedge sclk) begin
           $display("Tx_empty signal %0d",Tx_empty);
           if (!Tx_empty) begin Tx_read_en <= 1'b1;
           $display("Tx_read is enabled %0d",Tx_read_en);
           end
           else begin Tx_read_en <= 1'b0;
           $display("Tx_read is enabled %0d",Tx_read_en);
           end
           $monitor("data popped Tx_data_out = %0b",Tx_data_out);
           $display("data popped Tx_data_out = %0b",Tx_data_out);
        end
    endtask 

    task response();
        begin
            if(bvalid) begin
                bready <= 1'b1;
                $display("response of write = %0b", bresp); 
            end
        end
    endtask

    task read_en();
        begin 
            if(!Rx_full) begin
                Rx_write_en <= 1'b1;
                Rx_data_in <= $random;
                $display("Rx_ is write enabled %0d",Rx_write_en);
            end
            else Rx_write_en <= 1'b0;
        end
    endtask 

    task read_check(reg [31:0] addr);
        begin 
            araddr <= addr;
            arvalid <= 1'b1;
            if(arready) arvalid <= 1'b0;
            @(posedge aclk);
            $display("data form Rx fifo %0b || response %0b", rdata, rresp);
            if (rvalid) rready <= 1'b1;
            else rready <= 1'b0;
            if(rvalid && rready) rready <= 1'b0;
        end
    endtask
    
    initial begin 
    	aclk = 0;
        sclk = 0;  
        awaddr = 32'h0000_0000;
        awvalid = 0;
        data_in = 32'h0000_0000;
        wstrb = 4'b0;
        wvalid = 1'b0;
        bready = 1'b0;
        rready = 1'b0;
        Rx_write_en  = 1'b0;
        Tx_read_en = 1'b0;
        Rx_data_in = 32'h0;
    end 

    always #5 aclk = ~aclk;
    always #20 sclk  = ~sclk;

    initial begin 
	    aresetn <= 0;
        sresetn <= 0;
	    repeat(4) @(posedge aclk);
	    aresetn <= 1'b1;
	    repeat(4) @(posedge aclk);
        sresetn <= 1'b1;
	    repeat(4) @(posedge aclk);
        write(32'h0000_0008);
        repeat (2) @(posedge aclk);
        write_check();
        $display("awready = %0d, wready = %0d || Tx_data_out",awready,wready,Tx_data_out);
        repeat (3) @(posedge aclk);
        response();
        write(32'h0000_0008);
        repeat (3) @(posedge aclk);
        read_en();
        write_check();
        repeat (3) @(posedge aclk);
        read_check(32'h0000_0000); 
        repeat (10) @(posedge aclk);
        read_en();
        repeat (4) @(posedge aclk);
        read_check(32'h0000_0000); 
        repeat (10) @(posedge aclk);
        $finish;
    end 
endmodule