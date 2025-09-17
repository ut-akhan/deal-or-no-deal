/*
*   Displays a pattern, which is read from a small memory, at (x,y) on the VGA output.
*   To set coordinates, first place the desired value of y onto SW[6:0] and press KEY[1].
*   Next, place the desired value of x onto SW[7:0] and then press KEY[2]. The (x,y)
*   coordinates are displayed (in hexadecimal) on (HEX3-2,HEX1-0). Finally, press KEY[3]
*   to draw the pattern at location (x,y).
*/
module vga_demo(CLOCK_50, SW, KEY, HEX3, HEX2, HEX1, HEX0,
				VGA_R, VGA_G, VGA_B,
				VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N, VGA_CLK);
	
	input CLOCK_50;	
	input [9:0] SW;
	input [8:0] KEY;                       
    output [6:0] HEX3, HEX2, HEX1, HEX0;
	output [7:0] VGA_R;
	output [7:0] VGA_G;
	output [7:0] VGA_B;
	output VGA_HS;
	output VGA_VS;
	output VGA_BLANK_N;
	output VGA_SYNC_N;
	output VGA_CLK;	
	
	wire case_or_amount;
	wire [7:0] X;           // starting x location of object
	wire [6:0] Y;           // starting y location of object
	wire [7:0] X_a;           // starting x location of object
	wire [6:0] Y_a;           // starting y location of object
	wire [7:0] X_b;           // starting x location of object
	wire [6:0] Y_b;           // starting y location of object
    wire [3:0] XC;      // used to access object memory
	 wire [3:0] YC;
	 wire [5:0] XC_a;      // used to access object memory
	 wire [2:0] YC_a;
	 wire [5:0] XC_b;      // used to access object memory
	 wire [2:0] YC_b;
	 wire [7:0] XC_s;      // used to access object memory
	 wire [6:0] YC_s;
    wire Ex, Ey;
	 wire Ex_a, Ey_a;
	 wire Ex_b, Ey_b;
	 wire Ex_s, Ey_s;
	reg [7:0] VGA_X;       // x location of each object pixel
	reg [6:0] VGA_Y;			// y location of each object pixel
	wire [7:0] VGA_X_c;       // x location of each object pixel
	wire [6:0] VGA_Y_c;			// y location of each object pixel
	wire [7:0] VGA_X_a;       // x location of each object pixel
	wire [6:0] VGA_Y_a;			// y location of each object pixel
	wire [7:0] VGA_X_b;       // x location of each object pixel
	wire [6:0] VGA_Y_b;			// y location of each object pixel
	wire [7:0] VGA_X_s;       // x location of each object pixel
	wire [6:0] VGA_Y_s;			// y location of each object pixel
	reg [2:0] VGA_COLOR;   // color of each object pixel
	wire [2:0] VGA_COLOR_c;   // color of each object pixel
	wire [2:0] VGA_COLOR_a;   // color of each object pixel
	wire [2:0] VGA_COLOR_b;   // color of each object pixel
	wire [2:0] VGA_COLOR_s;   // color of each object pixel

		
	assign X = 8'b00000100;
	assign Y = 7'b0011010;
	assign X_a = 8'b01000000;
	assign Y_a = 7'b0011000;
	assign X_b = 8'b01110010;
	assign Y_b = 7'b1011111;
	
	// AMOUNT COVER

    count U3 (CLOCK_50, KEY[0], Ex_a, XC_a);    // column counter
        defparam U3.n = 5;
    // enable XC when VGA plotting starts
    regn U5 (1'b1, KEY[0], ~KEY[3], CLOCK_50, Ex_a);
        defparam U5.n = 1;
    count U4 (CLOCK_50, KEY[0], Ey_a, YC_a);    // row counter
        defparam U4.n = 3;
    // enable YC at the end of each object row
    assign Ey_a = (XC_a == 3'b11111);

    // read a pixel color from object memory
    amount U6 ({YC_a,XC_a}, CLOCK_50, VGA_COLOR_a);
    // the object memory takes one clock cycle to provide data, so store
    // the current values of (x,y) addresses to remain synchronized
    regn U7 (X_a + XC_a, KEY[0], 1'b1, CLOCK_50, VGA_X_a);
        defparam U7.n = 8;
    regn U8 (Y_a + YC_a, KEY[0], 1'b1, CLOCK_50, VGA_Y_a);
        defparam U8.n = 7;
		  
	// CASE COVER
		  
    count U9 (CLOCK_50, KEY[0], Ex, XC);    // column counter
        defparam U9.n = 4;
    // enable XC when VGA plotting starts
    regn U10 (1'b1, KEY[0], ~KEY[3], CLOCK_50, Ex);
        defparam U10.n = 1;
    count U11 (CLOCK_50, KEY[0], Ey, YC);    // row counter
        defparam U11.n = 4;
    // enable YC at the end of each object row
    assign Ey = (XC == 3'b1111);

    // read a pixel color from object memory
    rom U12 ({YC,XC}, CLOCK_50, VGA_COLOR_c);
    // the object memory takes one clock cycle to provide data, so store
    // the current values of (x,y) addresses to remain synchronized
    regn U13 (X + XC, KEY[0], 1'b1, CLOCK_50, VGA_X_c);
        defparam U13.n = 8;
    regn U14 (Y + YC, KEY[0], 1'b1, CLOCK_50, VGA_Y_c);
        defparam U14.n = 7;
		  
	// BANK OFFER
		  
	count U15 (CLOCK_50, KEY[0], Ex_b, XC_b);    // column counter
        defparam U15.n = 5;
    // enable XC when VGA plotting starts
    regn U16 (1'b1, KEY[0], ~KEY[3], CLOCK_50, Ex_b);
        defparam U16.n = 1;
		  
    count U17 (CLOCK_50, KEY[0], Ey_b, YC_b);    // row counter
        defparam U17.n = 3;
    // enable YC at the end of each object row
    assign Ey_b = (XC_b == 3'b11111);

    // read a pixel color from object memory
    bankAmount U18 ({YC_b,XC_b}, CLOCK_50, VGA_COLOR_b);
    // the object memory takes one clock cycle to provide data, so store
    // the current values of (x,y) addresses to remain synchronized
    regn U19 (X_b + XC_b, KEY[0], 1'b1, CLOCK_50, VGA_X_b);
        defparam U19.n = 8;
    regn U20 (Y_b + YC_b, KEY[0], 1'b1, CLOCK_50, VGA_Y_b);
        defparam U20.n = 7;

    assign plot = ~KEY[3];
	 
	 always @* begin
        if (SW[9] && SW[8] && SW[1]) begin  // KEY[3] is pressed, draw case cover
            VGA_X <= X + XC;  // Use case cover x coordinates
            VGA_Y <= Y + YC;  // Use case cover y coordinates
            VGA_COLOR <= VGA_COLOR_c;  // Use case cover color
        end else if (~SW[9] && ~SW[8] && SW[1]) begin       // KEY[3] is not pressed, draw amount cover
            VGA_X <= X_a + XC_a; // Use amount cover x coordinates
            VGA_Y <= Y_a + YC_a; // Use amount cover y coordinates
            VGA_COLOR <= VGA_COLOR_a; // Use amount cover color
        end else if (SW[9] && SW[8] && SW[2]) begin
				VGA_X <= X + 15 + XC;  // Use case cover x coordinates
            VGA_Y <= Y + YC;  // Use case cover y coordinates
            VGA_COLOR <= VGA_COLOR_c;  // Use case cover color
		  end else if (~SW[9] && ~SW[8] && SW[2]) begin       // KEY[3] is not pressed, draw amount cover
            VGA_X <= X_a + XC_a; // Use amount cover x coordinates
            VGA_Y <= Y_a + 70 + YC_a; // Use amount cover y coordinates
            VGA_COLOR <= VGA_COLOR_a; // Use amount cover color
		  end else if (SW[9] && SW[8] && SW[3]) begin
				VGA_X <= X + 30 + XC;  // Use case cover x coordinates
            VGA_Y <= Y + YC;  // Use case cover y coordinates
            VGA_COLOR <= VGA_COLOR_c;  // Use case cover color
		  end else if (~SW[9] && ~SW[8] && SW[3]) begin       // KEY[3] is not pressed, draw amount cover
            VGA_X <= X_a + XC_a; // Use amount cover x coordinates
            VGA_Y <= Y_a + 21 + YC_a; // Use amount cover y coordinates
            VGA_COLOR <= VGA_COLOR_a; // Use amount cover color
		  end 
		  else begin
				VGA_X <= X_b + XC_b; // Use bankOffer x coordinates
            VGA_Y <= Y_b + YC_b; // Use bankOffer y coordinates
            VGA_COLOR <= VGA_COLOR_b; // Use amount cover color
			end
    end

    // connect to VGA controller
			
		 vga_adapter VGA (
			.resetn(KEY[0]),
			.clock(CLOCK_50),
			.colour(VGA_COLOR),
			.x(VGA_X),
			.y(VGA_Y),
			.plot(~KEY[3]),
			.VGA_R(VGA_R),
			.VGA_G(VGA_G),
			.VGA_B(VGA_B),
			.VGA_HS(VGA_HS),
			.VGA_VS(VGA_VS),
			.VGA_BLANK_N(VGA_BLANK_N),
			.VGA_SYNC_N(VGA_SYNC_N),
			.VGA_CLK(VGA_CLK));
		defparam VGA.RESOLUTION = "160x120";
		defparam VGA.MONOCHROME = "FALSE";
		defparam VGA.BITS_PER_COLOUR_CHANNEL = 1;
		defparam VGA.BACKGROUND_IMAGE = "black.mif";
endmodule

module regn(R, Resetn, E, Clock, Q);
    parameter n = 8;
    input [n-1:0] R;
    input Resetn, E, Clock;
    output reg [n-1:0] Q;

    always @(posedge Clock)
        if (!Resetn)
            Q <= 0;
        else if (E)
            Q <= R;
endmodule

module count (Clock, Resetn, E, Q);
    parameter n = 8;
    input Clock, Resetn, E;
    output reg [n-1:0] Q;

    always @ (posedge Clock)
        if (Resetn == 0)
            Q <= 0;
        else if (E)
                Q <= Q + 1;
endmodule

module hex7seg (hex, display);
    input [3:0] hex;
    output [6:0] display;

    reg [6:0] display;

    /*
     *       0  
     *      ---  
     *     |   |
     *    5|   |1
     *     | 6 |
     *      ---  
     *     |   |
     *    4|   |2
     *     |   |
     *      ---  
     *       3  
     */
    always @ (hex)
        case (hex)
            4'h0: display = 7'b1000000;
            4'h1: display = 7'b1111001;
            4'h2: display = 7'b0100100;
            4'h3: display = 7'b0110000;
            4'h4: display = 7'b0011001;
            4'h5: display = 7'b0010010;
            4'h6: display = 7'b0000010;
            4'h7: display = 7'b1111000;
            4'h8: display = 7'b0000000;
            4'h9: display = 7'b0011000;
            4'hA: display = 7'b0001000;
            4'hB: display = 7'b0000011;
            4'hC: display = 7'b1000110;
            4'hD: display = 7'b0100001;
            4'hE: display = 7'b0000110;
            4'hF: display = 7'b0001110;
        endcase
endmodule
