# Procesador RISC-V Uniciclo

## Diseño de Sistemas Digitales (EL-3310)

**Instituto Tecnológico de Costa Rica · Escuela de Ingeniería Electrónica**
**Profesor:** Ing. Michael González Vega

### Capítulo 3 - Nuestro procesador

Este repositorio contiene la versión final del procesador RISC-V de 32 bits, uniciclo, escrito en SystemVerilog, junto con los testbenches de todos los módulos y del procesador completo. El procesador ejecuta una instrucción por ciclo de reloj y soporta once instrucciones RV32I: `add`, `sub`, `and`, `or`, `addi`, `lw`, `sw`, `beq`, `jal`, `blt` y `bge`.

| Capítulo | Contenido | Estado |
|---|---|---|
| 1 · Los cimientos | ALU, Register File, Immediate Generator (I/S), MUX 2:1 | Entregado y verificado |
| 2 · El datapath cobra vida | Program Counter, memorias, Control Unit, Processor | Entregado y verificado |
| 3 · Nuestro procesador | `beq`, `blt`, `bge`, `jal`; `branch_unit`, `mux3to1`, inmediatos B/J, lógica del siguiente PC | Entregado y verificado |

## Grupo

Nombre de grupo: **Grupo 4 — Los Ohmnívoros**

## Integrantes y roles

| Integrante | Rol | Aportes principales |
|---|---|---|
| Karla Priscila Arias Arias | Team Lead | Coordinación del equipo, distribución de tareas y seguimiento de las entregas (Cap. 3) |
| Pablo Andrés Cabrera Montealegre | Hardware Developer 1 y documentación | `imm_gen` (I/S) y `mux` (Cap. 1); `control_unit` y `processor` (Cap. 2); `branch_unit`, `mux3to1`, lógica del siguiente PC en `processor` y correcciones a `control_unit` (Cap. 3); README, informes y diagrama del datapath |
| Julián Murillo Wo Ching | Hardware Developer 2 | `alu` y `register_file` (Cap. 1); `program_counter`, `instruction_memory` y `data_memory` (Cap. 2); inmediatos B y J en `imm_gen` e identificación de `beq`, `blt`, `bge` y `jal` en `control_unit` (Cap. 3) |
| Iván Josué Arce Quirós | Verification Engineer | Testbenches de todos los módulos y del procesador, casos de prueba y matriz de verificación |
| Chavelli Fernández Murillo | Documentación | Redacción y revisión del informe técnico y del README (Cap. 3) |


## Estructura

```text
RISC-V-CPU/
├── src/
│   ├── alu.sv                    ALU de 32 bits (Cap. 1)
│   ├── register_file.sv          Banco de 32 registros (Cap. 1)
│   ├── imm_gen.sv                Inmediatos I y S (Cap. 1), B y J (Cap. 3)
│   ├── mux.sv                    Módulo mux2to1 parametrizable (Cap. 1)
│   ├── program_counter.sv        Registro del PC (Cap. 2)
│   ├── instruction_memory.sv     Memoria de instrucciones (Cap. 2)
│   ├── data_memory.sv            Memoria de datos (Cap. 2)
│   ├── control_unit.sv           Unidad de control (Cap. 2, ampliada en Cap. 3)
│   ├── branch_unit.sv            Condición de beq/blt/bge (Cap. 3)
│   ├── mux3to1.sv                Multiplexor de resultado 3:1 (Cap. 3)
│   └── processor.sv              Módulo top / datapath (Cap. 2, ampliado en Cap. 3)
├── testbench/
│   ├── alu_tb.sv
│   ├── register_file_tb.sv
│   ├── imm_gen_tb.sv
│   ├── mux_tb.sv
│   ├── program_counter_tb.sv
│   ├── instruction_memory_tb.sv
│   ├── data_memory_tb.sv
│   ├── control_unit_tb.sv
│   ├── branch_unit_tb.sv
│   ├── mux3to1_tb.sv
│   ├── processor_tb.sv           Integración (programa del Cap. 3)
│   ├── Links/                    Enlaces de EDA Playground (.txt)
│   └── Imagenes de Pruebas/      Capturas de consola por módulo
├── docs/
│   ├── Informe_Final_Grupo4.pdf  Informe técnico final (incluye la matriz de pruebas)
│   └── Datapath.png              Diagrama propio del datapath
└── README.md
```

