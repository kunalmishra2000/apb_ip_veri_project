module apb_rtl_slave(input PSEL,PENABLE,
	           input [31:0] PADDR,
		   input PWRITE,PRESET,

                input [31:0] PWDATA,
		input PCLK,
		output reg  PREADY,
		output reg [31:0] PRDATA
		 input [3:0] PSTRB);


		 // Make FSM OF APB 
		 // there are total three state idle,setup,access
		 // define all state

		 parameter idle =2'b00;
		 parameter setup =2'b01;
		 parameter access=2'b10;


                // create regsiter 
		reg [31:0] mem_reg;
		reg[1:0] present_state, next_state;




		always @(posedge clk)begin

			if(!PRESENT)
				present_state <= idle;
			else 
				present_state <= next_state;
		end

		always @(*)begin
		case(present_state)
			idle:begin
			if(PSEL==1 && PENABLE ==0)
			  next_state = setup;
		         
		       else if(PSEL==0 && PENABLE ==0)
				next_state = idle;
		        end

               		setup:begin
				if(PSEL ==1 && PENABLE ==1)
					next_state = access;
				PREADY=1'b1;
                              //now, we write logic for write and read data
			      if(PWRITE)begin
				      mem_reg[PADDR] = PWDATA;
			      end
			      else begin
				      PRDATA = mem_reg[PADDR];
                              end
				else if(PSEL ==0 && PENABLE ==0)
					next_state = idle;
			end
                      access:begin
			      if(PSEL ==1 && PENABLE==1)
				      next_state = access;
			      else if(PSEL ==0 && PENABLE ==0)
				      next_state ==idle;
		      end
	      endcase
      end
      
				endmodule 
