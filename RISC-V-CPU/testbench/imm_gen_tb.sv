`timescale 1ns/1ps

// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseno de Sistemas Digitales
// Grupo: 4 (Los Ohmnivoros)
//
// Testbench: Immediate Generator
//
// Descripcion:
// Verifica la generacion y extension de inmediatos de
// los formatos I, S, B y J del procesador RISC-V.
// Incluye pruebas de regresion, valores positivos,
// negativos y limites de representacion.
//
// Autor / Developer:
// Nombre: Ivan Arce Quiros
// Fecha de primera version: 22/10/26
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor             | Descripcion
// ------------------------------------------------------------
// 22/10/26		| Ivan Arce Quiros  | Primera Versión
// 25/10/26 	| Ivan Arce Quiros  | Penultima Version
// 30/11/26		| Ivan Arce Quiros  | Pruebas B/J y regresion
// ============================================================

module imm_gen_tb;

    // Senales del testbench
    logic [31:0] Instr;
    logic [1:0]  ImmSrc;
    logic [31:0] ImmExt;

    // Instancia del modulo bajo prueba
    imm_gen dut (
        .Instr(Instr),
        .ImmSrc(ImmSrc),
        .ImmExt(ImmExt)
    );

    // Contadores de pruebas
    integer total_tests;
    integer passed_tests;
    integer failed_tests;


    task automatic check(
        input string       id,
        input logic [31:0] exp_imm
    );
        begin
            total_tests = total_tests + 1;

            if (ImmExt === exp_imm) begin
                passed_tests = passed_tests + 1;
                $display("[PASS] %s", id);
            end
            else begin
                failed_tests = failed_tests + 1;
                $display("[FAIL] %s", id);
            end

            $display("  ENTRADAS:");
            $display("    Instr: HEX=0x%08h", Instr);
            $display("           BIN=%032b", Instr);
            $display("    ImmSrc=%02b", ImmSrc);

            $display("  RESULTADO ESPERADO:");
            $display("    DEC=%0d | HEX=0x%08h",
                     $signed(exp_imm), exp_imm);
            $display("    BIN=%032b", exp_imm);

            $display("  RESULTADO OBTENIDO:");
            $display("    DEC=%0d | HEX=0x%08h",
                     $signed(ImmExt), ImmExt);
            $display("    BIN=%032b", ImmExt);

            $display("----------------------------------------");
        end
    endtask


    initial begin

        Instr = 0;
        ImmSrc = 0;

        total_tests  = 0;
        passed_tests = 0;
        failed_tests = 0;


        // IMM-01: ADDI con inmediato +100
        Instr = 32'h06430293;
        ImmSrc = 2'b00;
        #10;
        check("IMM-01 I positivo +100", 32'd100);

        // IMM-02: ADDI con inmediato -20
        Instr = 32'hFEC30293;
        ImmSrc = 2'b00;
        #10;
        check("IMM-02 I negativo -20", -32'sd20);

        // IMM-03: Maximo positivo I-type
        Instr = 32'h7FF30293;
        ImmSrc = 2'b00;
        #10;
        check("IMM-03 I maximo +2047", 32'd2047);

        // IMM-04: Minimo negativo I-type
        Instr = 32'h80030293;
        ImmSrc = 2'b00;
        #10;
        check("IMM-04 I minimo -2048", -32'sd2048);


        // IMM-05: SW con desplazamiento +100
        Instr = 32'h06732223;
        ImmSrc = 2'b01;
        #10;
        check("IMM-05 S positivo +100", 32'd100);

        // IMM-06: SW con desplazamiento -20
        Instr = 32'hFE732623;
        ImmSrc = 2'b01;
        #10;
        check("IMM-06 S negativo -20", -32'sd20);

        // IMM-07: Maximo positivo S-type
        Instr = 32'h7E732FA3;
        ImmSrc = 2'b01;
        #10;
        check("IMM-07 S maximo +2047", 32'd2047);

        // IMM-08: Minimo negativo S-type
        Instr = 32'h80732023;
        ImmSrc = 2'b01;
        #10;
        check("IMM-08 S minimo -2048", -32'sd2048);


        // IMM-09: BEQ x1, x2, +12
        Instr = 32'h00208663;
        ImmSrc = 2'b10;
        #10;
        check("IMM-09 B positivo +12", 32'd12);

        // IMM-10: BLT x3, x4, -8
        Instr = 32'hFE41CCE3;
        ImmSrc = 2'b10;
        #10;
        check("IMM-10 B negativo -8", -32'sd8);

        // IMM-11: BGE con desplazamiento maximo
        Instr = 32'h7E20DFE3;
        ImmSrc = 2'b10;
        #10;
        check("IMM-11 B maximo +4094", 32'd4094);

        // IMM-12: BEQ con desplazamiento minimo
        Instr = 32'h80208063;
        ImmSrc = 2'b10;
        #10;
        check("IMM-12 B minimo -4096", -32'sd4096);


        // IMM-13: JAL x1, +20
        Instr = 32'h014000EF;
        ImmSrc = 2'b11;
        #10;
        check("IMM-13 J positivo +20", 32'd20);

        // IMM-14: JAL x1, -12
        Instr = 32'hFF5FF0EF;
        ImmSrc = 2'b11;
        #10;
        check("IMM-14 J negativo -12", -32'sd12);

        // IMM-15: JAL con desplazamiento maximo
        Instr = 32'h7FFFF0EF;
        ImmSrc = 2'b11;
        #10;
        check("IMM-15 J maximo +1048574", 32'd1048574);

        // IMM-16: JAL con desplazamiento minimo
        Instr = 32'h8000006F;
        ImmSrc = 2'b11;
        #10;
        check("IMM-16 J minimo -1048576",
              -32'sd1048576);


        $display("");
        $display("========== RESUMEN IMMEDIATE GENERATOR ==========");
        $display("Pruebas ejecutadas: %0d", total_tests);
        $display("Pruebas aprobadas:  %0d", passed_tests);
        $display("Pruebas fallidas:   %0d", failed_tests);

        if (failed_tests != 0) begin
            $display("Estado general: FAIL");
            $display("=================================================");
            $fatal(1,
                   "Verificacion ImmGen fallida: %0d pruebas.",
                   failed_tests);
        end
        else begin
            $display("Estado general: PASS");
            $display("=================================================");
            $finish;
        end

    end

endmodule