## Módulos

### Capítulo 1

- **ALU** (`alu.sv`): suma (`0000`), resta (`0001`), AND (`0010`) y OR (`0011`) de 32 bits; salida `Zero`. Los códigos no definidos producen 0.
- **Register File** (`register_file.sv`): 32 registros de 32 bits, dos lecturas combinacionales y una escritura síncrona. `x0` siempre vale cero.
- **Immediate Generator** (`imm_gen.sv`): inmediatos I y S con extensión de signo; ampliado en el Cap. 3.
- **Multiplexor 2 a 1** (`mux.sv`, módulo `mux2to1`): parametrizable con `WIDTH` (32 por defecto).

### Capítulo 2

- **Program Counter** (`program_counter.sv`): registro de 32 bits con reset síncrono activo en alto a `0x00000000`. Solo almacena la dirección; el siguiente PC se calcula en `processor.sv`.
- **Instruction Memory** (`instruction_memory.sv`): 64 palabras (256 bytes), solo lectura, lectura combinacional, inicializada con NOP.
- **Data Memory** (`data_memory.sv`): 64 palabras, lectura combinacional y escritura síncrona con `MemWrite`, inicializada en cero.
- **Control Unit** (`control_unit.sv`): decodifica `opcode`, `funct3` y `funct7`. Valores por defecto sin escrituras ni cambio de flujo; las instrucciones no reconocidas equivalen a una NOP.
- **Processor** (`processor.sv`): módulo top con entradas `clk` y `reset` y salidas `PC` e `Instr`.

### Capítulo 3 (nuevos y ampliados)

- **Branch Unit** (`branch_unit.sv`, nuevo): calcula `eq = (RD1 == RD2)` y `lt = ($signed(RD1) < $signed(RD2))` y selecciona según `funct3`. Si `Branch = 0` o `funct3` no está soportado, `BranchTaken = 0`.
- **MUX 3:1** (`mux3to1.sv`, nuevo): parametrizable; `00` → A, `01` → B, `10` → C, `11` → 0.
- **Immediate Generator** (ampliado): formatos B (`ImmSrc = 10`) y J (`ImmSrc = 11`).
- **Control Unit** (ampliada): opcodes `1100011` (tipo B) y `1101111` (`jal`), salidas `Branch` y `Jump`, `ResultSrc` de 2 bits.
- **Processor** (ampliado): señales `PCPlus4`, `PCTarget`, `BranchTaken` y `PCSrc`; instancias `bu` y `mux_pcnext`; multiplexor de resultado `mux3to1`.

## Diseño

### Instrucciones soportadas

| Instrucción | Formato | opcode | funct3 | funct7 | Operación |
|---|:-:|:-:|:-:|:-:|---|
| `add rd, rs1, rs2` | R | 0110011 | 000 | 0000000 | `rd = rs1 + rs2` |
| `sub rd, rs1, rs2` | R | 0110011 | 000 | 0100000 | `rd = rs1 - rs2` |
| `and rd, rs1, rs2` | R | 0110011 | 111 | 0000000 | `rd = rs1 & rs2` |
| `or rd, rs1, rs2` | R | 0110011 | 110 | 0000000 | `rd = rs1 \| rs2` |
| `addi rd, rs1, imm` | I | 0010011 | 000 | — | `rd = rs1 + imm` |
| `lw rd, imm(rs1)` | I | 0000011 | 010 | — | `rd = Mem[rs1 + imm]` |
| `sw rs2, imm(rs1)` | S | 0100011 | 010 | — | `Mem[rs1 + imm] = rs2` |
| `beq rs1, rs2, off` | B | 1100011 | 000 | — | si `rs1 == rs2`: `PC = PC + off` |
| `blt rs1, rs2, off` | B | 1100011 | 100 | — | si `rs1 < rs2` (con signo): `PC = PC + off` |
| `bge rs1, rs2, off` | B | 1100011 | 101 | — | si `rs1 >= rs2` (con signo): `PC = PC + off` |
| `jal rd, off` | J | 1101111 | — | — | `rd = PC + 4`; `PC = PC + off` |

