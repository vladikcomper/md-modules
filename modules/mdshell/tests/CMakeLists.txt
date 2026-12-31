# mdshell tests: driven by the ";@" directive headers in the .asm sources.
set(out ${SM_MODULES_BUILD_DIR}/mdshell/tests)
set(deps
	${SM_MODULES_BUILD_DIR}/mdshell/asm68k/MDShell.asm
	${SM_MODULES_BUILD_DIR}/mdshell/as/MDShell.asm
	${SM_MODULES_BUILD_DIR}/mdshell/asm68k-linkable/MDShell.obj
)

foreach(t IN ITEMS hello-world raise-error linkable flow-test)
	add_directive_test(NAME ${t} MODULE mdshell SRC ${t}.asm OUT ${out} TESTS ${CMAKE_CURRENT_SOURCE_DIR}
		DEPS ${deps})
endforeach()
