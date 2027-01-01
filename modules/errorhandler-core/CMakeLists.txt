
set(out ${SM_MODULES_BUILD_DIR}/errorhandler-core)
set(mod ${CMAKE_CURRENT_SOURCE_DIR})

file(GLOB srcs CONFIGURE_DEPENDS
	${mod}/*.asm
	${mod}/../core/*.asm)

set(inject ${mod}/inject-tables)

# --- release -----------------------------------------------------------------

add_asm68k(NAME ErrorHandler SRC Main.asm OUT ${out} WORKDIR ${mod}
	FLAGS ${SM_ASM68K_FLAGS} DEPS ${srcs})
add_convsym(INPUT ${out}/ErrorHandler.sym OUTPUT ${out}/ErrorHandler.Globals.asm
	ARGS -output asm -outopt "%s: equ ErrorHandler+$%X" -inopt "/processLocals-" -filter "MDDBG_.+")
add_convsym(INPUT ${out}/ErrorHandler.sym OUTPUT ${out}/ErrorHandler.SymbolTable.log
	ARGS -output asm -inopt "/processLocals-" -outopt "%s: %X")
add_blobtoasm(OUTPUT ${out}/ErrorHandler.Blob.asm INPUT ${out}/ErrorHandler.bin
	ARGS -m ${inject}/ErrorHandler.Blob.txt -t ${out}/ErrorHandler.SymbolTable.log
	EXTRA_DEPS ${out}/ErrorHandler.SymbolTable.log ${inject}/ErrorHandler.Blob.txt)

# --- debug -------------------------------------------------------------------

add_asm68k(NAME ErrorHandler.Debug SRC Main.asm OUT ${out} WORKDIR ${mod}
	FLAGS ${SM_ASM68K_FLAGS} /e __DEBUG__ DEPS ${srcs})
add_convsym(INPUT ${out}/ErrorHandler.Debug.sym OUTPUT ${out}/ErrorHandler.Debug.Globals.asm
	ARGS -output asm -outopt "%s: equ ErrorHandler+$%X" -inopt "/processLocals-" -filter "MDDBG_.+")
add_convsym(INPUT ${out}/ErrorHandler.Debug.sym OUTPUT ${out}/ErrorHandler.Debug.SymbolTable.log
	ARGS -output asm -inopt "/processLocals-" -outopt "%s: %X")
add_blobtoasm(OUTPUT ${out}/ErrorHandler.Debug.Blob.asm INPUT ${out}/ErrorHandler.Debug.bin
	ARGS -m ${inject}/ErrorHandler.Blob.txt -t ${out}/ErrorHandler.Debug.SymbolTable.log
	EXTRA_DEPS ${out}/ErrorHandler.Debug.SymbolTable.log ${inject}/ErrorHandler.Blob.txt)

# --- extsym ------------------------------------------------------------------

add_asm68k(NAME ErrorHandler.ExtSymbols SRC Main.asm OUT ${out} WORKDIR ${mod}
	FLAGS ${SM_ASM68K_FLAGS} /e __EXTSYM__ /e SymbolData_Ptr=512 DEPS ${srcs})
add_convsym(INPUT ${out}/ErrorHandler.ExtSymbols.sym OUTPUT ${out}/ErrorHandler.ExtSymbols.Globals.asm
	ARGS -output asm -outopt "%s: equ ErrorHandler+$%X" -inopt "/processLocals-" -filter "MDDBG_.+")
add_convsym(INPUT ${out}/ErrorHandler.ExtSymbols.sym OUTPUT ${out}/ErrorHandler.ExtSymbols.SymbolTable.log
	ARGS -output asm -inopt "/processLocals-" -outopt "%s: %X")
add_blobtoasm(OUTPUT ${out}/ErrorHandler.ExtSymbols.Blob.asm INPUT ${out}/ErrorHandler.ExtSymbols.bin
	ARGS -m ${inject}/ErrorHandler.ExtSymbols.Blob.txt -t ${out}/ErrorHandler.ExtSymbols.SymbolTable.log
	EXTRA_DEPS ${out}/ErrorHandler.ExtSymbols.SymbolTable.log ${inject}/ErrorHandler.ExtSymbols.Blob.txt)

# --- gas ----------------------------------------------------------------------

add_asm68k(NAME ErrorHandler.GAS SRC Main.asm OUT ${out} WORKDIR ${mod}
	FLAGS ${SM_ASM68K_FLAGS} /e __EXTSYM__ /e SymbolData_Ptr=512 /e __EH_DEFAULT_CONFIG__=6 /e __HEADLESS__
	DEPS ${srcs})
add_convsym(INPUT ${out}/ErrorHandler.GAS.sym OUTPUT ${out}/ErrorHandler.GAS.Globals.asm
	ARGS -output asm -outopt "	.equ %s, __ErrorHandler+%d" -inopt "/processLocals-" -filter "MDDBG_.+")
add_convsym(INPUT ${out}/ErrorHandler.GAS.sym OUTPUT ${out}/ErrorHandler.GAS.Refs.asm
	ARGS -output asm -outopt "	.globl %s" -inopt "/processLocals-" -filter "MDDBG_.+")
add_convsym(INPUT ${out}/ErrorHandler.GAS.sym OUTPUT ${out}/ErrorHandler.GAS.SymbolTable.log
	ARGS -output asm -inopt "/processLocals-" -outopt "%s: %X")
add_blobtoasm(OUTPUT ${out}/ErrorHandler.GAS.Blob.asm INPUT ${out}/ErrorHandler.GAS.bin
	ARGS -x -m ${inject}/ErrorHandler.GAS.Blob.txt -t ${out}/ErrorHandler.GAS.SymbolTable.log
	EXTRA_DEPS ${out}/ErrorHandler.GAS.SymbolTable.log ${inject}/ErrorHandler.GAS.Blob.txt)

# --- release-linkable (ASM68K object + xref table) ---------------------------

add_asm68k(NAME ErrorHandler.Linkable SRC Main.asm OUT ${out} WORKDIR ${mod}
	LINKABLE LINKABLE_NO_GLOBALS FLAGS ${SM_ASM68K_FLAGS} /e __LINKABLE__ DEPS ${srcs})
add_convsym(INPUT ${out}/ErrorHandler.Linkable.sym OUTPUT ${out}/ErrorHandler.Linkable.Refs.asm
	ARGS -output asm -outopt "	xref	%s" -inopt "/processLocals-" -filter "MDDBG_.+")

add_custom_target(errorhandler-core ALL DEPENDS
	${out}/ErrorHandler.Blob.asm ${out}/ErrorHandler.Globals.asm
	${out}/ErrorHandler.Linkable.obj ${out}/ErrorHandler.Linkable.Refs.asm
	${out}/ErrorHandler.GAS.Blob.asm ${out}/ErrorHandler.GAS.Globals.asm
	${out}/ErrorHandler.GAS.Refs.asm
	${out}/ErrorHandler.Debug.Blob.asm ${out}/ErrorHandler.Debug.Globals.asm
	${out}/ErrorHandler.ExtSymbols.Blob.asm ${out}/ErrorHandler.ExtSymbols.Globals.asm)
