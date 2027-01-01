# SmBuild.cmake — single source of truth for module and test build steps.

if(WIN32)
    set(SM_WINE "")
else()
    find_program(SM_WINE NAMES wine)
    if(NOT SM_WINE)
        message(FATAL_ERROR "wine not found; needed to run the asm68k toolchain")
    endif()
endif()

set(SM_BUILD_DIR         ${CMAKE_SOURCE_DIR}/build)
set(SM_MODULES_BUILD_DIR ${SM_BUILD_DIR}/modules)
set(SM_BLOBTOASM         ${CMAKE_SOURCE_DIR}/utils/blobtoasm/blobtoasm.py)

set(SM_ASM68K_EXE        ${CMAKE_SOURCE_DIR}/modules/exec/asm68k.exe)
set(SM_ASW_EXE           ${CMAKE_SOURCE_DIR}/modules/exec/as/asw.exe)
set(SM_P2BIN_EXE         ${CMAKE_SOURCE_DIR}/modules/exec/as/p2bin.exe)
set(SM_PSYLINK_EXE       ${CMAKE_SOURCE_DIR}/modules/exec/psylink.exe)

set(SM_ASM68K_FLAGS
    /q /k /m /o c+,ws+,op+,os+,ow+,oz+,oaq+,osq+,omq+,ae-)
set(SM_AS_FLAGS
    -xx -i . -A -L)

set(SM_CONVSYM_ASM68K_FLAGS -in asm68k_sym -a -ref 200)
set(SM_CONVSYM_AS_FLAGS    -in as_lst -a -ref 200)

# add_asm68k(NAME <stem> SRC <source relative to WORKDIR> OUT <abs>
#            WORKDIR <abs> [FLAGS <switches...>] [LINKABLE] [DEPS <files...>])
function(add_asm68k)
    cmake_parse_arguments(ARG "LINKABLE;LINKABLE_NO_GLOBALS" "NAME;SRC;OUT;WORKDIR" "FLAGS;DEPS" ${ARGN})
    if(NOT ARG_FLAGS)
        set(ARG_FLAGS ${SM_ASM68K_FLAGS})
    endif()
    file(MAKE_DIRECTORY ${ARG_OUT})
    file(RELATIVE_PATH rel_exe ${ARG_WORKDIR} ${SM_ASM68K_EXE})
    if(ARG_LINKABLE)
        if(ARG_LINKABLE_NO_GLOBALS)
            set(mode /l)
        else()
            set(mode /g /l)
        endif()
        set(out_bin ${ARG_OUT}/${ARG_NAME}.obj)
    else()
        set(mode /p)
        set(out_bin ${ARG_OUT}/${ARG_NAME}.bin)
    endif()
    set(out_sym ${ARG_OUT}/${ARG_NAME}.sym)
    set(out_lst ${ARG_OUT}/${ARG_NAME}.lst)
    file(RELATIVE_PATH rel_bin ${ARG_WORKDIR} ${out_bin})
    file(RELATIVE_PATH rel_sym ${ARG_WORKDIR} ${out_sym})
    file(RELATIVE_PATH rel_lst ${ARG_WORKDIR} ${out_lst})
    set(paths "./${ARG_SRC}," "${rel_bin}," "${rel_sym}," "${rel_lst}")
    add_custom_command(
        OUTPUT ${out_bin} ${out_sym} ${out_lst}
        COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_WORKDIR}
            ${SM_WINE} ${rel_exe} ${ARG_FLAGS} ${mode} ${paths}
        DEPENDS ${ARG_DEPS} ${ARG_WORKDIR}/${ARG_SRC} ${SM_ASM68K_EXE}
        VERBATIM
        COMMENT "asm68k -> ${ARG_OUT}/${ARG_NAME}"
    )
endfunction()

# add_as(NAME <stem> SRC <source relative to WORKDIR> OUT <abs>
#        WORKDIR <abs> [FLAGS <switches...>] [DEPS <files...>])
function(add_as)
    cmake_parse_arguments(ARG "" "NAME;SRC;OUT;WORKDIR" "FLAGS;DEPS" ${ARGN})
    if(NOT ARG_FLAGS)
        set(ARG_FLAGS ${SM_AS_FLAGS})
    endif()
    file(MAKE_DIRECTORY ${ARG_OUT})
    file(RELATIVE_PATH rel_asw ${ARG_WORKDIR} ${SM_ASW_EXE})
    file(RELATIVE_PATH rel_p2bin ${ARG_WORKDIR} ${SM_P2BIN_EXE})
    set(out_lst ${ARG_OUT}/${ARG_NAME}.lst)
    set(out_bin ${ARG_OUT}/${ARG_NAME}.bin)
    set(out_p ${ARG_OUT}/${ARG_NAME}.p)
    file(RELATIVE_PATH rel_lst ${ARG_WORKDIR} ${out_lst})
    file(RELATIVE_PATH rel_bin ${ARG_WORKDIR} ${out_bin})
    file(RELATIVE_PATH rel_p ${ARG_WORKDIR} ${out_p})
    add_custom_command(
        OUTPUT ${out_lst} ${out_bin}
        COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_WORKDIR}
            ${SM_WINE} ${rel_asw} ${ARG_FLAGS} -OLIST ${rel_lst} ./${ARG_SRC} -o ${rel_p}
        COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_WORKDIR}
            ${SM_WINE} ${rel_p2bin} ${rel_p} ${rel_bin}
        COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_WORKDIR}
            ${CMAKE_COMMAND} -E rm -f ${rel_p}
        DEPENDS ${ARG_DEPS} ${ARG_WORKDIR}/${ARG_SRC} ${SM_ASW_EXE} ${SM_P2BIN_EXE}
        VERBATIM
        COMMENT "as -> ${ARG_OUT}/${ARG_NAME}"
    )
