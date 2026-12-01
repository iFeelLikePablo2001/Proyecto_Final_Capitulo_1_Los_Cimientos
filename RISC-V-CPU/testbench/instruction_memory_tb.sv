`timescale 1ns/1ps

// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseno de Sistemas Digitales
// Grupo: 4 (Los Ohmnivoros)
//
// Testbench: Instruction Memory
//
// Descripcion:
// Verifica la inicializacion de la memoria con NOP,
// la lectura combinacional de instrucciones y el
// direccionamiento por palabras de 32 bits.
// Pruebas de regresion para el Capitulo 3.
//
// Autor / Developer:
// Nombre: Ivan Arce Quiros
// Fecha de primera version: 13/11/26
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor             | Descripcion
// ------------------------------------------------------------
// 13/11/26    | Ivan Arce Quiros  | Primera version
// 30/11/26    | Ivan Arce Quiros  | Regresion Capitulo 3
// ============================================================

module instruction_memory_tb;

    // Senales del testbench
    logic [31:0] A;
    logic [31:0] RD;

    // Instancia de la memoria bajo prueba
    instruction_memory #(
        .DEPTH(64),
        .INIT_FILE("")
    ) dut (
        .A(A),
        .RD(RD)
    );

    // Contadores de pruebas
    integer total_tests;
    integer passed_tests;
    integer failed_tests;


    task automatic check(
        input string id,
        input logic [31:0] expected
    );
        begin
            total_tests = total_tests + 1;

            if (RD === expected) begin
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

            $display("  RESULTADO ESPERADO:");
            $display("    DEC=%0d | HEX=0x%08h",
                     expected, expected);
            $display("    BIN=%032b", expected);

            $display("  RESULTADO OBTENIDO:");
            $display("    DEC=%0d | HEX=0x%08h", RD, RD);
            $display("    BIN=%032b", RD);

            $display("----------------------------------------");
        end
    endtask


    initial begin

        A = 0;

        total_tests  = 0;
        passed_tests = 0;
        failed_tests = 0;


        A = 32'd0;
        #10;
        check("IM-01 Inicializacion NOP", 32'h00000013);

        dut.mem[0]  = 32'h00A00093; // ADDI x1, x0, 10
        dut.mem[1]  = 32'h01400113; // ADDI x2, x0, 20
        dut.mem[2]  = 32'h002081B3; // ADD x3, x1, x2
        dut.mem[63] = 32'h00500293; // ADDI x5, x0, 5

        A = 32'd0;
        #10;
        check("IM-02 Lectura direccion 0",
              32'h00A00093);

      
        A = 32'd4;
        #10;
        check("IM-03 Lectura direccion 4",
              32'h01400113);


        A = 32'd8;
        #10;
        check("IM-04 Lectura direccion 8",
              32'h002081B3);


        A = 32'd252;
        #10;
        check("IM-05 Lectura direccion 252",
              32'h00500293);


        A = 32'd12;
        #10;
        check("IM-06 Posicion sin programa",
              32'h00000013);


        $display("");
        $display("========== RESUMEN INSTRUCTION MEMORY ==========");
        $display("Pruebas ejecutadas: %0d", total_tests);
        $display("Pruebas aprobadas:  %0d", passed_tests);
        $display("Pruebas fallidas:   %0d", failed_tests);

        if (failed_tests != 0) begin
            $display("Estado general: FAIL");
            $display("================================================");
            $fatal(1,
                   "Verificacion Instruction Memory fallida.");
        end
        else begin
            $display("Estado general: PASS");
            $display("================================================");
            $finish;
        end

    end

endmodule