Los desplazamientos son relativos al PC de la instrucción actual y se expresan en bytes. En las demás instrucciones el siguiente PC es `PC + 4`.

### Señales de control

| Instrucción | RegWrite | ALUSrc | ALUControl | ImmSrc | MemWrite | ResultSrc | Branch | Jump | PCSrc = 1 si… |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|---|
| `add` | 1 | 0 | 0000 | 00 | 0 | 00 | 0 | 0 | nunca |
| `sub` | 1 | 0 | 0001 | 00 | 0 | 00 | 0 | 0 | nunca |
| `and` | 1 | 0 | 0010 | 00 | 0 | 00 | 0 | 0 | nunca |
| `or` | 1 | 0 | 0011 | 00 | 0 | 00 | 0 | 0 | nunca |
| `addi` | 1 | 1 | 0000 | 00 | 0 | 00 | 0 | 0 | nunca |
| `lw` | 1 | 1 | 0000 | 00 | 0 | 01 | 0 | 0 | nunca |
| `sw` | 0 | 1 | 0000 | 01 | 1 | 00* | 0 | 0 | nunca |
| `beq` | 0 | 0* | 0000* | 10 | 0 | 00* | 1 | 0 | `rs1 == rs2` |
| `blt` | 0 | 0* | 0000* | 10 | 0 | 00* | 1 | 0 | `rs1 < rs2` (con signo) |
| `bge` | 0 | 0* | 0000* | 10 | 0 | 00* | 1 | 0 | `rs1 >= rs2` (con signo) |
| `jal` | 1 | 0* | 0000* | 11 | 0 | 10 | 0 | 1 | siempre |
| No soportada | 0 | 0 | 0000 | 00 | 0 | 00 | 0 | 0 | nunca |

`*` = valor fijo que no afecta el resultado. Una instrucción no soportada deja todas las señales en su valor por defecto y no escribe en registros ni en memoria y continúa en `PC + 4`.

- **ImmSrc:** `00` I, `01` S, `10` B, `11` J. En B y J el bit 0 del desplazamiento es implícitamente 0; en todos los formatos `Instr[31]` extiende el signo a 32 bits.

  | ImmSrc | Formato | `ImmExt` (`I` = `Instr`) | Rango (bytes) |
  |:-:|:-:|---|---|
  | `00` | I | `{{20{I[31]}}, I[31:20]}` | −2048 … +2047 |
  | `01` | S | `{{20{I[31]}}, I[31:25], I[11:7]}` | −2048 … +2047 |
  | `10` | B | `{{19{I[31]}}, I[31], I[7], I[30:25], I[11:8], 1'b0}` | −4096 … +4094 |
  | `11` | J | `{{11{I[31]}}, I[31], I[19:12], I[20], I[30:21], 1'b0}` | −1048576 … +1048574 |

- **ResultSrc** (dato que se escribe en `rd`): `00` resultado de la ALU, `01` dato leído de la memoria de datos (`lw`), `10` `PC + 4` (`jal`).
- **Siguiente PC:** `PCSrc = Jump | BranchTaken`. Con `PCSrc = 0` el siguiente PC es `PC + 4`; con `PCSrc = 1` es `PC + ImmExt` (`PCTarget`). Un solo sumador sirve para `beq`, `blt`, `bge` y `jal`.
- **Comparación con signo:** `branch_unit` usa un comparador directo (`$signed(RD1) < $signed(RD2)`) y no el signo de la resta de la ALU, porque ese signo es incorrecto cuando la resta desborda (ej.: `0x80000000 - 1 = 0x7FFFFFFF`).

### Reloj, reset y memorias

