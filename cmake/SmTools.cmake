
if(WIN32)
	# No Wine for Windows, of course
	set(SM_WINE "")
else()
	find_program(SM_WINE NAMES wine)
	if(NOT SM_WINE)
		message(FATAL_ERROR "wine not found; needed to run the asm68k toolchain")
	endif()
endif()

set(SM_BUILD_DIR			${CMAKE_SOURCE_DIR}/build)
set(SM_MODULES_BUILD_DIR	${SM_BUILD_DIR}/modules)
set(SM_BLOBTOASM			${CMAKE_SOURCE_DIR}/utils/blobtoasm/blobtoasm.py)

set(SM_ASM68K_EXE			${CMAKE_SOURCE_DIR}/modules/exec/asm68k.exe)
set(SM_ASM68K_EXE_REL		../exec/asm68k.exe)
set(SM_ASM68K_ASFLAGS "/q;/k;/m;/o;c+,ws+,op+,os+,ow+,oz+,oaq+,osq+,omq+,ae-")

# add_asm68k_build(
#   MODULE_DIR <dir>   CWD to run under (the module's own dir)
#   OUTPUT_DIR <dir>   absolute output directory
#   SRC <file>         main .asm, relative to MODULE_DIR
#   NAME <base>        output basename without extension
#   [SYM_NAME <b>] [LST_NAME <b>]  override .sym/.lst basename (default NAME)
#   [LINKABLE]         pass /l and produce .obj instead of .bin
#   [DEFINES a[=v]…]   /e flags, in order
#   DEPENDS <files…>   absolute prerequisite files (sources, tables…)
# )
function(add_asm68k_build)
	cmake_parse_arguments(ARG "LINKABLE" "MODULE_DIR;OUTPUT_DIR;SRC;NAME;SYM_NAME;LST_NAME" "DEFINES;DEPENDS" ${ARGN})
	if(NOT ARG_SYM_NAME)
		set(ARG_SYM_NAME ${ARG_NAME})
	endif()
	if(NOT ARG_LST_NAME)
		set(ARG_LST_NAME ${ARG_NAME})
	endif()

	if(ARG_LINKABLE)
		set(mode "/l")
		set(out_bin ${ARG_OUTPUT_DIR}/${ARG_NAME}.obj)
	else()
		set(mode "/p")
		set(out_bin ${ARG_OUTPUT_DIR}/${ARG_NAME}.bin)
	endif()
	set(out_sym ${ARG_OUTPUT_DIR}/${ARG_SYM_NAME}.sym)
	set(out_lst ${ARG_OUTPUT_DIR}/${ARG_LST_NAME}.lst)

	# Prerequisite paths
	file(RELATIVE_PATH rel_bin ${ARG_MODULE_DIR} ${out_bin})
	file(RELATIVE_PATH rel_sym ${ARG_MODULE_DIR} ${out_sym})
	file(RELATIVE_PATH rel_lst ${ARG_MODULE_DIR} ${out_lst})

	set(paths "./${ARG_SRC}," "${rel_bin}," "${rel_sym}," "${rel_lst}")

	set(defs "")
	foreach(d IN LISTS ARG_DEFINES)
		list(APPEND defs "/e" "${d}")
	endforeach()

	add_custom_command(
		OUTPUT ${out_bin} ${out_sym} ${out_lst}
		COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_MODULE_DIR}
			${SM_WINE} ${SM_ASM68K_EXE_REL} ${SM_ASM68K_ASFLAGS} ${mode} ${defs} ${paths}
		DEPENDS ${ARG_DEPENDS} ${SM_ASM68K_EXE}
		VERBATIM
		COMMENT "asm68k ${mode} ${ARG_SRC} -> ${ARG_NAME}"
	)
endfunction()

# add_convsym_step(OUTPUT <abs> INPUT <abs> ARGS <convsym flags, verbatim order>)
function(add_convsym_step)
	cmake_parse_arguments(ARG "" "OUTPUT;INPUT" "ARGS" ${ARGN})
	add_custom_command(
		OUTPUT ${ARG_OUTPUT}
		COMMAND $<TARGET_FILE:convsym> ${ARG_INPUT} ${ARG_OUTPUT} ${ARG_ARGS}
		DEPENDS ${ARG_INPUT} $<TARGET_FILE:convsym>
		VERBATIM
		COMMENT "convsym -> ${ARG_OUTPUT}"
	)
endfunction()

# add_cbundle_step(MODULE_DIR <dir> INPUT <X.asm rel. to dir> OUTPUT <abs asm>
#                  [DEFS d…] [DEPS <abs files…>]
#                  [OBJ_IN <abs> OBJ_OUT <abs>]  # extra obj copy, like the linkable rules)
function(add_cbundle_step)
	cmake_parse_arguments(ARG "" "MODULE_DIR;INPUT;OUTPUT;OBJ_IN;OBJ_OUT" "DEFS;DEPS" ${ARGN})

	file(RELATIVE_PATH rel_out ${ARG_MODULE_DIR} ${ARG_OUTPUT})

	set(defs "")
	foreach(d IN LISTS ARG_DEFS)
		list(APPEND defs "-def" "${d}")
	endforeach()

	set(outputs ${ARG_OUTPUT})
	set(copy "")
	if(ARG_OBJ_IN)
		list(APPEND outputs ${ARG_OBJ_OUT})
		set(copy COMMAND ${CMAKE_COMMAND} -E copy ${ARG_OBJ_IN} ${ARG_OBJ_OUT})
	endif()

	add_custom_command(
		OUTPUT ${outputs}
		COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_MODULE_DIR}
			$<TARGET_FILE:cbundle> "./${ARG_INPUT}" ${defs} -out "${rel_out}"
		${copy}
		DEPENDS ${ARG_DEPS} $<TARGET_FILE:cbundle>
		VERBATIM
		COMMENT "cbundle ${ARG_INPUT} -> ${rel_out}"
	)
endfunction()

# add_blobtoasm_step(OUTPUT <abs> INPUT <abs bin> ARGS <flags, verbatim order>)
function(add_blobtoasm_step)
	cmake_parse_arguments(ARG "" "OUTPUT;INPUT" "ARGS;EXTRA_DEPS" ${ARGN})
	add_custom_command(
		OUTPUT ${ARG_OUTPUT}
		COMMAND ${Python3_EXECUTABLE} ${SM_BLOBTOASM} ${ARG_INPUT} ${ARG_OUTPUT} ${ARG_ARGS}
		DEPENDS ${ARG_INPUT} ${SM_BLOBTOASM} ${ARG_EXTRA_DEPS}
		VERBATIM
		COMMENT "blobtoasm -> ${ARG_OUTPUT}"
	)
endfunction()
