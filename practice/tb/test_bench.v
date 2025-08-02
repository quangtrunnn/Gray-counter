`timescale 1ns/1ps

module test_bench;

  //Implement your code here
  //
  //Clock and Reset
	reg CLK;
	reg RST_N;
  //DUT inputs
	reg VALID;
	reg [7:0] DATA_IN;
	reg [1:0] PARITY_MODE;
  //DUT output
	wire TXD;
  //Internal variables
  	reg[7:0] received_data;
	reg 	received_parity;
	reg[7:0] expected_data;
	reg 	expected_parity;

  //Clock generation
  //
  	always #5 CLK=~CLK;

  //Instantiate DUT
  	top dut_inst(
		.CLK(CLK),
		.RST_N(RST_N),
		.VALID(VALID),
		.DATA_IN(DATA_IN),
		.PARITY_MODE(PARITY_MODE),
		.TXD(TXD)
	);

  //Parity generation 
  	function generate_parity;
		input [7:0] data;
		input [1:0] mode;
		begin
			case(mode)
				2'b00, 2'b11: generate_parity =1'b0;
				2'b01:        generate_parity= ^data;
				2'b10:        generate_parity= ~^data;
			default:      generate_parity = 1'b0;
			endcase
		end
	endfunction

  //Receive TXD 
  	task  receive_serial; 
		output [7:0]data;
	       	output parity_bit;
		input [1:0] mode;
		integer i;
		begin
			data=8'b0;
			parity_bit=1'b0;
			
			for( i=0; i<8; i=i+1) begin
				@(posedge CLK);
				data= {TXD, data[7:1]};
			end

			if(mode==2'b01 ||mode==2'b10) begin
				@(posedge CLK);
				parity_bit=TXD;
			end
		end
	endtask


	//Main
	//
	
	initial begin
		//Initialize
		CLK=0;
		RST_N=0;
		VALID=0;
		DATA_IN=8'd0;
		PARITY_MODE=2'b00;

		//RESET
		repeat(3) @(posedge CLK);
		RST_N =1;

		//Test loop
		repeat(5) begin
			DATA_IN=$random;
			PARITY_MODE =$random %3;
			expected_data=DATA_IN;
			expected_parity=generate_parity(DATA_IN, PARITY_MODE);

		//Send data

		@(posedge CLK);
		VALID=1;
		@(posedge CLK);
		VALID=0;

		//Receive
		receive_serial(received_data, received_parity, PARITY_MODE);

		//Check
		if(received_data !== expected_data)
			$display("FAIL: DATA missmatch: Expected =%b, Got=%b", expected_data, received_data);
		else if ((PARITY_MODE ==2'b01 ||PARITY_MODE ==2'b10) &&(received_parity !==expected_parity))
			$display("FAIL: Parity missmatch: Expected =%b, Got=%b", expected_parity, received_parity);
		else
			$display("PASS: Data=%b, Parity=%b (MODE=%b)",received_data, received_parity, PARITY_MODE);
		repeat(3) @(posedge CLK);
	end

	$display("All test completed");
	$finish;
end






endmodule
