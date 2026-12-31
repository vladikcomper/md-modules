
set(SM_EXEC_REL ../../exec)                      # relative to a tests/ dir
set(SM_ASW_FLAGS "-U;-xx;-i;.;-A;-L")

# add_asm68k_chain(NAME <stem> SRC <rel .asm> OUT <out dir> TESTS <tests dir>
#                  FLAGS <asm68k opt tokens>  [DEFINES d...] [EXTRA f...]
#                  [LINK_OBJ <rel obj>]       # /g /l + PsyLink(obj, out,sym)
#                  [BUNDLE <def>]             # cbundle -def <def> pre-step
#                  [CONVSYM_ARGS args...]     # default: -in asm68k_sym -a -ref 200
#                  [NO_CONVSYM]               # skip the trailing convsym stage
#                  [POST COMMAND .. COMMAND ..]  # extra chained stages
#                  [DEPS files...] )
function(add_asm68k_chain)
	cmake_parse_arguments(ARG "NO_CONVSYM" "NAME;SRC;OUT;TESTS;LINK_OBJ;LINK_MAIN;BUNDLE;EXEC_REL" "FLAGS;DEFINES;EXTRA;CONVSYM_ARGS;POST;DEPS" ${ARGN})
	if(NOT ARG_EXEC_REL)
		set(ARG_EXEC_REL ${SM_EXEC_REL})
	endif()

	set(o ${ARG_OUT}/${ARG_NAME})
	set(src ./${ARG_SRC})
	set(defs "")
	foreach(d IN LISTS ARG_DEFINES)
		list(APPEND defs "/e" "${d}")
	endforeach()
	if(NOT ARG_CONVSYM_ARGS)
		set(ARG_CONVSYM_ARGS -in asm68k_sym -a -ref 200)
	endif()

	file(RELATIVE_PATH outrel ${ARG_TESTS} ${ARG_OUT})   # like ../../../build/...
	set(outputs)
	set(pre "")
	if(ARG_BUNDLE)
		add_custom_command(
			OUTPUT ${o}.asm
			COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_TESTS} $<TARGET_FILE:cbundle>
				${src} -def ${ARG_BUNDLE} -out ${outrel}/${ARG_NAME}.asm
			DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/${ARG_SRC} $<TARGET_FILE:cbundle>
			VERBATIM
		)
		set(src ${outrel}/${ARG_NAME}.asm)
		set(bundle_out ${o}.asm)
	else()
		set(bundle_out "")
	endif()

	if(ARG_LINK_OBJ OR ARG_LINK_MAIN)
		set(mode /g /l)
		set(paths "${src}," "${outrel}/${ARG_NAME}.obj," "," "${outrel}/${ARG_NAME}.lst")
	if(ARG_LINK_MAIN)
		set(psy COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_TESTS} ${SM_WINE} ${ARG_EXEC_REL}/psylink.exe
			/q /p "${ARG_LINK_MAIN}" "${outrel}/${ARG_NAME}.obj,${outrel}/${ARG_NAME}.gen,${outrel}/${ARG_NAME}.sym")
	else()
		set(psy COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_TESTS} ${SM_WINE} ${ARG_EXEC_REL}/psylink.exe
			/q /p "${outrel}/${ARG_NAME}.obj" "${ARG_LINK_OBJ},${outrel}/${ARG_NAME}.gen,${outrel}/${ARG_NAME}.sym")
	endif()
		list(APPEND outputs ${o}.obj ${o}.lst ${o}.gen ${o}.sym)
	else()
		set(mode /p)
		set(paths "${src}," "${outrel}/${ARG_NAME}.gen," "${outrel}/${ARG_NAME}.sym," "${outrel}/${ARG_NAME}.lst")
		set(psy "")
		list(APPEND outputs ${o}.gen ${o}.sym ${o}.lst)
	endif()

	set(final "")
	if(NOT ARG_NO_CONVSYM)
		set(final COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_TESTS} $<TARGET_FILE:convsym>
			"${outrel}/${ARG_NAME}.sym" "${outrel}/${ARG_NAME}.gen" ${ARG_CONVSYM_ARGS})
	endif()
	add_custom_command(
		OUTPUT ${outputs}
		COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_TESTS}
			${SM_WINE} ${ARG_EXEC_REL}/asm68k.exe ${ARG_FLAGS} ${ARG_EXTRA} ${mode} ${defs} ${paths}
		${psy}
		${final}
		${ARG_POST}
		DEPENDS ${ARG_DEPS} ${bundle_out}
		VERBATIM
		COMMENT "test asm68k: ${ARG_NAME}"
	)
	set(ASM68K_TEST_OUT ${o}.gen PARENT_SCOPE)
