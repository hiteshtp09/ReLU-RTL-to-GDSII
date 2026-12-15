module relu(input signed[7:0] data_in,output signed[7:0] data_out);
assign data_out=data_in[7]?8'b00000000 : data_in;
endmodule