- PC, banco de registros y memoria de datos se actualizan en el **flanco positivo** de `clk`. Las lecturas son combinacionales.
- **Reset síncrono, activo en alto:** en cada flanco positivo con `reset = 1` el PC pasa a `0x00000000`. Puede activarse de nuevo en cualquier momento y su efecto se repite en cada flanco en que esté activo.
- **Memorias:** 64 palabras de 32 bits (256 bytes). 
- `x0` siempre vale cero, incluso si una instrucción como intenta escribir en el.

## Ambiente de trabajo

Editor: Visual Studio Code.

Simulación oficial: EDA Playground. Los módulos y testbenches también se probaron localmente con Icarus Verilog; los archivos `.sv` locales son los mismos que se simulan en EDA Playground.

### Enlaces a las simulaciones en EDA Playground

El enlace **Processor** ejecuta la integración completa: contiene todos los archivos de `src/` y el programa de prueba está cargado dentro de `processor_tb.sv`.

| Testbench | Tipo | Enlace |
|---|---|---|
| **`processor_tb` (integración)** | Integración (Cap. 3) | https://www.edaplayground.com/x/imZJ |
| `branch_unit_tb` | Nuevo | https://www.edaplayground.com/x/XbLf |
| `mux3to1_tb` | Nuevo | https://www.edaplayground.com/x/B5k_ |
| `imm_gen_tb` | Ampliado | https://www.edaplayground.com/x/QaDe |
| `control_unit_tb` | Ampliado | https://www.edaplayground.com/x/bvZk |
| `instruction_memory_tb` | Regresión | https://www.edaplayground.com/x/dXuv |
| `alu_tb` | Regresión | https://www.edaplayground.com/x/rArT |
| `register_file_tb` | Regresión | https://www.edaplayground.com/x/9NTD |
| `mux_tb` | Regresión | https://www.edaplayground.com/x/vY9z |
| `program_counter_tb` | Regresión | https://www.edaplayground.com/x/ZXzW |
| `data_memory_tb` | Regresión | https://www.edaplayground.com/x/QuXL |

Los mismos enlaces están en `testbench/Links/`.

### Para una ejecucion local con Icarus Verilog

Desde la carpeta `RISC-V-CPU/`:

```bash
# Cualquier módulo: reemplazar <modulo>_tb por el nombre adecuado
iverilog -g2012 -o sim src/*.sv testbench/<modulo>.sv
vvp sim
```

## Codificacion del programa

Las instrucciones se codificaron manualmente a partir de los formatos R, I, S, B y J. Ambos programas se cargan escribiendo el arreglo `mem` de la memoria de instrucciones desde `processor_tb.sv`.

### Programa de regresión (Capítulo 2) 

| Dirección | Código | Instrucción | Resultado esperado |
|:-:|:-:|---|---|
| 0x00 | `0x00D00093` | `addi x1, x0, 13` | x1 = 13 |
| 0x04 | `0x00700113` | `addi x2, x0, 7` | x2 = 7 |
| 0x08 | `0x002081B3` | `add x3, x1, x2` | x3 = 20 |
| 0x0C | `0x40208233` | `sub x4, x1, x2` | x4 = 6 |
| 0x10 | `0x0020F2B3` | `and x5, x1, x2` | x5 = 5 |
| 0x14 | `0x0020E333` | `or x6, x1, x2` | x6 = 15 |
| 0x18 | `0x00402023` | `sw x4, 0(x0)` | Mem[0x00] (`mem[0]`) = 6 |
| 0x1C | `0x00002383` | `lw x7, 0(x0)` | x7 = 6 |
| 0x20 | `0xFFD38413` | `addi x8, x7, -3` | x8 = 3 |
| 0x24 | `0x00802223` | `sw x8, 4(x0)` | Mem[0x04] (`mem[1]`) = 3 |
| 0x28 | `0x00402483` | `lw x9, 4(x0)` | x9 = 3 |
| 0x2C | `0x00548533` | `add x10, x9, x5` | x10 = 8 |

### Programa integrador (Capítulo 3)

Continúa después del programa de regresión; en total son 63 instrucciones. Cada bifurcación tomada omite una instrucción `addi rd, x0, 99` y se verifica de manera que si se ejecutara por error, el registro quedaría en 99 y la comprobación fallaría.

