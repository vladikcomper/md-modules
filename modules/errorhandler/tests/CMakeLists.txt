set(out ${SM_MODULES_BUILD_DIR}/errorhandler/tests)
set(tdir ${CMAKE_CURRENT_SOURCE_DIR})
set(deps
	${SM_MODULES_BUILD_DIR}/mdshell/headless/MDShell.asm
	${SM_MODULES_BUILD_DIR}/mdshell/asm68k/MDShell.asm
	${SM_MODULES_BUILD_DIR}/mdshell/as/MDShell.asm
	${SM_MODULES_BUILD_DIR}/errorhandler/asm68k-debug/Debugger.asm
	${SM_MODULES_BUILD_DIR}/errorhandler/asm68k-debug/ErrorHandler.asm
	${SM_MODULES_BUILD_DIR}/errorhandler/as/Debugger.asm
	${SM_MODULES_BUILD_DIR}/errorhandler/as/ErrorHandler.asm
	${SM_MODULES_BUILD_DIR}/errorhandler/asm68k-linkable/Debugger.obj
)

set(asm68k_dual ${SM_ASM68K_FLAGS} /e __ASM68K__=1)
set(as_dual    ${SM_AS_FLAGS} -U -D __ASM68K__=0)
set(asm68k_debug ${SM_ASM68K_FLAGS} /e __DEBUG__)

# addressing-modes
add_asm68k(NAME addressing-modes-asm68k SRC addressing-modes.asm OUT ${out} WORKDIR ${tdir} FLAGS ${asm68k_dual} DEPS ${deps})
add_convsym(INPUT ${out}/addressing-modes-asm68k.sym BASE ${out}/addressing-modes-asm68k.bin OUTPUT ${out}/addressing-modes-asm68k.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS})
add_as(NAME addressing-modes-as SRC addressing-modes.asm OUT ${out} WORKDIR ${tdir} FLAGS ${as_dual} DEPS ${deps})
add_convsym(INPUT ${out}/addressing-modes-as.lst BASE ${out}/addressing-modes-as.bin OUTPUT ${out}/addressing-modes-as.gen ARGS ${SM_CONVSYM_AS_FLAGS})
add_rom_test(NAME errorhandler/addressing-modes OUTPUTS ${out}/addressing-modes-asm68k.gen ${out}/addressing-modes-as.gen)

# assertions
add_asm68k(NAME assertions-asm68k SRC assertions.asm OUT ${out} WORKDIR ${tdir} FLAGS ${asm68k_dual} DEPS ${deps})
add_convsym(INPUT ${out}/assertions-asm68k.sym BASE ${out}/assertions-asm68k.bin OUTPUT ${out}/assertions-asm68k.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS})
add_as(NAME assertions-as SRC assertions.asm OUT ${out} WORKDIR ${tdir} FLAGS ${as_dual} DEPS ${deps})
add_convsym(INPUT ${out}/assertions-as.lst BASE ${out}/assertions-as.bin OUTPUT ${out}/assertions-as.gen ARGS ${SM_CONVSYM_AS_FLAGS})
add_rom_test(NAME errorhandler/assertions OUTPUTS ${out}/assertions-asm68k.gen ${out}/assertions-as.gen)

# console-run
add_asm68k(NAME console-run SRC console-run.asm OUT ${out} WORKDIR ${tdir} FLAGS ${asm68k_debug} DEPS ${deps})
add_convsym(INPUT ${out}/console-run.sym BASE ${out}/console-run.bin OUTPUT ${out}/console-run.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS})
add_rom_test(NAME errorhandler/console-run OUTPUTS ${out}/console-run.gen)

# console-utils
add_asm68k(NAME console-utils-asm68k SRC console-utils.asm OUT ${out} WORKDIR ${tdir} FLAGS ${asm68k_dual} DEPS ${deps})
add_convsym(INPUT ${out}/console-utils-asm68k.sym BASE ${out}/console-utils-asm68k.bin OUTPUT ${out}/console-utils-asm68k.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS})
add_as(NAME console-utils-as SRC console-utils.asm OUT ${out} WORKDIR ${tdir} FLAGS ${as_dual} DEPS ${deps})
add_convsym(INPUT ${out}/console-utils-as.lst BASE ${out}/console-utils-as.bin OUTPUT ${out}/console-utils-as.gen ARGS ${SM_CONVSYM_AS_FLAGS})
add_rom_test(NAME errorhandler/console-utils OUTPUTS ${out}/console-utils-asm68k.gen ${out}/console-utils-as.gen)

