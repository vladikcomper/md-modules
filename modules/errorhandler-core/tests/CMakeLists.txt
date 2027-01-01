set(out ${SM_MODULES_BUILD_DIR}/errorhandler-core/tests)
set(tdir ${CMAKE_CURRENT_SOURCE_DIR})

# FormatString
add_asm68k(NAME FormatString SRC FormatString.asm OUT ${out} WORKDIR ${tdir} FLAGS ${SM_ASM68K_FLAGS} /o v+ DEPS ${tdir}/FormatString_DummySymbols.log)
add_convsym(INPUT ${tdir}/FormatString_DummySymbols.log BASE ${out}/FormatString.bin OUTPUT ${out}/FormatString.dummy.gen ARGS -a -range 0 FFFFFF -input log -output deb2)
add_convsym(INPUT ${out}/FormatString.sym BASE ${out}/FormatString.dummy.gen OUTPUT ${out}/FormatString.gen ARGS -a -ref 200)
add_rom_test(NAME errorhandler-core/formatstring OUTPUTS ${out}/FormatString.gen)

# FullException / GuessCaller include "..\Main.asm", whose nested includes
# assume the module/ folder layout. Stage a tests dir with that layout.
get_filename_component(module_dir ${tdir}/.. ABSOLUTE)
get_filename_component(modules_dir ${tdir}/../.. ABSOLUTE)
set(stage ${CMAKE_CURRENT_BINARY_DIR}/stage)
file(MAKE_DIRECTORY ${stage}/tests)
file(CREATE_LINK ${module_dir}/Main.asm ${stage}/Main.asm SYMBOLIC)
file(CREATE_LINK ${module_dir} ${stage}/errorhandler-core SYMBOLIC)
file(CREATE_LINK ${modules_dir}/core ${stage}/core SYMBOLIC)
file(CREATE_LINK ${tdir}/FullException.asm ${stage}/tests/FullException.asm SYMBOLIC)
file(CREATE_LINK ${tdir}/GuessCaller.asm ${stage}/tests/GuessCaller.asm SYMBOLIC)
file(CREATE_LINK ${CMAKE_BINARY_DIR} ${CMAKE_CURRENT_BINARY_DIR}/../build SYMBOLIC)

# FullException
add_asm68k(NAME FullException SRC FullException.asm OUT ${out} WORKDIR ${stage}/tests FLAGS ${SM_ASM68K_FLAGS} /o v+)
add_convsym(INPUT ${out}/FullException.sym BASE ${out}/FullException.bin OUTPUT ${out}/FullException.gen ARGS -a)
add_rom_test(NAME errorhandler-core/fullexception OUTPUTS ${out}/FullException.gen)

# GuessCaller
add_asm68k(NAME GuessCaller SRC GuessCaller.asm OUT ${out} WORKDIR ${stage}/tests FLAGS ${SM_ASM68K_FLAGS} /o v+)
add_convsym(INPUT ${out}/GuessCaller.sym BASE ${out}/GuessCaller.bin OUTPUT ${out}/GuessCaller.gen ARGS -a -ref 200)
add_rom_test(NAME errorhandler-core/guesscaller OUTPUTS ${out}/GuessCaller.gen)
