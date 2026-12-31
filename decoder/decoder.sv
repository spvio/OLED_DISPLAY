module decoder(
    input   logic[3:0]  i_ascii,
    output  logic[39:0] o_ascii
);

always_comb begin
    case (i_ascii)
        4'h0: o_ascii = 40'h3E_41_41_41_3E; 
        4'h1: o_ascii = 40'h00_42_7F_40_00;
        4'h2: o_ascii = 40'h42_61_51_49_46; 
        4'h3: o_ascii = 40'h22_41_49_49_36; 
        4'h4: o_ascii = 40'h18_14_12_7F_10; 
        4'h5: o_ascii = 40'h27_45_45_45_39; 
        4'h6: o_ascii = 40'h3E_49_49_49_30; 
        4'h7: o_ascii = 40'h01_71_09_05_03; 
        4'h8: o_ascii = 40'h36_49_49_49_36; 
        4'h9: o_ascii = 40'h06_49_49_49_3E; 

        4'ha: o_ascii = 40'h7E_09_09_09_7E; 
        4'hb: o_ascii = 40'h7F_49_49_49_36; 
        4'hc: o_ascii = 40'h3E_41_41_41_22; 
        4'hd: o_ascii = 40'h7F_41_41_41_3E; 
        4'he: o_ascii = 40'h7F_49_49_49_41; 
        4'hf: o_ascii = 40'h7F_09_09_09_01;
        default: o_ascii = '0;
    endcase
end

endmodule
