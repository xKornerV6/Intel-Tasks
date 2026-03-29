module quadra
(
    input  ck_t clk, 
    input  rs_t rst, 
    input  x2_t x2,  
    input  a_t  a,   
    input  b_t  b,   
    input  c_t  c,   
    output y_t  y    
);
    // 1. Obliczenia pełnej precyzji (signed)
    // x2 to u0.17, więc x2_sq to u0.34
    wire [33:0] x2_sq = x2 * x2; 
    
    // b_x2: s3.16 * u0.17 = s3.33 (36 bitów)
    wire signed [35:0] b_x2 = $signed(b) * $signed({1'b0, x2});
    
    // c_x2sq: s2.11 * u0.34 = s2.45 (47 bitów)
    wire signed [46:0] c_x2sq = $signed(c) * $signed({1'b0, x2_sq});

    // 2. Twarde wyrównanie do 25 bitów (s2.23)
    // Używamy tych samych nazw co w deklaracjach powyżej!
    
    logic signed [24:0] term_a;
    logic signed [24:0] term_b;
    logic signed [24:0] term_c;

    // A: s1.22 -> rzutujemy na 25 bitów i przesuwamy o 1 w lewo (wynik s1.23 wewnątrz s2.23)
   // a ma 22 bity ułamkowe (s1.22). Chcemy s2.23 (23 bity ułamkowe).
    // Musimy przesunąć o 1 w LEWO (<<< 1).
    assign term_a = 25'($signed(a)) <<< 1;

    // term_b: b(s3.16) * x2(bits z u1.23). 
    // Matematycznie, aby wyrównać przecinek do s2.23, 
    // musimy przesunąć w PRAWO o 16 bitów, a nie o 10!
    assign term_b = 25'($signed(b_x2) >>> 16); 

    // term_c: c(s2.11) * x2_sq. 
    // Matematycznie, aby wyrównać do s2.23, 
    // musimy przesunąć w PRAWO o 34 bity, a nie o 22!
    assign term_c = 25'($signed(c_x2sq) >>> 34);

    assign y = term_a + term_b + term_c + 25'sd40;
endmodule