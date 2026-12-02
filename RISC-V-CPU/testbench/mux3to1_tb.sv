`timescale 1ns/1ps

// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseno de Sistemas Digitales
// Grupo: 4 (Los Ohmnivoros)
//
// Testbench: Multiplexor 3 a 1
//
// Descripcion:
// Verifica la seleccion entre tres entradas de datos,
// el comportamiento de Select=11, los cambios de
// entradas y la parametrizacion del ancho de datos.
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

module mux3to1_tb;

    // Senales para la instancia de 32 bits
    logic [31:0] A, B, C;
    logic [1:0] Select;
    logic [31:0] Y;

    // Senales para la instancia de 8 bits
    logic [7:0] A8, B8, C8;
    logic [1:0] Select8;
    logic [7:0] Y8;

    // Instancia principal de 32 bits
    mux3to1 #(
        .WIDTH(32)
    ) dut (
        .A(A),
        .B(B),
        .C(C),
        .Select(Select),
        .Y(Y)
    );

    // Instancia adicional para probar WIDTH=8
    mux3to1 #(
        .WIDTH(8)
    ) dut8 (
        .A(A8),
        .B(B8),
        .C(C8),
        .Select(Select8),
        .Y(Y8)
    );

    integer total_tests;
    integer passed_tests;
    integer failed_tests;


    task automatic check32(
        input string id,
        input logic [31:0] esperado
    );
        begin
            total_tests = total_tests + 1;

            if (Y === esperado) begin
                passed_tests = passed_tests + 1;
                $display("[PASS] %s", id);
            end
            else begin
                failed_tests = failed_tests + 1;
                $display("[FAIL] %s", id);
            end

            $display("  ENTRADAS:");
            $display("    A: DEC=%0d | HEX=0x%08h", A, A);
            $display("       BIN=%032b", A);
            $display("    B: DEC=%0d | HEX=0x%08h", B, B);
            $display("       BIN=%032b", B);
            $display("    C: DEC=%0d | HEX=0x%08h", C, C);
            $display("       BIN=%032b", C);
            $display("    Select=%02b", Select);

            $display("  RESULTADO ESPERADO:");
            $display("    DEC=%0d | HEX=0x%08h",
                     esperado, esperado);
            $display("    BIN=%032b", esperado);

            $display("  RESULTADO OBTENIDO:");
            $display("    DEC=%0d | HEX=0x%08h", Y, Y);
            $display("    BIN=%032b", Y);

            $display("----------------------------------------");
        end
    endtask


    task automatic check8(
        input string id,
        input logic [7:0] esperado
    );
        begin
            total_tests = total_tests + 1;

            if (Y8 === esperado) begin
                passed_tests = passed_tests + 1;
                $display("[PASS] %s", id);
            end
            else begin
                failed_tests = failed_tests + 1;
                $display("[FAIL] %s", id);
            end

            $display("  ENTRADAS (WIDTH=8):");
            $display("    A=0x%02h | BIN=%08b", A8, A8);
            $display("    B=0x%02h | BIN=%08b", B8, B8);
            $display("    C=0x%02h | BIN=%08b", C8, C8);
            $display("    Select=%02b", Select8);

            $display("  RESULTADO ESPERADO:");
            $display("    DEC=%0d | HEX=0x%02h",
                     esperado, esperado);
            $display("    BIN=%08b", esperado);

            $display("  RESULTADO OBTENIDO:");
            $display("    DEC=%0d | HEX=0x%02h", Y8, Y8);
            $display("    BIN=%08b", Y8);

            $display("----------------------------------------");
        end
    endtask


    initial begin

        A = 0;
        B = 0;
        C = 0;
        Select = 0;

        A8 = 0;
        B8 = 0;
        C8 = 0;
        Select8 = 0;

        total_tests  = 0;
        passed_tests = 0;
        failed_tests = 0;


        A = 32'h12345678;
        B = 32'hABCDEF00;
        C = 32'h00000004;

        // MUX-01: Seleccionar resultado ALU
        Select = 2'b00;
        #10;
        check32("MUX-01 Select=00 (Entrada A)",
                32'h12345678);

        // MUX-02: Seleccionar dato de memoria
        Select = 2'b01;
        #10;
        check32("MUX-02 Select=01 (Entrada B)",
                32'hABCDEF00);

        // MUX-03: Seleccionar PC+4
        Select = 2'b10;
        #10;
        check32("MUX-03 Select=10 (Entrada C)",
                32'h00000004);

        // MUX-04: Seleccion no utilizada
        Select = 2'b11;
        #10;
        check32("MUX-04 Select=11 (Salida cero)",
                32'h00000000);


        // MUX-05: Entrada A cambia
        A = 32'hFFFFFFFF;
        Select = 2'b00;
        #10;
        check32("MUX-05 Cambio de entrada A",
                32'hFFFFFFFF);

        // MUX-06: Entrada B cambia
        B = 32'h00000000;
        Select = 2'b01;
        #10;
        check32("MUX-06 Cambio de entrada B",
                32'h00000000);

        // MUX-07: Entrada C cambia
        C = 32'hFFFFFFFC;
        Select = 2'b10;
        #10;
        check32("MUX-07 Cambio de entrada C",
                32'hFFFFFFFC);

        // MUX-08: Cambiar Select sin modificar entradas
        Select = 2'b00;
        #10;
        check32("MUX-08 Cambio de seleccion",
                32'hFFFFFFFF);


        A8 = 8'h12;
        B8 = 8'h34;
        C8 = 8'hA5;

        // MUX-09: Seleccionar A de 8 bits
        Select8 = 2'b00;
        #10;
        check8("MUX-09 WIDTH=8 Select=00", 8'h12);

        // MUX-10: Seleccionar B de 8 bits
        Select8 = 2'b01;
        #10;
        check8("MUX-10 WIDTH=8 Select=01", 8'h34);

        // MUX-11: Seleccionar C de 8 bits
        Select8 = 2'b10;
        #10;
        check8("MUX-11 WIDTH=8 Select=10", 8'hA5);

        // MUX-12: Seleccion no utilizada
        Select8 = 2'b11;
        #10;
        check8("MUX-12 WIDTH=8 Select=11", 8'h00);


        $display("");
        $display("========== RESUMEN MUX 3 A 1 ==========");
        $display("Pruebas ejecutadas: %0d", total_tests);
        $display("Pruebas aprobadas:  %0d", passed_tests);
        $display("Pruebas fallidas:   %0d", failed_tests);

        if (failed_tests != 0) begin
            $display("Estado general: FAIL");
            $display("=======================================");
            $fatal(1,
                   "Verificacion MUX 3 a 1 fallida.");
        end
        else begin
            $display("Estado general: PASS");
            $display("=======================================");
            $finish;
        end

    end

endmodule
