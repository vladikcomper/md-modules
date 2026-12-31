
set(out ${SM_MODULES_BUILD_DIR}/mdshell)
set(core ${SM_MODULES_BUILD_DIR}/mdshell-core)
set(mod ${CMAKE_CURRENT_SOURCE_DIR})

file(GLOB srcs CONFIGURE_DEPENDS ${mod}/*.asm ${mod}/../errorhandler/*.asm)

add_cbundle_step(MODULE_DIR ${mod} INPUT MDShell.asm OUTPUT ${out}/asm68k/MDShell.asm
	DEFS MD-SHELL BUNDLE-ASM68K ASM68K-DOT-COMPAT
	DEPS ${srcs} ${core}/MDShell.Globals.asm ${core}/MDShell.Blob.asm)

add_cbundle_step(MODULE_DIR ${mod} INPUT MDShell.asm OUTPUT ${out}/asm68k-linkable/MDShell.asm
	DEFS MD-SHELL BUNDLE-ASM68K ASM68K-DOT-COMPAT LINKABLE LINKABLE-WITH-DATA-SECTION
	OBJ_IN ${core}/MDShell.obj OBJ_OUT ${out}/asm68k-linkable/MDShell.obj
	DEPS ${srcs} ${core}/MDShell.Refs.asm ${core}/MDShell.obj)

add_cbundle_step(MODULE_DIR ${mod} INPUT MDShell.asm OUTPUT ${out}/as/MDShell.asm
	DEFS MD-SHELL BUNDLE-AS
	DEPS ${srcs} ${core}/MDShell.Globals.asm ${core}/MDShell.Blob.asm)

add_cbundle_step(MODULE_DIR ${mod} INPUT MDShell.Headless.asm OUTPUT ${out}/headless/MDShell.asm
	DEFS MD-SHELL HEADLESS
	DEPS ${srcs} ${core}/MDShell.Headless.Blob.asm)

add_custom_target(mdshell ALL DEPENDS
	${out}/asm68k/MDShell.asm
	${out}/asm68k-linkable/MDShell.asm ${out}/asm68k-linkable/MDShell.obj
	${out}/as/MDShell.asm
	${out}/headless/MDShell.asm)
