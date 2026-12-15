`timescale 1ns/1ps
module relu_tb;
    reg signed[7:0] data_in;
    wire signed[7:0] data_out;

    integer status,value,i,num_inputs;
    relu uut(.data_in(data_in),.data_out(data_out));
initial begin
$dumpfile("relu.vcd");
$dumpvars(0,relu_tb);
$write("Enter the number of inputs: ");
status=$fscanf(32'h80000000,"%d",num_inputs);
if(status!=1||num_inputs<=0)
begin
$display("Invalid number of inputs.");
$finish;
end 
for(i=0;i<num_inputs;i++)
begin
$write("Enter input %0d: ",i+1);
status=$fscanf(32'h80000000,"%d",value);
if (status != 1 || value < -128 || value > 127) begin
        $display("Invalid input. Enter a number between -128 and 127.");
        $finish;
    end 
data_in=value;
#10;
$display("Input: %0d | ReLU Output: %0d", data_in, data_out);
end 
$display("Simulation completed.");
$finish;
end endmodule
