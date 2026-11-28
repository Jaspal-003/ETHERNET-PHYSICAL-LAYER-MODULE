module parallel_self_sync_scrambler
  (
    input CLK,
    input ARESET,
    input [65:0] ENC_PACKET,
    output [65:0] SCRAMBLED_PACKET
  );
  
  
  wire [63:0] ENC_DATA_PACK;
  wire [1:0] CMD_BITS;
  
  reg [57:0] LFSR_REGISTER;//ONLY THIS IS SEQUENTIAL LOGIC
  wire [63:0] SCRAMB_PACK;
  reg [57:0] LFSR_LOAD_PACK;
  wire [5:0] COVER_BITS;
  
  
  assign ENC_DATA_PACK = ENC_PACKET[63:0];
  assign CMD_BITS = ENC_PACKET[65:64];
  assign SCRAMB_PACK = {COVER_BITS, LFSR_REGISTER};
  assign SCRAMBLED_PACKET = {CMD_BITS, {ENC_DATA_PACK ^ SCRAMB_PACK}};
  
  //LFSR IS UPDATED ON EVERY RISING EDGE OF THE CLOCK
  always@(posedge CLK or posedge ARESET)
    begin
      if(ARESET)
        begin
          LFSR_REGISTER <= 58'h2F42401AAC0FFEE;//Seed Value
        end
      else
        begin
          LFSR_REGISTER <= LFSR_LOAD_PACK;
        end
    end
  
  // LFSR_LOAD_PACK LOGIC THIS IS PURELY COMBINATIONAL LOGIC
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