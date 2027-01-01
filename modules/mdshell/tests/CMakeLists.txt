set(out ${SM_MODULES_BUILD_DIR}/mdshell/tests)
set(tdir ${CMAKE_CURRENT_SOURCE_DIR})
set(deps
	${SM_MODULES_BUILD_DIR}/mdshell/asm68k/MDShell.asm
	${SM_MODULES_BUILD_DIR}/mdshell/as/MDShell.asm
	${SM_MODULES_BUILD_DIR}/mdshell/asm68k-linkable/MDShell.obj
)

# hello-world
add_asm68k(NAME hello-world SRC hello-world.asm OUT ${out} WORKDIR ${tdir} FLAGS ${SM_ASM68K_FLAGS} DEPS ${deps})
add_convsym(INPUT ${out}/hello-world.sym BASE ${out}/hello-world.bin OUTPUT ${out}/hello-world.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS})
add_rom_test(NAME mdshell/hello-world OUTPUTS ${out}/hello-world.gen)

# raise-error
add_asm68k(NAME raise-error SRC raise-error.asm OUT ${out} WORKDIR ${tdir} FLAGS ${SM_ASM68K_FLAGS} DEPS ${deps})
add_convsym(INPUT ${out}/raise-error.sym BASE ${out}/raise-error.bin OUTPUT ${out}/raise-error.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS})
add_rom_test(NAME mdshell/raise-error OUTPUTS ${out}/raise-error.gen)

# linkable
add_asm68k(NAME linkable SRC linkable.asm OUT ${out} WORKDIR ${tdir} LINKABLE FLAGS ${SM_ASM68K_FLAGS} DEPS ${deps})
add_psylink(NAME linkable OUT ${out} WORKDIR ${tdir} SOURCES ${SM_MODULES_BUILD_DIR}/mdshell/asm68k-linkable/MDShell.obj ${out}/linkable.obj)
add_convsym(INPUT ${out}/linkable.linked.sym BASE ${out}/linkable.bin OUTPUT ${out}/linkable.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS})
add_rom_test(NAME mdshell/linkable OUTPUTS ${out}/linkable.gen)

# flow-test
add_asm68k(NAME flow-test-asm68k SRC flow-test.asm OUT ${out} WORKDIR ${tdir} FLAGS ${SM_ASM68K_FLAGS} /o l+ /e __ASM68K__=1 DEPS ${deps})
add_convsym(INPUT ${out}/flow-test-asm68k.sym BASE ${out}/flow-test-asm68k.bin OUTPUT ${out}/flow-test-asm68k.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS})
add_as(NAME flow-test-as SRC flow-test.asm OUT ${out} WORKDIR ${tdir} FLAGS ${SM_AS_FLAGS} -D __ASM68K__=0 DEPS ${deps})
add_convsym(INPUT ${out}/flow-test-as.lst BASE ${out}/flow-test-as.bin OUTPUT ${out}/flow-test-as.gen ARGS ${SM_CONVSYM_AS_FLAGS})
add_rom_test(NAME mdshell/flow-test OUTPUTS ${out}/flow-test-asm68k.gen ${out}/flow-test-as.gen)