endfunction()

# add_as_chain(NAME <stem> SRC <rel .asm> OUT <out dir> TESTS <tests dir>
#              [DEFINES d...] [NO_U] [BUNDLE <def>] [EXTRA f...]
#              [CONVSYM_ARGS args...]  default: -in as_lst -a -ref 200
#              [DEPS files...] )
function(add_as_chain)
	cmake_parse_arguments(ARG "NO_U" "NAME;SRC;OUT;TESTS;BUNDLE" "DEFINES;EXTRA;CONVSYM_ARGS;DEPS" ${ARGN})

	set(o ${ARG_OUT}/${ARG_NAME})
	set(src ./${ARG_SRC})
	set(asflags ${SM_ASW_FLAGS})
	if(ARG_NO_U)
		list(REMOVE_AT asflags 0)
	endif()
	set(defs "")
	foreach(d IN LISTS ARG_DEFINES)
		list(APPEND defs "-D" "${d}")
	endforeach()
	if(NOT ARG_CONVSYM_ARGS)
		set(ARG_CONVSYM_ARGS -in as_lst -a -ref 200)
	endif()

	file(RELATIVE_PATH outrel ${ARG_TESTS} ${ARG_OUT})
	set(outputs ${o}.lst ${o}.gen)
	if(ARG_BUNDLE)
		add_custom_command(
			OUTPUT ${o}.asm
			COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_TESTS} $<TARGET_FILE:cbundle>
				./${ARG_SRC} -def ${ARG_BUNDLE} -out ${outrel}/${ARG_NAME}.asm
			DEPENDS ${CMAKE_CURRENT_SOURCE_DIR}/${ARG_SRC} $<TARGET_FILE:cbundle>
			VERBATIM
		)
		set(src ${outrel}/${ARG_NAME}.asm)
		set(bundle_out ${o}.asm)
	else()
		set(bundle_out "")
	endif()

	add_custom_command(
		OUTPUT ${outputs}
		COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_TESTS}
			${SM_WINE} ${SM_EXEC_REL}/as/asw.exe ${asflags} ${ARG_EXTRA} ${defs}
			-OLIST "${outrel}/${ARG_NAME}.lst" "${src}" -o "${outrel}/${ARG_NAME}.p"
		COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_TESTS}
			${SM_WINE} ${SM_EXEC_REL}/as/p2bin.exe "${outrel}/${ARG_NAME}.p" "${outrel}/${ARG_NAME}.gen"
		COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_TESTS} ${CMAKE_COMMAND} -E rm -f ${outrel}/${ARG_NAME}.p
		COMMAND ${CMAKE_COMMAND} -E chdir ${ARG_TESTS} $<TARGET_FILE:convsym>
			"${outrel}/${ARG_NAME}.lst" "${outrel}/${ARG_NAME}.gen" ${ARG_CONVSYM_ARGS}
		DEPENDS ${ARG_DEPS} ${bundle_out}
		VERBATIM
		COMMENT "test as: ${ARG_NAME}"
	)
	set(AS_TEST_OUT ${o}.gen PARENT_SCOPE)
endfunction()

