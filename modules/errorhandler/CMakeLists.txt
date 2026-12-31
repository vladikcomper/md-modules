set(out ${SM_MODULES_BUILD_DIR}/errorhandler)
set(core ${SM_MODULES_BUILD_DIR}/errorhandler-core)
set(mod ${CMAKE_CURRENT_SOURCE_DIR})

file(GLOB srcs CONFIGURE_DEPENDS ${mod}/*.asm)

set(variants asm68k asm68k-debug asm68k-extsym axm68k axm68k-extsym as as-extsym)
set(defs_asm68k        BUNDLE-ASM68K ASM68K-DOT-COMPAT)
set(defs_asm68k-debug  ${defs_asm68k} DEBUG)
set(defs_asm68k-extsym ${defs_asm68k} EXTSYM)
set(defs_axm68k        BUNDLE-AXM68K ASM68K-DOT-COMPAT)
set(defs_axm68k-extsym ${defs_axm68k} EXTSYM)
set(defs_as            BUNDLE-AS)
set(defs_as-extsym     ${defs_as} EXTSYM)
set(core_asm68k        ErrorHandler.Blob.asm ErrorHandler.Globals.asm)
set(core_asm68k-debug  ErrorHandler.Debug.Blob.asm ErrorHandler.Debug.Globals.asm)
set(core_asm68k-extsym ErrorHandler.ExtSymbols.Blob.asm ErrorHandler.ExtSymbols.Globals.asm)
set(core_axm68k        ${core_asm68k})
set(core_axm68k-extsym ${core_asm68k-extsym})
set(core_as            ${core_asm68k})
set(core_as-extsym     ${core_asm68k-extsym})

set(asm_outputs "")
foreach(v IN LISTS variants)
	set(coreabs "")
	foreach(c ${core_${v}})
		list(APPEND coreabs ${core}/${c})
	endforeach()
	foreach(f Debugger.asm ErrorHandler.asm)
		add_cbundle_step(MODULE_DIR ${mod} INPUT ${f} OUTPUT ${out}/${v}/${f}
			DEFS ${defs_${v}}
			DEPS ${srcs} ${coreabs})
		list(APPEND asm_outputs ${out}/${v}/${f})
	endforeach()
endforeach()

# asm68k-linkable: Debugger bundle + core linkable obj copy
add_cbundle_step(MODULE_DIR ${mod} INPUT Debugger.asm OUTPUT ${out}/asm68k-linkable/Debugger.asm
	DEFS ${defs_asm68k} LINKABLE LINKABLE-WITH-DATA-SECTION
	OBJ_IN ${core}/ErrorHandler.Linkable.obj OBJ_OUT ${out}/asm68k-linkable/Debugger.obj
	DEPS ${srcs} ${core}/ErrorHandler.Linkable.obj ${core}/ErrorHandler.Linkable.Refs.asm)

# gas: GAS-flavoured single-file output (note: -def-less, .s extension)
add_cbundle_step(MODULE_DIR ${mod} INPUT ErrorHandler-GAS.asm OUTPUT ${out}/gas/ErrorHandler.s
	DEPS ${srcs} ${core}/ErrorHandler.GAS.Blob.asm ${core}/ErrorHandler.GAS.Globals.asm ${core}/ErrorHandler.GAS.Refs.asm)

add_custom_target(errorhandler ALL DEPENDS
	${asm_outputs}
	${out}/asm68k-linkable/Debugger.asm ${out}/asm68k-linkable/Debugger.obj
	${out}/gas/ErrorHandler.s)
