`timescale 1ns/1ps

// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseno de Sistemas Digitales
// Grupo: 4 (Los Ohmnivoros)
//
// Testbench: Processor - Capitulo 3
//
// Descripcion:
// Verificacion de integracion de las 11 instrucciones.
// Incluye regresion, BEQ, BLT, BGE, JAL, saltos
// positivos y negativos, valores limite y reset.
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
// 15/11/26    | Ivan Arce Quiros  | Validacion Capitulo 2
// 30/11/26    | Ivan Arce Quiros  | Integracion Capitulo 3
// ============================================================

module processor_tb;

    logic clk;
    logic reset;
    logic [31:0] PC;
    logic [31:0] Instr;

    integer total_tests;
    integer passed_tests;
    integer failed_tests;
    integer ciclos;
    integer i;

    // Procesador completo
    processor dut (
        .clk(clk),
        .reset(reset),
        .PC(PC),
        .Instr(Instr)
    );

    // Reloj: periodo de 10 ns
    initial clk = 0;
    always #5 clk = ~clk;

    // Limite de ciclos de ejecucion
    always @(posedge clk) begin
        if (!reset) begin
            ciclos = ciclos + 1;
            if (ciclos > 200)
                $fatal(1, "ERROR: Limite de ciclos excedido");
        end
    end

    // Tiempo maximo de simulacion
    initial begin
        #2500;
        $fatal(1, "ERROR: Timeout de simulacion");
    end

    // Tarea de verificacion automatica

    task automatic verificar(
        input string nombre,
        input logic [31:0] obtenido,
        input logic [31:0] esperado
    );
        begin
            total_tests = total_tests + 1;

            if (obtenido === esperado) begin
                passed_tests = passed_tests + 1;

                $display("[PASS] %s", nombre);
                $display("  DEC=%0d | HEX=0x%08h",
                         $signed(obtenido), obtenido);
                $display("  BIN=%032b", obtenido);
            end
            else begin
                failed_tests = failed_tests + 1;

                $display("[FAIL] %s", nombre);
                $display("  RESULTADO ESPERADO:");
                $display("    DEC=%0d | HEX=0x%08h",
                         $signed(esperado), esperado);
                $display("    BIN=%032b", esperado);

                $display("  RESULTADO OBTENIDO:");
                $display("    DEC=%0d | HEX=0x%08h",
                         $signed(obtenido), obtenido);
                $display("    BIN=%032b", obtenido);
            end

            $display("----------------------------------------");
        end
    endtask

    // Avanzar un ciclo y verificar el PC

    task automatic avanzar_ciclo(
        input string nombre,
        input logic [31:0] pc_esperado
    );
        begin
            @(posedge clk);
            #1;
            verificar(nombre, PC, pc_esperado);
        end
    endtask

    // Programa principal

    initial begin

        reset = 1;
        total_tests  = 0;
        passed_tests = 0;
        failed_tests = 0;
        ciclos       = 0;

        // Esperar inicializacion de los arreglos
        #1;

        for (i = 0; i < 64; i = i + 1)
            dut.imem.mem[i] = 32'h00000013;

        // PROGRAMA 1 - REGRESION DEL CAPITULO 2

        dut.imem.mem[0]  = 32'h00D00093; // addi x1,x0,13
        dut.imem.mem[1]  = 32'h00700113; // addi x2,x0,7
        dut.imem.mem[2]  = 32'h002081B3; // add x3,x1,x2
        dut.imem.mem[3]  = 32'h40208233; // sub x4,x1,x2
        dut.imem.mem[4]  = 32'h0020F2B3; // and x5,x1,x2
        dut.imem.mem[5]  = 32'h0020E333; // or x6,x1,x2
        dut.imem.mem[6]  = 32'h00402023; // sw x4,0(x0)
        dut.imem.mem[7]  = 32'h00002383; // lw x7,0(x0)
        dut.imem.mem[8]  = 32'hFFD38413; // addi x8,x7,-3
        dut.imem.mem[9]  = 32'h00802223; // sw x8,4(x0)
        dut.imem.mem[10] = 32'h00402483; // lw x9,4(x0)
        dut.imem.mem[11] = 32'h00548533; // add x10,x9,x5

        // PROGRAMA 2 - BEQ, BLT Y BGE

        dut.imem.mem[12] = 32'h00208463; // beq x1,x2,+8
        dut.imem.mem[13] = 32'h00B00593; // addi x11,x0,11
        dut.imem.mem[14] = 32'h00108463; // beq x1,x1,+8
        dut.imem.mem[15] = 32'h06300593; // OMITIR

        dut.imem.mem[16] = 32'h00114463; // blt x2,x1,+8
        dut.imem.mem[17] = 32'h06300613; // OMITIR
        dut.imem.mem[18] = 32'h0020C463; // blt x1,x2,+8
        dut.imem.mem[19] = 32'h00C00613; // addi x12,x0,12

        dut.imem.mem[20] = 32'h0020D463; // bge x1,x2,+8
        dut.imem.mem[21] = 32'h06300693; // OMITIR
        dut.imem.mem[22] = 32'h00115463; // bge x2,x1,+8
        dut.imem.mem[23] = 32'h00D00693; // addi x13,x0,13

        // Comparaciones con distinto signo
        dut.imem.mem[24] = 32'hFFF00713; // addi x14,x0,-1
        dut.imem.mem[25] = 32'h00100793; // addi x15,x0,1
        dut.imem.mem[26] = 32'h00F74463; // blt -1,1,+8
        dut.imem.mem[27] = 32'h06300813; // OMITIR
        dut.imem.mem[28] = 32'h00E7D463; // bge 1,-1,+8
        dut.imem.mem[29] = 32'h06200813; // OMITIR
        dut.imem.mem[30] = 32'h00E7C463; // blt 1,-1,+8
        dut.imem.mem[31] = 32'h01000813; // addi x16,x0,16
        dut.imem.mem[32] = 32'h00F75463; // bge -1,1,+8
        dut.imem.mem[33] = 32'h01100893; // addi x17,x0,17
        dut.imem.mem[34] = 32'h00E75463; // bge -1,-1,+8
        dut.imem.mem[35] = 32'h06300893; // OMITIR

        // PROGRAMA 3 - JAL

        dut.imem.mem[36] = 32'h0080096F; // jal x18,+8
        dut.imem.mem[37] = 32'h06300993; // OMITIR
        dut.imem.mem[38] = 32'h01300993; // addi x19,x0,19

        dut.imem.mem[39] = 32'h0080006F; // jal x0,+8
        dut.imem.mem[40] = 32'h06300A13; // OMITIR
        dut.imem.mem[41] = 32'h01400A13; // addi x20,x0,20

        // PROGRAMA 4 - SALTO NEGATIVO Y BUCLE FINITO

        dut.imem.mem[42] = 32'h00300A93; // addi x21,x0,3
        dut.imem.mem[43] = 32'h00000B13; // addi x22,x0,0
        dut.imem.mem[44] = 32'h001B0B13; // addi x22,x22,1
        dut.imem.mem[45] = 32'hFFFA8A93; // addi x21,x21,-1
        dut.imem.mem[46] = 32'hFF504CE3; // blt x0,x21,-8

        // PROGRAMA 5 - SEGURIDAD Y MEMORIA

        dut.imem.mem[47] = 32'h01700B93; // addi x23,x0,23
        dut.imem.mem[48] = 32'hFFFFFFFF; // Opcode invalido
        dut.imem.mem[49] = 32'h01700423; // SB no soportada
        dut.imem.mem[50] = 32'h04D00013; // addi x0,x0,77
        dut.imem.mem[51] = 32'h01702423; // sw x23,8(x0)
        dut.imem.mem[52] = 32'h00802C03; // lw x24,8(x0)

        // PROGRAMA 6 - VALORES LIMITE CON SIGNO

        dut.imem.mem[53] = 32'h00100C93; // addi x25,x0,1
        dut.imem.mem[54] = 32'h01F00D13; // addi x26,x0,31

        // Repetir 31 veces: x25 = x25 * 2
        dut.imem.mem[55] = 32'h019C8CB3; // add x25,x25,x25
        dut.imem.mem[56] = 32'hFFFD0D13; // addi x26,x26,-1
        dut.imem.mem[57] = 32'hFFA04CE3; // blt x0,x26,-8

        // x25 termina en 0x80000000
        dut.imem.mem[58] = 32'h00FCC463; // blt x25,x15,+8
        dut.imem.mem[59] = 32'h06300D93; // OMITIR
        dut.imem.mem[60] = 32'h00FCD463; // bge x25,x15,+8
        dut.imem.mem[61] = 32'h01B00D93; // addi x27,x0,27
        dut.imem.mem[62] = 32'h0197D263; // bge x15,x25,+4

        // mem[63] permanece como NOP

        // RESET INICIAL

        @(posedge clk);
        #1;

        verificar("RESET PC inicial", PC, 32'd0);
        verificar("FETCH primera instruccion",
                  Instr, 32'h00D00093);

        reset = 0;

        // REGRESION CAPITULO 2

        avanzar_ciclo("CPU-01 ADDI PC", 32'd4);
        verificar("CPU-01 x1=13", dut.rf.regs[1], 32'd13);

        avanzar_ciclo("CPU-02 ADDI PC", 32'd8);
        verificar("CPU-02 x2=7", dut.rf.regs[2], 32'd7);

        avanzar_ciclo("CPU-03 ADD PC", 32'd12);
        verificar("CPU-03 x3=20", dut.rf.regs[3], 32'd20);

        avanzar_ciclo("CPU-04 SUB PC", 32'd16);
        verificar("CPU-04 x4=6", dut.rf.regs[4], 32'd6);

        avanzar_ciclo("CPU-05 AND PC", 32'd20);
        verificar("CPU-05 x5=5", dut.rf.regs[5], 32'd5);

        avanzar_ciclo("CPU-06 OR PC", 32'd24);
        verificar("CPU-06 x6=15", dut.rf.regs[6], 32'd15);

        avanzar_ciclo("CPU-07 SW PC", 32'd28);
        verificar("CPU-07 Mem[0]=6",
                  dut.dmem.mem[0], 32'd6);

        avanzar_ciclo("CPU-08 LW PC", 32'd32);
        verificar("CPU-08 x7=6", dut.rf.regs[7], 32'd6);

        avanzar_ciclo("CPU-09 ADDI negativo PC", 32'd36);
        verificar("CPU-09 x8=3", dut.rf.regs[8], 32'd3);

        avanzar_ciclo("CPU-10 SW PC", 32'd40);
        verificar("CPU-10 Mem[1]=3",
                  dut.dmem.mem[1], 32'd3);

        avanzar_ciclo("CPU-11 LW PC", 32'd44);
        verificar("CPU-11 x9=3", dut.rf.regs[9], 32'd3);

        avanzar_ciclo("CPU-12 ADD PC", 32'd48);
        verificar("CPU-12 x10=8", dut.rf.regs[10], 32'd8);

        // BEQ - TOMADA Y NO TOMADA

        // x1=13, x2=7 -> No salta
        avanzar_ciclo("BEQ-01 No tomada", 32'd52);

        avanzar_ciclo("BEQ-02 Ejecutar x11", 32'd56);
        verificar("BEQ-02 x11=11", dut.rf.regs[11], 32'd11);

        // x1=x1 -> Salta de PC 56 a 64
        avanzar_ciclo("BEQ-03 Tomada +8", 32'd64);
        verificar("BEQ-04 Instruccion omitida",
                  dut.rf.regs[11], 32'd11);

        // BLT - TOMADA Y NO TOMADA

        // 7 < 13 -> verdadero
        avanzar_ciclo("BLT-01 Tomada +8", 32'd72);
        verificar("BLT-02 Instruccion omitida",
                  dut.rf.regs[12], 32'd0);

        // 13 < 7 -> falso
        avanzar_ciclo("BLT-03 No tomada", 32'd76);

        avanzar_ciclo("BLT-04 Ejecutar x12", 32'd80);
        verificar("BLT-04 x12=12", dut.rf.regs[12], 32'd12);

        // BGE - TOMADA Y NO TOMADA

        // 13 >= 7 -> verdadero
        avanzar_ciclo("BGE-01 Tomada +8", 32'd88);
        verificar("BGE-02 Instruccion omitida",
                  dut.rf.regs[13], 32'd0);

        // 7 >= 13 -> falso
        avanzar_ciclo("BGE-03 No tomada", 32'd92);

        avanzar_ciclo("BGE-04 Ejecutar x13", 32'd96);
        verificar("BGE-04 x13=13", dut.rf.regs[13], 32'd13);

        // COMPARACIONES CON DISTINTO SIGNO

        avanzar_ciclo("SIGNO-01 Inicializar -1", 32'd100);
        verificar("SIGNO-01 x14=-1",
                  dut.rf.regs[14], 32'hFFFFFFFF);

        avanzar_ciclo("SIGNO-02 Inicializar 1", 32'd104);
        verificar("SIGNO-02 x15=1",
                  dut.rf.regs[15], 32'd1);

        // -1 < 1 -> verdadero
        avanzar_ciclo("SIGNO-03 BLT tomada", 32'd112);
        verificar("SIGNO-03 x16 sin modificar",
                  dut.rf.regs[16], 32'd0);

        // 1 >= -1 -> verdadero
        avanzar_ciclo("SIGNO-04 BGE tomada", 32'd120);
        verificar("SIGNO-04 x16 sin modificar",
                  dut.rf.regs[16], 32'd0);

        // 1 < -1 -> falso
        avanzar_ciclo("SIGNO-05 BLT no tomada", 32'd124);

        avanzar_ciclo("SIGNO-06 Ejecutar x16", 32'd128);
        verificar("SIGNO-06 x16=16",
                  dut.rf.regs[16], 32'd16);

        // -1 >= 1 -> falso
        avanzar_ciclo("SIGNO-07 BGE no tomada", 32'd132);

        avanzar_ciclo("SIGNO-08 Ejecutar x17", 32'd136);
        verificar("SIGNO-08 x17=17",
                  dut.rf.regs[17], 32'd17);

        // -1 >= -1 -> verdadero (igualdad)
        avanzar_ciclo("SIGNO-09 BGE igualdad", 32'd144);
        verificar("SIGNO-09 x17 sin modificar",
                  dut.rf.regs[17], 32'd17);

        // JAL - SALTO Y DIRECCION DE RETORNO

        // PC=144, offset=+8
        // PC destino=152, x18=148
        avanzar_ciclo("JAL-01 Salto a PC=152", 32'd152);
        verificar("JAL-02 Enlace PC+4",
                  dut.rf.regs[18], 32'd148);
        verificar("JAL-03 Instruccion omitida",
                  dut.rf.regs[19], 32'd0);

        avanzar_ciclo("JAL-04 Ejecutar destino", 32'd156);
        verificar("JAL-04 x19=19",
                  dut.rf.regs[19], 32'd19);

        // JAL con rd=x0
        avanzar_ciclo("JAL-05 Salto con x0", 32'd164);
        verificar("JAL-06 x0 permanece cero",
                  dut.rf.regs[0], 32'd0);
        verificar("JAL-07 Instruccion omitida",
                  dut.rf.regs[20], 32'd0);

        avanzar_ciclo("JAL-08 Ejecutar destino", 32'd168);
        verificar("JAL-08 x20=20",
                  dut.rf.regs[20], 32'd20);

        // BUCLE FINITO CON DESPLAZAMIENTO NEGATIVO

        avanzar_ciclo("LOOP-01 Inicializar contador", 32'd172);
        verificar("LOOP-01 x21=3",
                  dut.rf.regs[21], 32'd3);

        avanzar_ciclo("LOOP-02 Inicializar acumulador", 32'd176);
        verificar("LOOP-02 x22=0",
                  dut.rf.regs[22], 32'd0);

        // Tres iteraciones:
        // PC 176 -> 180 -> 184 -> 176
        // En la ultima, PC 184 -> 188

        for (i = 0; i < 3; i = i + 1) begin

            avanzar_ciclo(
                $sformatf("LOOP-03 Suma iteracion %0d", i+1),
                32'd180
            );

            verificar(
                $sformatf("LOOP-04 x22 iteracion %0d", i+1),
                dut.rf.regs[22],
                i+1
            );

            avanzar_ciclo(
                $sformatf("LOOP-05 Decremento %0d", i+1),
                32'd184
            );

            verificar(
                $sformatf("LOOP-06 x21 iteracion %0d", i+1),
                dut.rf.regs[21],
                2-i
            );

            if (i < 2) begin
                avanzar_ciclo(
                    $sformatf("LOOP-07 Salto negativo %0d", i+1),
                    32'd176
                );
            end
            else begin
                avanzar_ciclo(
                    "LOOP-08 Condicion falsa y salida",
                    32'd188
                );
            end
        end

        verificar("LOOP-09 Resultado final x22=3",
                  dut.rf.regs[22], 32'd3);

        verificar("LOOP-10 Contador final x21=0",
                  dut.rf.regs[21], 32'd0);

        // INSTRUCCIONES NO SOPORTADAS Y X0

        avanzar_ciclo("SEG-01 Inicializar x23", 32'd192);
        verificar("SEG-01 x23=23",
                  dut.rf.regs[23], 32'd23);

        // Opcode invalido: no debe modificar x31
        avanzar_ciclo("SEG-02 Opcode invalido", 32'd196);
        verificar("SEG-02 x31 permanece cero",
                  dut.rf.regs[31], 32'd0);
        verificar("SEG-02 x23 permanece 23",
                  dut.rf.regs[23], 32'd23);

        // SB no soportada: Mem[2] debe permanecer en cero
        avanzar_ciclo("SEG-03 Store no soportada", 32'd200);
        verificar("SEG-03 Mem[2] sin modificar",
                  dut.dmem.mem[2], 32'd0);

        // Intento de escribir x0
        avanzar_ciclo("SEG-04 ADDI a x0", 32'd204);
        verificar("SEG-04 x0 permanece cero",
                  dut.rf.regs[0], 32'd0);

        // Escritura y lectura de memoria
        avanzar_ciclo("SEG-05 SW PC", 32'd208);
        verificar("SEG-05 Mem[2]=23",
                  dut.dmem.mem[2], 32'd23);

        avanzar_ciclo("SEG-06 LW PC", 32'd212);
        verificar("SEG-06 x24=23",
                  dut.rf.regs[24], 32'd23);


        // VALOR LIMITE DE 32 BITS CON SIGNO

        avanzar_ciclo("LIM-01 Inicializar x25=1", 32'd216);
        verificar("LIM-01 x25=1",
                  dut.rf.regs[25], 32'd1);

        avanzar_ciclo("LIM-02 Inicializar x26=31", 32'd220);
        verificar("LIM-02 x26=31",
                  dut.rf.regs[26], 32'd31);

        // Duplicamos el valor 31 veces.
        // Resultado: 0x80000000 = -2147483648

        for (i = 0; i < 31; i = i + 1) begin

            avanzar_ciclo(
                $sformatf("LIM-03 Duplicar iteracion %0d", i+1),
                32'd224
            );

            avanzar_ciclo(
                $sformatf("LIM-04 Decrementar iteracion %0d", i+1),
                32'd228
            );

            if (i < 30) begin
                avanzar_ciclo(
                    $sformatf("LIM-05 Salto negativo %0d", i+1),
                    32'd220
                );
            end
            else begin
                avanzar_ciclo(
                    "LIM-06 Salida del bucle",
                    32'd232
                );
            end
        end

        verificar("LIM-07 x25 minimo con signo",
                  dut.rf.regs[25], 32'h80000000);

        verificar("LIM-08 x26 contador cero",
                  dut.rf.regs[26], 32'd0);

        // -2147483648 < 1 -> verdadero
        avanzar_ciclo("LIM-09 BLT minimo tomada", 32'd240);
        verificar("LIM-09 Instruccion omitida",
                  dut.rf.regs[27], 32'd0);

        // -2147483648 >= 1 -> falso
        avanzar_ciclo("LIM-10 BGE minimo no tomada", 32'd244);

        avanzar_ciclo("LIM-11 Ejecutar x27", 32'd248);
        verificar("LIM-11 x27=27",
                  dut.rf.regs[27], 32'd27);

        // 1 >= -2147483648 -> verdadero
        avanzar_ciclo("LIM-12 BGE minimo tomada", 32'd252);

        // COMPROBACIONES FINALES

        verificar("FINAL Total de ciclos",
                  ciclos, 32'd150);

        verificar("FINAL x0", dut.rf.regs[0], 32'd0);
        verificar("FINAL x3", dut.rf.regs[3], 32'd20);
        verificar("FINAL x4", dut.rf.regs[4], 32'd6);
        verificar("FINAL x5", dut.rf.regs[5], 32'd5);
        verificar("FINAL x6", dut.rf.regs[6], 32'd15);

        verificar("FINAL x11", dut.rf.regs[11], 32'd11);
        verificar("FINAL x12", dut.rf.regs[12], 32'd12);
        verificar("FINAL x13", dut.rf.regs[13], 32'd13);

        verificar("FINAL x14", dut.rf.regs[14],
                  32'hFFFFFFFF);

        verificar("FINAL x16", dut.rf.regs[16], 32'd16);
        verificar("FINAL x17", dut.rf.regs[17], 32'd17);
        verificar("FINAL x18", dut.rf.regs[18], 32'd148);
        verificar("FINAL x19", dut.rf.regs[19], 32'd19);
        verificar("FINAL x20", dut.rf.regs[20], 32'd20);
        verificar("FINAL x21", dut.rf.regs[21], 32'd0);
        verificar("FINAL x22", dut.rf.regs[22], 32'd3);
        verificar("FINAL x23", dut.rf.regs[23], 32'd23);
        verificar("FINAL x24", dut.rf.regs[24], 32'd23);

        verificar("FINAL x25 minimo", dut.rf.regs[25],
                  32'h80000000);

        verificar("FINAL x26", dut.rf.regs[26], 32'd0);
        verificar("FINAL x27", dut.rf.regs[27], 32'd27);
        verificar("FINAL x31", dut.rf.regs[31], 32'd0);

        verificar("FINAL Mem[0]",
                  dut.dmem.mem[0], 32'd6);
        verificar("FINAL Mem[1]",
                  dut.dmem.mem[1], 32'd3);
        verificar("FINAL Mem[2]",
                  dut.dmem.mem[2], 32'd23);

        // RESET FINAL
        // PC=252 contiene un NOP.
        // Se comprueba que reset devuelve el PC a cero.
        reset = 1;

        @(posedge clk);
        #1;

        verificar("RESET FINAL PC=0", PC, 32'd0);

        verificar("RESET FINAL conserva x24",
                  dut.rf.regs[24], 32'd23);

        verificar("RESET FINAL conserva Mem[2]",
                  dut.dmem.mem[2], 32'd23);

        // RESUMEN

        $display("");
        $display("========== RESUMEN PROCESSOR CAPITULO 3 ==========");
        $display("Pruebas ejecutadas: %0d", total_tests);
        $display("Pruebas aprobadas:  %0d", passed_tests);
        $display("Pruebas fallidas:   %0d", failed_tests);

        if (failed_tests == 0) begin
            $display("Estado general: PASS");
            $display("==================================================");
            $finish;
        end
        else begin
            $display("Estado general: FAIL");
            $display("==================================================");
            $fatal(1,
                   "Verificacion del procesador fallida.");
        end

    end

endmodule