| Dirección | Código | Instrucción | Resultado esperado |
|:-:|:-:|---|---|
| 0x30 | `0x00208463` | `beq x1, x2, 8` | 13 = 7 falsa: PC = 0x34 |
| 0x34 | `0x00B00593` | `addi x11, x0, 11` | x11 = 11 |
| 0x38 | `0x00108463` | `beq x1, x1, 8` | 13 = 13 verdadera: PC = 0x40 |
| 0x3C | `0x06300593` | `addi x11, x0, 99` | *omitida* |
| 0x40 | `0x00114463` | `blt x2, x1, 8` | 7 < 13 verdadera: PC = 0x48 |
| 0x44 | `0x06300613` | `addi x12, x0, 99` | *omitida* |
| 0x48 | `0x0020C463` | `blt x1, x2, 8` | 13 < 7 falsa: PC = 0x4C |
| 0x4C | `0x00C00613` | `addi x12, x0, 12` | x12 = 12 |
| 0x50 | `0x0020D463` | `bge x1, x2, 8` | 13 ≥ 7 verdadera: PC = 0x58 |
| 0x54 | `0x06300693` | `addi x13, x0, 99` | *omitida* |
| 0x58 | `0x00115463` | `bge x2, x1, 8` | 7 ≥ 13 falsa: PC = 0x5C |
| 0x5C | `0x00D00693` | `addi x13, x0, 13` | x13 = 13 |
| 0x60 | `0xFFF00713` | `addi x14, x0, -1` | x14 = −1 (`0xFFFFFFFF`) |
| 0x64 | `0x00100793` | `addi x15, x0, 1` | x15 = 1 |
| 0x68 | `0x00F74463` | `blt x14, x15, 8` | −1 < 1 verdadera: PC = 0x70 |
| 0x6C | `0x06300813` | `addi x16, x0, 99` | *omitida* |
| 0x70 | `0x00E7D463` | `bge x15, x14, 8` | 1 ≥ −1 verdadera: PC = 0x78 |
| 0x74 | `0x06200813` | `addi x16, x0, 98` | *omitida* |
| 0x78 | `0x00E7C463` | `blt x15, x14, 8` | 1 < −1 falsa: PC = 0x7C |
| 0x7C | `0x01000813` | `addi x16, x0, 16` | x16 = 16 |
| 0x80 | `0x00F75463` | `bge x14, x15, 8` | −1 ≥ 1 falsa: PC = 0x84 |
| 0x84 | `0x01100893` | `addi x17, x0, 17` | x17 = 17 |
| 0x88 | `0x00E75463` | `bge x14, x14, 8` | −1 ≥ −1 verdadera (igualdad): PC = 0x90 |
| 0x8C | `0x06300893` | `addi x17, x0, 99` | *omitida* |
| 0x90 | `0x0080096F` | `jal x18, 8` | x18 = PC + 4 = 0x94 (148); PC = 0x98 |
| 0x94 | `0x06300993` | `addi x19, x0, 99` | *omitida* |
| 0x98 | `0x01300993` | `addi x19, x0, 19` | x19 = 19 |
| 0x9C | `0x0080006F` | `jal x0, 8` | x0 sigue en 0; PC = 0xA4 |
| 0xA0 | `0x06300A13` | `addi x20, x0, 99` | *omitida* |
| 0xA4 | `0x01400A13` | `addi x20, x0, 20` | x20 = 20 |
| 0xA8 | `0x00300A93` | `addi x21, x0, 3` | contador x21 = 3 |
| 0xAC | `0x00000B13` | `addi x22, x0, 0` | acumulador x22 = 0 |
| 0xB0 | `0x001B0B13` | `addi x22, x22, 1` | x22 ← x22 + 1 (cuerpo del bucle) |
| 0xB4 | `0xFFFA8A93` | `addi x21, x21, -1` | x21 ← x21 − 1 |
| 0xB8 | `0xFF504CE3` | `blt x0, x21, -8` | vuelve a 0xB0 dos veces; sale con x22 = 3, x21 = 0 |
| 0xBC | `0x01700B93` | `addi x23, x0, 23` | x23 = 23 |
| 0xC0 | `0xFFFFFFFF` | (opcode `1111111`) | no soportada: sin escrituras |
| 0xC4 | `0x01700423` | `sb x23, 8(x0)` | no soportada: Mem[0x08] sigue en 0 |
| 0xC8 | `0x04D00013` | `addi x0, x0, 77` | intento de escribir x0: sigue en 0 |
| 0xCC | `0x01702423` | `sw x23, 8(x0)` | Mem[0x08] (`mem[2]`) = 23 |
| 0xD0 | `0x00802C03` | `lw x24, 8(x0)` | x24 = 23 |
| 0xD4 | `0x00100C93` | `addi x25, x0, 1` | x25 = 1 |
| 0xD8 | `0x01F00D13` | `addi x26, x0, 31` | contador x26 = 31 |
| 0xDC | `0x019C8CB3` | `add x25, x25, x25` | x25 ← 2·x25 (cuerpo del bucle) |
| 0xE0 | `0xFFFD0D13` | `addi x26, x26, -1` | x26 ← x26 − 1 |
| 0xE4 | `0xFFA04CE3` | `blt x0, x26, -8` | vuelve a 0xDC 30 veces; sale con x25 = `0x80000000` |
| 0xE8 | `0x00FCC463` | `blt x25, x15, 8` | −2³¹ < 1 verdadera: PC = 0xF0 |
| 0xEC | `0x06300D93` | `addi x27, x0, 99` | *omitida* |
| 0xF0 | `0x00FCD463` | `bge x25, x15, 8` | −2³¹ ≥ 1 falsa: PC = 0xF4 |
| 0xF4 | `0x01B00D93` | `addi x27, x0, 27` | x27 = 27 |
| 0xF8 | `0x0197D263` | `bge x15, x25, 4` | 1 ≥ −2³¹ verdadera (+4): PC = 0xFC |
| 0xFC | `0x00000013` | `nop` (inicialización) | fin del programa |