# add_directive_test(NAME <test name> MODULE <module> SRC <file name> OUT <out dir> TESTS <tests dir> DEPS <files...>)
#
# Reads ";@" directive comments from the top of the test file:
#   ;@asm68k [defs...]        build an asm68k chain (optional /e defines)
#   ;@as [defs...]            build an as chain (optional -D defines)
#   ;@cbundle                 run cbundle first (-def ASM68K / AS per chain)
#   ;@link <obj>              /g /l + PsyLink: test obj links INTO <obj>
#   ;@link-main <obj>         /g /l + PsyLink: <obj> links as main, test obj second
#   ;@flags asm68k <f...>     extra asm68k.exe switches
#   ;@flags as <f...>         extra asw.exe switches
#   ;@flags convsym <f...>    extra convsym switches (appended to defaults)
#   ;@as-no-u                 drop asw's default -U (case-sensitive) switch (FIXME: Remove)
# FIXME: Port this mess to Python?
function(add_directive_test)
	cmake_parse_arguments(ARG "" "NAME;MODULE;SRC;OUT;TESTS" "DEPS" ${ARGN})
	set(srcfile ${CMAKE_CURRENT_SOURCE_DIR}/${ARG_SRC})
	# FIXME: Consider LIMIT to avoid overreading?
	file(READ ${srcfile} _txt)
	string(REGEX REPLACE "\r" "" _txt "${_txt}")
	string(REGEX MATCHALL ";@[^\r\n]*" _dirs "${_txt}")

	set(asm68k_defs "")
	set(as_defs "")
	set(has_asm68k FALSE)
	set(has_as FALSE)
	set(has_bundle FALSE)
	set(link_obj "")
	set(link_main "")
	set(as_no_u FALSE)
	set(f_asm68k "")
	set(f_as "")
	set(f_convsym "")
	foreach(d IN LISTS _dirs)
		if(d STREQUAL "")
			continue()
		endif()
		set(d ";${d}")
		string(STRIP "${d}" d)
		string(REPLACE "'" "" d "${d}")          # ';@flags convsym -inopt '/localSign=.''
		separate_arguments(d UNIX_COMMAND "${d}")
		list(LENGTH d d_len)
		list(GET d 0 key)
		if(d_len LESS 2)
			set(args "")
		else()
			list(SUBLIST d 1 -1 args)
		endif()
		if(key STREQUAL ";@asm68k")
			set(has_asm68k TRUE)
			set(asm68k_defs ${args})
		elseif(key STREQUAL ";@as")
			set(has_as TRUE)
			set(as_defs ${args})
		elseif(key STREQUAL ";@cbundle")
			set(has_bundle TRUE)
		elseif(key STREQUAL ";@link")
			set(link_obj ${args})
		elseif(key STREQUAL ";@link-main")
			set(link_main ${args})
		elseif(key STREQUAL ";@as-no-u")
			set(as_no_u TRUE)
		elseif(key STREQUAL ";@flags")
			list(GET args 0 tool)
			list(LENGTH args args_len)
			if(args_len LESS 2)
				set(rest "")
			else()
				list(SUBLIST args 1 -1 rest)
			endif()
			if(tool STREQUAL "asm68k")
				set(f_asm68k ${rest})
			elseif(tool STREQUAL "as")
				set(f_as ${rest})
			elseif(tool STREQUAL "convsym")
				set(f_convsym ${rest})
			endif()
		endif()
	endforeach()

	set(bundle_arg "")
	if(has_bundle)
		set(bundle_arg BUNDLE ASM68K)
	endif()

	set(suffix68k "")
	set(suffixas "")
	if(has_asm68k AND has_as)
		set(suffix68k -asm68k)
		set(suffixas -as)
	endif()
	set(target test-${ARG_MODULE}-${ARG_NAME})
	set(test_outputs "")
	if(has_asm68k)
		add_asm68k_chain(NAME ${ARG_NAME}${suffix68k} SRC ${ARG_SRC} OUT ${ARG_OUT} TESTS ${ARG_TESTS}
			FLAGS ${SM_ASM68K_ASFLAGS} EXTRA ${f_asm68k} DEFINES ${asm68k_defs}
			LINK_OBJ "${link_obj}" LINK_MAIN "${link_main}" CONVSYM_ARGS -in asm68k_sym -a -ref 200 ${f_convsym}
			${bundle_arg} DEPS ${ARG_DEPS} ${srcfile})
		list(APPEND test_outputs ${ASM68K_TEST_OUT})
	endif()
	if(has_as)
		set(bundle_arg "")
		if(has_bundle)
			set(bundle_arg BUNDLE AS)
		endif()
		set(_no_u_arg "")
		if(as_no_u)
			set(_no_u_arg NO_U)
		endif()
		add_as_chain(NAME ${ARG_NAME}${suffixas} SRC ${ARG_SRC} OUT ${ARG_OUT} TESTS ${ARG_TESTS}
			DEFINES ${as_defs} EXTRA ${f_as} CONVSYM_ARGS -in as_lst -a -ref 200 ${f_convsym}
			${bundle_arg} ${_no_u_arg} DEPS ${ARG_DEPS} ${srcfile})
		list(APPEND test_outputs ${AS_TEST_OUT})
	endif()

	add_custom_target(${target} DEPENDS ${test_outputs})
	add_test(NAME ${ARG_MODULE}/${ARG_NAME} COMMAND ${CMAKE_COMMAND} --build ${CMAKE_BINARY_DIR} --target ${target})
endfunction()
