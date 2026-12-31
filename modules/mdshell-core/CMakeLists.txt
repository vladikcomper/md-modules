# mdshell-core — asm68k -> convsym -> blobtoasm chains (port of the module's
# Makefile; outputs land in the same ../../build/modules/mdshell-core).

set(out ${SM_MODULES_BUILD_DIR}/mdshell-core)
set(mod ${CMAKE_CURRENT_SOURCE_DIR})

file(GLOB srcs CONFIGURE_DEPENDS
	${mod}/*.asm
	${mod}/../errorhandler-core/*.asm
	${mod}/../core/*.asm)

# --- release: raw binary + global symbol table + injectable blob -----------

add_asm68k_build(MODULE_DIR ${mod} OUTPUT_DIR ${out} SRC MDShell.asm NAME MDShell
	DEPENDS ${srcs})

add_convsym_step(OUTPUT ${out}/MDShell.Globals.asm INPUT ${out}/MDShell.sym
	ARGS -output asm -inopt "/processLocals-" -filter "MDDBG__.+")

add_convsym_step(OUTPUT ${out}/MDShell.SymbolTable.log INPUT ${out}/MDShell.sym
	ARGS -output asm -outopt "%s: %X")

add_blobtoasm_step(OUTPUT ${out}/MDShell.Blob.asm INPUT ${out}/MDShell.bin
	ARGS -t ${out}/MDShell.SymbolTable.log -m ${mod}/inject-tables/MDShell.txt
	EXTRA_DEPS ${out}/MDShell.SymbolTable.log ${mod}/inject-tables/MDShell.txt)

# --- ASM68K-linkable object (note: .sym/.lst get their own basenames) ------

add_asm68k_build(MODULE_DIR ${mod} OUTPUT_DIR ${out} SRC MDShell.asm
	NAME MDShell SYM_NAME MDShell.Linkable LST_NAME MDShell.Linkable LINKABLE
	DEFINES __LINKABLE__
	DEPENDS ${srcs})

add_convsym_step(OUTPUT ${out}/MDShell.Refs.asm INPUT ${out}/MDShell.Linkable.sym
	ARGS -output asm -outopt "	xref	%s" -inopt "/processLocals-" -filter "MDDBG_.+")

# --- headless variant --------------------------------------------------------

add_asm68k_build(MODULE_DIR ${mod} OUTPUT_DIR ${out} SRC MDShell.asm
	NAME MDShell.Headless DEFINES __HEADLESS__
	DEPENDS ${srcs})

add_convsym_step(OUTPUT ${out}/MDShell.Headless.SymbolTable.log INPUT ${out}/MDShell.Headless.sym
	ARGS -output asm -outopt "%s: %X")

add_blobtoasm_step(OUTPUT ${out}/MDShell.Headless.Blob.asm INPUT ${out}/MDShell.Headless.bin
	ARGS -t ${out}/MDShell.Headless.SymbolTable.log -m ${mod}/inject-tables/MDShell.Headless.txt
	EXTRA_DEPS ${out}/MDShell.Headless.SymbolTable.log ${mod}/inject-tables/MDShell.Headless.txt)

add_custom_target(mdshell-core ALL DEPENDS
	${out}/MDShell.Blob.asm ${out}/MDShell.Globals.asm
	${out}/MDShell.obj ${out}/MDShell.Refs.asm
	${out}/MDShell.Headless.Blob.asm)