**Condición de finalización y límite de ciclos.** El programa termina en `PC = 0xFC` después de **150 ciclos**. El testbench cuenta los ciclos y aborta con `$fatal` si se superan **200 ciclos**. Al terminar comprueba el estado final y aplica reset para verificar que el PC vuelve a `0x00000000`.

**Estado final esperado:** x0 = 0; x1 = 13, x2 = 7, x3 = 20, x4 = 6, x5 = 5, x6 = 15, x7 = 6, x8 = 3, x9 = 3, x10 = 8; x11 = 11, x12 = 12, x13 = 13, x14 = −1, x15 = 1, x16 = 16, x17 = 17, x18 = 148, x19 = 19, x20 = 20, x21 = 0, x22 = 3, x23 = 23, x24 = 23, x25 = `0x80000000`, x26 = 0, x27 = 27, x31 = 0; `mem[0]` = 6, `mem[1]` = 3, `mem[2]` = 23.

## Convenciones

1. No se eliminaron los encabezados de los archivos proporcionados.
2. Cada archivo indica grupo, autor y fecha de primera versión.
3. Las modificaciones importantes se registran en el historial de cada archivo, sin borrar entradas anteriores.
4. Se mantienen los nombres de módulos y puertos proporcionados en el previamente. 
5. Los testbenches verifican los casos requeridos por la especificación e incluyen casos adicionales.

## Estado de los módulos

