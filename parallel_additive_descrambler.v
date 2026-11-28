module parallel_self_sync_desrambler
  (
    input CLK,
    input ARESET,
    input [65:0] SCRAMBLED_PACKET,
    output [65:0] DESCRAMBLED_PACKET
  );
  
  
  wire [63:0] RX_DATA_PACK;
  wire [1:0] CMD_BITS;
  wire [63:0] DESCRAMB_PACK;
  wire [5:0] COVER_BITS;
  
  reg [57:0] LFSR_REGISTER;
  reg [57:0] LFSR_LOAD_PACK;
  
  reg LINK_DETECTED;
  
  localparam [65:0] LINK_PATTERN = 66'h2_1E_00_00_00_00_00_00_00;
  
  always@(*)
    begin
      if(RX_PACKET == LINK_PATTERN)
        LINK_DETECTED = 1'b1;
      else
        LINK_DETECTED = 1'b0;
      
    end
  
  assign RX_DATA_PACK = RX_PACKET[63:0];
  
  assign CMD_BITS = RX_PACKET[65:64];
  
  assign DESCRAMB_PACK = {COVER_BITS, LFSR_REGISTER};
  
  assign DESCRAMBLED_PACKET = {CMD_BITS, RX_DATA_PACK ^ DESCRAMB_PACK};
  
  always@(posedge CLK or posedge ARESET)
    begin
      if(ARESET)
        LFSR_REGISTER <= 58'h2F42401AAC0FFEE; // Seed Value
      else if(LINK_DETECTED)
        LFSR_REGISTER <= 58'h2F42401AAC0FFEE;
      else
        LFSR_REGISTER <= LFSR_LOAD_PACK;
    end
  
  integer i;
  
  always@(*)
    begin
      for(i = 64; i < 122; i = i + 1)
        begin
          
          if(i >= 97 && i <= 115)
            begin
              LFSR_LOAD_PACK[i-64] = (LFSR_REGISTER[i-39-39] ^ LFSR_REGISTER[i-39-58]) ^ LFSR_REGISTER[i-58];
            end
          else if(i >= 116 && i < 122)
            begin
              LFSR_LOAD_PACK[i-64] = (LFSR_REGISTER[i-39-39] ^ LFSR_REGISTER[i-39-58]) ^ (LFSR_REGISTER[i-58-39] ^ LFSR_REGISTER[i-58-58]);
            end
          else
            begin
              LFSR_LOAD_PACK[i-64] = LFSR_REGISTER[i-39] ^ LFSR_REGISTER[i-58];
            end
        end
    end
  
  // COVER_BITS LOGIC THIS IS ALSO PURELY COMBINATIONAL LOGIC
  assign COVER_BITS =  {{LFSR_REGISTER[24] ^ LFSR_REGISTER[5]},
                        {LFSR_REGISTER[23] ^ LFSR_REGISTER[4]},
                        {LFSR_REGISTER[22] ^ LFSR_REGISTER[3]},
                        {LFSR_REGISTER[21] ^ LFSR_REGISTER[2]},
                        {LFSR_REGISTER[20] ^ LFSR_REGISTER[1]},
                        {LFSR_REGISTER[19] ^ LFSR_REGISTER[0]}};   
  
endmodule