# flow-test
add_asm68k(NAME flow-test-asm68k SRC flow-test.asm OUT ${out} WORKDIR ${tdir} FLAGS ${asm68k_dual} DEPS ${deps})
add_convsym(INPUT ${out}/flow-test-asm68k.sym BASE ${out}/flow-test-asm68k.bin OUTPUT ${out}/flow-test-asm68k.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS})
add_as(NAME flow-test-as SRC flow-test.asm OUT ${out} WORKDIR ${tdir} FLAGS ${as_dual} DEPS ${deps})
add_convsym(INPUT ${out}/flow-test-as.lst BASE ${out}/flow-test-as.bin OUTPUT ${out}/flow-test-as.gen ARGS ${SM_CONVSYM_AS_FLAGS})
add_rom_test(NAME errorhandler/flow-test OUTPUTS ${out}/flow-test-asm68k.gen ${out}/flow-test-as.gen)

# linkable
add_asm68k(NAME linkable SRC linkable.asm OUT ${out} WORKDIR ${tdir} LINKABLE FLAGS ${asm68k_debug} DEPS ${deps})
add_psylink(NAME linkable OUT ${out} WORKDIR ${tdir} SOURCES ${out}/linkable.obj ${SM_MODULES_BUILD_DIR}/errorhandler/asm68k-linkable/Debugger.obj)
add_convsym(INPUT ${out}/linkable.linked.sym BASE ${out}/linkable.bin OUTPUT ${out}/linkable.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS})
add_rom_test(NAME errorhandler/linkable OUTPUTS ${out}/linkable.gen)

# raise-error
add_asm68k(NAME raise-error SRC raise-error.asm OUT ${out} WORKDIR ${tdir} FLAGS ${asm68k_debug} DEPS ${deps})
add_convsym(INPUT ${out}/raise-error.sym BASE ${out}/raise-error.bin OUTPUT ${out}/raise-error.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS})
add_rom_test(NAME errorhandler/raise-error OUTPUTS ${out}/raise-error.gen)

# asm68k-dot-compat
add_asm68k(NAME asm68k-dot-compat SRC asm68k-dot-compat.asm OUT ${out} WORKDIR ${tdir} LINKABLE FLAGS ${SM_ASM68K_FLAGS} /o v+ /e __DEBUG__ DEPS ${deps})
add_psylink(NAME asm68k-dot-compat OUT ${out} WORKDIR ${tdir} SOURCES ${out}/asm68k-dot-compat.obj ${SM_MODULES_BUILD_DIR}/errorhandler/asm68k-linkable/Debugger.obj)
add_convsym(INPUT ${out}/asm68k-dot-compat.linked.sym BASE ${out}/asm68k-dot-compat.bin OUTPUT ${out}/asm68k-dot-compat.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS} -inopt "/localSign=.")
add_rom_test(NAME errorhandler/asm68k-dot-compat OUTPUTS ${out}/asm68k-dot-compat.gen)

# shadow-macros
add_asm68k(NAME shadow-macros-asm68k SRC shadow-macros.asm OUT ${out} WORKDIR ${tdir} FLAGS ${asm68k_dual} DEPS ${deps})
add_convsym(INPUT ${out}/shadow-macros-asm68k.sym BASE ${out}/shadow-macros-asm68k.bin OUTPUT ${out}/shadow-macros-asm68k.gen ARGS ${SM_CONVSYM_ASM68K_FLAGS})
add_as(NAME shadow-macros-as SRC shadow-macros.asm OUT ${out} WORKDIR ${tdir} FLAGS ${as_dual} DEPS ${deps})
add_convsym(INPUT ${out}/shadow-macros-as.lst BASE ${out}/shadow-macros-as.bin OUTPUT ${out}/shadow-macros-as.gen ARGS ${SM_CONVSYM_AS_FLAGS})
add_rom_test(NAME errorhandler/shadow-macros OUTPUTS ${out}/shadow-macros-asm68k.gen ${out}/shadow-macros-as.gen)