| Módulo | Archivo | Testbench | Regresión | Nuevas | Total | Estado |
|---|---|---|:-:|:-:|:-:|---|
| ALU | `alu.sv` | `alu_tb.sv` | 8 | 0 | 8 | PASS |
| Register File | `register_file.sv` | `register_file_tb.sv` | 4 | 0 | 4 | PASS |
| Immediate Generator | `imm_gen.sv` | `imm_gen_tb.sv` | 8 | 8 | 16 | PASS |
| MUX 2:1 | `mux.sv` | `mux_tb.sv` | 6 | 0 | 6 | PASS |
| Program Counter | `program_counter.sv` | `program_counter_tb.sv` | 6 | 0 | 6 | PASS |
| Instruction Memory | `instruction_memory.sv` | `instruction_memory_tb.sv` | 6 | 0 | 6 | PASS |
| Data Memory | `data_memory.sv` | `data_memory_tb.sv` | 8 | 0 | 8 | PASS |
| Control Unit | `control_unit.sv` | `control_unit_tb.sv` | 10 | 7 | 17 | PASS |
| Branch Unit | `branch_unit.sv` | `branch_unit_tb.sv` | 0 | 18 | 18 | PASS |
| MUX 3:1 | `mux3to1.sv` | `mux3to1_tb.sv` | 0 | 12 | 12 | PASS |
| Processor | `processor.sv` | `processor_tb.sv` | 26 | 209 | 235 | PASS |
| **Total** | | | **82** | **254** | **336** | **336 PASS / 0 FAIL** |

## Evidencia de verificación

La verificación se organizó en tres niveles:

1. **Pruebas unitarias:** un testbench por módulo.
2. **Pruebas de integración:** `processor_tb.sv` carga instrucciones codificadas de 32 bits, aplica reset, ejecuta el programa ciclo a ciclo y compara el PC, los registros y la memoria de datos con los valores esperados.
3. **Pruebas de regresión:** los casos de los Capítulos 1 y 2 se conservaron y se ejecutan sobre la versión final del código.

La matriz de pruebas completa está en el Anexo A del informe técnico final (`docs/`), separada en pruebas nuevas (Capítulo 3) y de regresión (Capítulos 1 y 2). Cada caso incluye:

- Identificador del test y testbench utilizado.
- Instrucción o secuencia y condición inicial.
- Condición de salto y PC esperado.
- Resultado esperado en registros y/o memoria.
- Resultado obtenido.
- Estado PASS/FAIL.

Las capturas de consola de cada simulación están en `testbench/Imagenes de Pruebas/<Módulo>/`.

## Cambios por observaciones del profesor

| Archivo / documento | Cambio | Fecha | Responsable |
|---|---|---|---|
| `mux.sv` | Puertos `A`, `B` y `Y` declarados como `[WIDTH-1:0]` para que `WIDTH` tenga efecto real (obs. Cap. 1) | 06/11/2026 | Julián Murillo |
| `alu.sv`, `register_file.sv`, `imm_gen.sv` | Encabezados completados; sin cambio funcional (obs. Cap. 1) | 20/10 – 18/11/2026 | Julián Murillo, Pablo Cabrera |
| `processor.sv` | Eliminación de `INIT_FILE` en la instancia de `imem` (fallaba en EDA Playground); el programa se carga desde el testbench | 15/11/2026 | Pablo Cabrera |
| `imm_gen.sv` | Formatos B (`ImmSrc = 10`) y J (`ImmSrc = 11`) | 23/11/2026 | Julián Murillo |
| `control_unit.sv` | Opcodes B y J, salidas `Branch` y `Jump`, `ResultSrc` de 2 bits | 23/11/2026 | Julián Murillo |
| `control_unit.sv` | Corrección de `ResultSrc` de `lw` (`01`) y del valor de `OP_BTYPE` (`1100011`) | 24/11/2026 | Pablo Cabrera |
| `processor.sv` | Lógica del siguiente PC, instancia de `branch_unit` y ruta `PC + 4 → rd` con `mux3to1` | 24/11/2026 | Pablo Cabrera |
| `processor_tb.sv` | x0 con escritura explícita e instrucciones no soportadas a nivel del procesador (obs. Cap. 2) | 30/11/2026 | Iván Arce |
| README | Nombres de archivo iguales a los entregados, instrucciones de simulación y programas utilizados (obs. Cap. 2) | 01/12/2026 | Pablo Cabrera |

## Limitaciones conocidas

- Las memorias tienen 256 bytes y no detectan direcciones fuera de rango ni desalineadas.
- Las escrituras en el banco de registros y en la memoria de datos no se inhiben explícitamente mientras `reset` está activo.
- El conjunto de instrucciones se limita a las once requeridas; no se implementan `jalr`, `bne`, `bltu` ni `bgeu`.