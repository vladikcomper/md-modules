
set(out ${SM_MODULES_BUILD_DIR}/errorhandler-core)
set(mod ${CMAKE_CURRENT_SOURCE_DIR})

file(GLOB srcs CONFIGURE_DEPENDS
	${mod}/*.asm
	${mod}/../core/*.asm)

set(inject ${mod}/inject-tables)

# --- release -----------------------------------------------------------------

add_asm68k_build(MODULE_DIR ${mod} OUTPUT_DIR ${out} SRC Main.asm NAME ErrorHandler
	DEPENDS ${srcs})
add_convsym_step(OUTPUT ${out}/ErrorHandler.Globals.asm INPUT ${out}/ErrorHandler.sym
	ARGS -output asm -outopt "%s: equ ErrorHandler+$%X" -inopt "/processLocals-" -filter "MDDBG_.+")
add_convsym_step(OUTPUT ${out}/ErrorHandler.SymbolTable.log INPUT ${out}/ErrorHandler.sym
	ARGS -output asm -inopt "/processLocals-" -outopt "%s: %X")
add_blobtoasm_step(OUTPUT ${out}/ErrorHandler.Blob.asm INPUT ${out}/ErrorHandler.bin
	ARGS -m ${inject}/ErrorHandler.Blob.txt -t ${out}/ErrorHandler.SymbolTable.log
	EXTRA_DEPS ${out}/ErrorHandler.SymbolTable.log ${inject}/ErrorHandler.Blob.txt)

# --- debug -------------------------------------------------------------------

add_asm68k_build(MODULE_DIR ${mod} OUTPUT_DIR ${out} SRC Main.asm NAME ErrorHandler.Debug
	DEFINES __DEBUG__
	DEPENDS ${srcs})
add_convsym_step(OUTPUT ${out}/ErrorHandler.Debug.Globals.asm INPUT ${out}/ErrorHandler.Debug.sym
	ARGS -output asm -outopt "%s: equ ErrorHandler+$%X" -inopt "/processLocals-" -filter "MDDBG_.+")
add_convsym_step(OUTPUT ${out}/ErrorHandler.Debug.SymbolTable.log INPUT ${out}/ErrorHandler.Debug.sym
	ARGS -output asm -inopt "/processLocals-" -outopt "%s: %X")
add_blobtoasm_step(OUTPUT ${out}/ErrorHandler.Debug.Blob.asm INPUT ${out}/ErrorHandler.Debug.bin
	ARGS -m ${inject}/ErrorHandler.Blob.txt -t ${out}/ErrorHandler.Debug.SymbolTable.log
	EXTRA_DEPS ${out}/ErrorHandler.Debug.SymbolTable.log ${inject}/ErrorHandler.Blob.txt)

# --- extsym ------------------------------------------------------------------

add_asm68k_build(MODULE_DIR ${mod} OUTPUT_DIR ${out} SRC Main.asm NAME ErrorHandler.ExtSymbols
	DEFINES __EXTSYM__ SymbolData_Ptr=512
	DEPENDS ${srcs})
add_convsym_step(OUTPUT ${out}/ErrorHandler.ExtSymbols.Globals.asm INPUT ${out}/ErrorHandler.ExtSymbols.sym
	ARGS -output asm -outopt "%s: equ ErrorHandler+$%X" -inopt "/processLocals-" -filter "MDDBG_.+")
add_convsym_step(OUTPUT ${out}/ErrorHandler.ExtSymbols.SymbolTable.log INPUT ${out}/ErrorHandler.ExtSymbols.sym
	ARGS -output asm -inopt "/processLocals-" -outopt "%s: %X")
add_blobtoasm_step(OUTPUT ${out}/ErrorHandler.ExtSymbols.Blob.asm INPUT ${out}/ErrorHandler.ExtSymbols.bin
	ARGS -m ${inject}/ErrorHandler.ExtSymbols.Blob.txt -t ${out}/ErrorHandler.ExtSymbols.SymbolTable.log
	EXTRA_DEPS ${out}/ErrorHandler.ExtSymbols.SymbolTable.log ${inject}/ErrorHandler.ExtSymbols.Blob.txt)

# --- gas ----------------------------------------------------------------------

add_asm68k_build(MODULE_DIR ${mod} OUTPUT_DIR ${out} SRC Main.asm NAME ErrorHandler.GAS
	DEFINES __EXTSYM__ SymbolData_Ptr=512 __EH_DEFAULT_CONFIG__=6 __HEADLESS__
	DEPENDS ${srcs})
add_convsym_step(OUTPUT ${out}/ErrorHandler.GAS.Globals.asm INPUT ${out}/ErrorHandler.GAS.sym
	ARGS -output asm -outopt "	.equ %s, __ErrorHandler+%d" -inopt "/processLocals-" -filter "MDDBG_.+")
add_convsym_step(OUTPUT ${out}/ErrorHandler.GAS.Refs.asm INPUT ${out}/ErrorHandler.GAS.sym
	ARGS -output asm -outopt "	.globl %s" -inopt "/processLocals-" -filter "MDDBG_.+")
add_convsym_step(OUTPUT ${out}/ErrorHandler.GAS.SymbolTable.log INPUT ${out}/ErrorHandler.GAS.sym
	ARGS -output asm -inopt "/processLocals-" -outopt "%s: %X")
add_blobtoasm_step(OUTPUT ${out}/ErrorHandler.GAS.Blob.asm INPUT ${out}/ErrorHandler.GAS.bin
	ARGS -x -m ${inject}/ErrorHandler.GAS.Blob.txt -t ${out}/ErrorHandler.GAS.SymbolTable.log
	EXTRA_DEPS ${out}/ErrorHandler.GAS.SymbolTable.log ${inject}/ErrorHandler.GAS.Blob.txt)

# --- release-linkable (ASM68K object + xref table) ---------------------------

add_asm68k_build(MODULE_DIR ${mod} OUTPUT_DIR ${out} SRC Main.asm NAME ErrorHandler.Linkable
	LINKABLE DEFINES __LINKABLE__
	DEPENDS ${srcs})
add_convsym_step(OUTPUT ${out}/ErrorHandler.Linkable.Refs.asm INPUT ${out}/ErrorHandler.Linkable.sym
	ARGS -output asm -outopt "	xref	%s" -inopt "/processLocals-" -filter "MDDBG_.+")

add_custom_target(errorhandler-core ALL DEPENDS
	${out}/ErrorHandler.Blob.asm ${out}/ErrorHandler.Globals.asm
	${out}/ErrorHandler.Linkable.obj ${out}/ErrorHandler.Linkable.Refs.asm
	${out}/ErrorHandler.GAS.Blob.asm ${out}/ErrorHandler.GAS.Globals.asm
	${out}/ErrorHandler.GAS.Refs.asm
	${out}/ErrorHandler.Debug.Blob.asm ${out}/ErrorHandler.Debug.Globals.asm
	${out}/ErrorHandler.ExtSymbols.Blob.asm ${out}/ErrorHandler.ExtSymbols.Globals.asm)
