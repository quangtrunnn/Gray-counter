`timescale 1ns/1ns

module test_bench;
    //--- variable declaration
		reg clk;
		reg rst_n;
		reg count_en;
		reg count_clr;

		wire [7:0] count;
		wire overflow;
		
    //--- dut instatiation
		counter dut (
			.clk(clk),
			.rst_n(rst_n),
			.count_en(count_en),
			.count_clr(count_clr),
			.count(count),
			.overflow(overflow)
			);

     //Clock generation
	always #10 clk=~clk;

     //function
	function [7:0] gray_to_bin(input[7:0] gray);
		integer i;
		begin
			gray_to_bin[7]=gray[7];
			for(i=6; i >= 0; i=i-1)
				gray_to_bin[i] =gray_to_bin[i+1] ^gray[i];
			end
	endfunction

      //check gray
	function is_gray(input[7:0] a,b);
		return($countones(a^b)==1);
	endfunction

      //TASK TEST

	task test_reset;
		begin
		$display("TEST RESET");
		rst_n=0;count_en=0;count_clr=0;
		#20
		rst_n=1;
		#20;
		if(count !==8'h00) begin
			$display("FAIL: Reset value is %h (expect 8'h00)", $time, count);
		end else begin
			$display("PASS: Reset value is correct",$time);
		end
	end
endtask


	task test_enable;
		reg[7:0] prev;
		begin
			$display("TEST ENABLE");
			count_en=1; count_clr=0;
			@(posedge clk); prev=count;
			@(posedge clk);
			if(is_gray(prev,count))
				$display("PASS: Gray valid transition from %b to %b",$time, prev, count);
			else begin
			$display("FAIL: INvalid transition form %b to %b", $time, prev, count);
		end
	end
endtask

	task test_hold;
		reg[7:0] prev;
		begin
			$display("HOLD VALUE");
			count_en=0;
			@(posedge clk); prev_count;
			@(posedge clk);
			if(count===prev)
				$display("PASS count held at %b", $time, count);
			else
				$display("FAIL: Count changed to %b, Expectef %b ", $time, count,prev );
		end
	endtask


	task test_clear;
		begin
			$display("TEST CLEAR");
			count_en=1;
			@(posedge clk);
			count_clr=1;
			@(posedge clk);
			count_clr=0;
			if(count===8'h00)
				$display("PASS count_clr cleared counter to 8'h00",$time);
			else
				$display("FAIL: count_clr failed, count =%h", $time,count);
		end
	endtask


	task test_overflow;
		integer i;
		begin
			$display("TEST OVERFLOW");
			count_en=1;
			for(i=0;i<300;i=i+1) begin
				@(posedge clk);
				if(gray_to_bin(count)==8'hFF)begin
					if(overflow)
						$display("PASS: overflow is asserted at gray = %b",$time, count);
					else
						$display("FAIL: No overflow at Gray= %b", $time, count);
					disable test_overflow;
				end
			end
		end
	endtask

		

   initial begin
        //--- variable initialization
	clk=0;
	rst_n=1;
	count_en=0;
	count_clr=0;


        //--- write you code here
	test_reset();
	test_enable();
	test_hold();
	test_count();
	test_overflow();


        //--- end simulation
        #100;
        $finish;

    end


endmodule
