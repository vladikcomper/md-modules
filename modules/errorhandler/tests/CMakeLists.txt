
set(out ${SM_MODULES_BUILD_DIR}/errorhandler/tests)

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

foreach(t IN ITEMS
		assertions addressing-modes console-run console-utils
		flow-test raise-error linkable asm68k-dot-compat shadow-macros)
	add_directive_test(NAME ${t} MODULE errorhandler SRC ${t}.asm OUT ${out} TESTS ${CMAKE_CURRENT_SOURCE_DIR}
		DEPS ${deps})
endforeach()