endfunction()

# add_convsym(INPUT <file> OUTPUT <file> [BASE <raw ROM>] [ARGS <flags...>] [DEPS <files...>])
function(add_convsym)
    cmake_parse_arguments(ARG "" "INPUT;OUTPUT;BASE" "ARGS;DEPS" ${ARGN})
    get_filename_component(out_dir ${ARG_OUTPUT} DIRECTORY)
    file(MAKE_DIRECTORY ${out_dir})
    set(cmd "")
    set(deps ${ARG_INPUT} ${ARG_DEPS} $<TARGET_FILE:convsym>)
    if(ARG_BASE)
        list(APPEND cmd COMMAND ${CMAKE_COMMAND} -E copy ${ARG_BASE} ${ARG_OUTPUT})
        list(APPEND deps ${ARG_BASE})
    endif()
    list(APPEND cmd COMMAND $<TARGET_FILE:convsym> ${ARG_INPUT} ${ARG_OUTPUT} ${ARG_ARGS})
    add_custom_command(
        OUTPUT ${ARG_OUTPUT}
        ${cmd}
        DEPENDS ${deps}
        VERBATIM
        COMMENT "convsym -> ${ARG_OUTPUT}"
    )
endfunction()

# add_psylink(NAME <stem> OUT <abs> WORKDIR <abs> SOURCES <obj...> [DEPS <files...>])
function(add_psylink)
    cmake_parse_arguments(ARG "" "NAME;OUT;WORKDIR" "SOURCES;DEPS" ${ARGN})
    file(MAKE_DIRECTORY ${ARG_OUT})
    file(RELATIVE_PATH rel_psylink ${ARG_WORKDIR} ${SM_PSYLINK_EXE})
    set(out_bin ${ARG_OUT}/${ARG_NAME}.bin)
    set(out_sym ${ARG_OUT}/${ARG_NAME}.linked.sym)
    file(RELATIVE_PATH rel_bin ${ARG_WORKDIR} ${out_bin})
    file(RELATIVE_PATH rel_sym ${ARG_WORKDIR} ${out_sym})
    set(link_args "")
    set(n ${ARGC})
    list(LENGTH ARG_SOURCES _nsrc)
    math(EXPR _last "${_nsrc} - 1")
    foreach(_i RANGE 0 ${_last})
        list(GET ARG_SOURCES ${_i} _src)
        file(RELATIVE_PATH _rel ${ARG_WORKDIR} ${_src})
        if(_i EQUAL _last)
            list(APPEND link_args "${_rel},${rel_bin},${rel_sym}")
        else()
            list(APPEND link_args "${_rel}")
        endif()
    endforeach()
    add_custom_command(
        OUTPUT ${out_bin} ${out_sym}
        COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_WORKDIR}
            ${SM_WINE} ${rel_psylink} /q /p ${link_args}
        DEPENDS ${ARG_SOURCES} ${ARG_DEPS} ${SM_PSYLINK_EXE}
        VERBATIM
        COMMENT "psylink -> ${ARG_OUT}/${ARG_NAME}"
    )
endfunction()

# add_cbundle(MODULE_DIR <dir> INPUT <X.asm rel. to dir> OUTPUT <abs asm>
#             [DEFS d...] [DEPS <abs files...>]
#             [OBJ_IN <abs> OBJ_OUT <abs>])
function(add_cbundle)
    cmake_parse_arguments(ARG "" "MODULE_DIR;INPUT;OUTPUT;OBJ_IN;OBJ_OUT" "DEFS;DEPS" ${ARGN})

    file(RELATIVE_PATH rel_out ${ARG_MODULE_DIR} ${ARG_OUTPUT})
    get_filename_component(out_dir ${ARG_OUTPUT} DIRECTORY)
    file(MAKE_DIRECTORY ${out_dir})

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

# add_blobtoasm(OUTPUT <abs> INPUT <abs bin> [ARGS <flags...>] [EXTRA_DEPS <files...>])
function(add_blobtoasm)
    cmake_parse_arguments(ARG "" "OUTPUT;INPUT" "ARGS;EXTRA_DEPS" ${ARGN})
    get_filename_component(out_dir ${ARG_OUTPUT} DIRECTORY)
    file(MAKE_DIRECTORY ${out_dir})
    add_custom_command(
        OUTPUT ${ARG_OUTPUT}
        COMMAND ${Python3_EXECUTABLE} ${SM_BLOBTOASM} ${ARG_INPUT} ${ARG_OUTPUT} ${ARG_ARGS}
        DEPENDS ${ARG_INPUT} ${SM_BLOBTOASM} ${ARG_EXTRA_DEPS}
        VERBATIM
        COMMENT "blobtoasm -> ${ARG_OUTPUT}"
    )
endfunction()

# add_rom_test(NAME <ctest name> OUTPUTS <final .gen files...>)
function(add_rom_test)
    cmake_parse_arguments(ARG "" "NAME" "OUTPUTS" ${ARGN})
    string(REPLACE "/" "-" _suffix "${ARG_NAME}")
    set(target test-${_suffix})
    add_custom_target(${target} DEPENDS ${ARG_OUTPUTS})
    add_test(NAME ${ARG_NAME}
        COMMAND ${CMAKE_COMMAND} --build ${CMAKE_BINARY_DIR} --target ${target})
endfunction()
