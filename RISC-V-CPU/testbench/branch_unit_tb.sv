`timescale 1ns/1ps

// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseno de Sistemas Digitales
// Grupo: 4 (Los Ohmnivoros)
//
// Testbench: Branch Unit
//
// Descripcion:
// Verifica las condiciones de bifurcacion BEQ, BLT y BGE,
// incluyendo saltos tomados y no tomados, comparaciones
// con signo, valores limite y condiciones no soportadas.
//
// Autor / Developer:
// Nombre: Ivan Arce Quiros
// Fecha de primera version: 30/11/26
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor             | Descripcion
// ------------------------------------------------------------
// 30/11/26    | Ivan Arce Quiros  | Primera version
// ============================================================

module branch_unit_tb;

    // Senales del testbench
    logic [31:0] RD1;
    logic [31:0] RD2;
    logic [2:0]  funct3;
    logic        Branch;
    logic        BranchTaken;

    // Instancia del modulo bajo prueba
    branch_unit dut (
        .RD1(RD1),
        .RD2(RD2),
        .funct3(funct3),
        .Branch(Branch),
        .BranchTaken(BranchTaken)
    );

    // Contadores de pruebas
    integer total_tests;
    integer passed_tests;
    integer failed_tests;


    task automatic check(
        input string id,
        input logic  exp_taken
    );
        begin
            total_tests = total_tests + 1;

            if (BranchTaken === exp_taken) begin
                passed_tests = passed_tests + 1;
                $display("[PASS] %s", id);
            end
            else begin
                failed_tests = failed_tests + 1;
                $display("[FAIL] %s", id);
            end

            $display("  ENTRADAS:");

            $display("    RD1: DEC=%0d | HEX=0x%08h",
                     $signed(RD1), RD1);
            $display("         BIN=%032b", RD1);

            $display("    RD2: DEC=%0d | HEX=0x%08h",
                     $signed(RD2), RD2);
            $display("         BIN=%032b", RD2);

            $display("    funct3=%03b | Branch=%b",
                     funct3, Branch);

            $display("  RESULTADO ESPERADO:");
            $display("    BranchTaken=%b", exp_taken);

            $display("  RESULTADO OBTENIDO:");
            $display("    BranchTaken=%b", BranchTaken);

            $display("----------------------------------------");
        end
    endtask


    initial begin

        RD1 = 0;
        RD2 = 0;
        funct3 = 0;
        Branch = 0;

        total_tests  = 0;
        passed_tests = 0;
        failed_tests = 0;


        // BR-01: BEQ tomada
        RD1 = 32'd5;
        RD2 = 32'd5;
        funct3 = 3'b000;
        Branch = 1;
        #10;
        check("BR-01 BEQ iguales (tomada)", 1'b1);

        // BR-02: BEQ no tomada
        RD1 = 32'd5;
        RD2 = 32'd6;
        funct3 = 3'b000;
        Branch = 1;
        #10;
        check("BR-02 BEQ diferentes (no tomada)", 1'b0);

        // BR-03: BEQ con valores negativos iguales
        RD1 = -32'sd1;
        RD2 = -32'sd1;
        funct3 = 3'b000;
        Branch = 1;
        #10;
        check("BR-03 BEQ negativos iguales", 1'b1);


        // BR-04: BLT tomada con positivos
        RD1 = 32'd3;
        RD2 = 32'd7;
        funct3 = 3'b100;
        Branch = 1;
        #10;
        check("BR-04 BLT 3 menor que 7", 1'b1);

        // BR-05: BLT no tomada con positivos
        RD1 = 32'd7;
        RD2 = 32'd3;
        funct3 = 3'b100;
        Branch = 1;
        #10;
        check("BR-05 BLT 7 menor que 3 (falso)", 1'b0);

        // BR-06: BLT negativa frente a positiva
        RD1 = -32'sd1;
        RD2 = 32'd1;
        funct3 = 3'b100;
        Branch = 1;
        #10;
        check("BR-06 BLT -1 menor que 1", 1'b1);

        // BR-07: BLT positiva frente a negativa
        RD1 = 32'd1;
        RD2 = -32'sd1;
        funct3 = 3'b100;
        Branch = 1;
        #10;
        check("BR-07 BLT 1 menor que -1 (falso)", 1'b0);

        // BR-08: BLT valor minimo con signo
        RD1 = 32'h80000000;
        RD2 = 32'd1;
        funct3 = 3'b100;
        Branch = 1;
        #10;
        check("BR-08 BLT minimo negativo menor que 1", 1'b1);

        // BR-09: BGE tomada con positivos
        RD1 = 32'd7;
        RD2 = 32'd3;
        funct3 = 3'b101;
        Branch = 1;
        #10;
        check("BR-09 BGE 7 mayor o igual que 3", 1'b1);

        // BR-10: BGE no tomada con positivos
        RD1 = 32'd3;
        RD2 = 32'd7;
        funct3 = 3'b101;
        Branch = 1;
        #10;
        check("BR-10 BGE 3 mayor o igual que 7 (falso)", 1'b0);

        // BR-11: BGE negativa frente a positiva
        RD1 = -32'sd1;
        RD2 = 32'd1;
        funct3 = 3'b101;
        Branch = 1;
        #10;
        check("BR-11 BGE -1 mayor o igual que 1 (falso)", 1'b0);

        // BR-12: BGE positiva frente a negativa
        RD1 = 32'd1;
        RD2 = -32'sd1;
        funct3 = 3'b101;
        Branch = 1;
        #10;
        check("BR-12 BGE 1 mayor o igual que -1", 1'b1);

        // BR-13: BGE valor minimo con signo
        RD1 = 32'h80000000;
        RD2 = 32'd1;
        funct3 = 3'b101;
        Branch = 1;
        #10;
        check("BR-13 BGE minimo negativo (falso)", 1'b0);

        // BR-14: BGE con valores iguales
        RD1 = -32'sd20;
        RD2 = -32'sd20;
        funct3 = 3'b101;
        Branch = 1;
        #10;
        check("BR-14 BGE negativos iguales", 1'b1);


        // BR-15: BEQ verdadera pero Branch=0
        RD1 = 32'd5;
        RD2 = 32'd5;
        funct3 = 3'b000;
        Branch = 0;
        #10;
        check("BR-15 Branch=0 con BEQ verdadera", 1'b0);

        // BR-16: BLT verdadera pero Branch=0
        RD1 = -32'sd1;
        RD2 = 32'd1;
        funct3 = 3'b100;
        Branch = 0;
        #10;
        check("BR-16 Branch=0 con BLT verdadera", 1'b0);


        // BR-17: Codigo BNE no implementado
        RD1 = 32'd1;
        RD2 = 32'd1;
        funct3 = 3'b001;
        Branch = 1;
        #10;
        check("BR-17 funct3=001 no soportado", 1'b0);

        // BR-18: Codigo BLTU no implementado
        RD1 = 32'h80000000;
        RD2 = 32'd1;
        funct3 = 3'b110;
        Branch = 1;
        #10;
        check("BR-18 funct3=110 no soportado", 1'b0);


        $display("");
        $display("========== RESUMEN BRANCH UNIT ==========");
        $display("Pruebas ejecutadas: %0d", total_tests);
        $display("Pruebas aprobadas:  %0d", passed_tests);
        $display("Pruebas fallidas:   %0d", failed_tests);

        if (failed_tests != 0) begin
            $display("Estado general: FAIL");
            $display("=========================================");
            $fatal(1,
                   "Verificacion Branch Unit fallida: %0d pruebas.",
                   failed_tests);
        end
        else begin
            $display("Estado general: PASS");
            $display("=========================================");
            $finish;
        end

    end

endmodule
