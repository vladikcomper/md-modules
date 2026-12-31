
set(out ${SM_MODULES_BUILD_DIR}/errorhandler-core/tests)
set(asflags_v "/q;/k;/m;/o;c+,ws+,op+,os+,ow+,oz+,oaq+,osq+,omq+,ae-,v+")
set(tdir ${CMAKE_CURRENT_SOURCE_DIR})

add_asm68k_chain(NAME FormatString SRC FormatString.asm OUT ${out}
	TESTS ${tdir} FLAGS ${asflags_v} NO_CONVSYM
	POST
		COMMAND ${CMAKE_COMMAND} -E chdir ${tdir}
			$<TARGET_FILE:convsym> FormatString_DummySymbols.log
			../../../build/modules/errorhandler-core/tests/FormatString.gen
			-a -range 0 FFFFFF -input log -output deb2
		COMMAND ${CMAKE_COMMAND} -E chdir ${tdir}
			$<TARGET_FILE:convsym> ../../../build/modules/errorhandler-core/tests/FormatString.sym
			../../../build/modules/errorhandler-core/tests/FormatString.gen -a -ref 200
	DEPS ${tdir}/FormatString.asm ${tdir}/FormatString_DummySymbols.log)
add_custom_target(test-errorhandler-core-formatstring DEPENDS ${out}/FormatString.gen)
add_test(NAME errorhandler-core/formatstring
	COMMAND ${CMAKE_COMMAND} --build ${CMAKE_BINARY_DIR} --target test-errorhandler-core-formatstring)

# Run from the module dir; the source is tests/<name>.asm there.
foreach(t IN ITEMS FullException GuessCaller)
	if(t STREQUAL "GuessCaller")
		set(cs -a -ref 200)
	else()
		set(cs -a)
	endif()
	add_asm68k_chain(NAME ${t} SRC tests/${t}.asm OUT ${out}
		TESTS ${tdir}/../ FLAGS ${asflags_v} EXEC_REL ../exec NO_CONVSYM
		POST
			COMMAND ${CMAKE_COMMAND} -E chdir ${tdir}/..
				$<TARGET_FILE:convsym> ../../build/modules/errorhandler-core/tests/${t}.sym
				../../build/modules/errorhandler-core/tests/${t}.gen ${cs}
		DEPS ${tdir}/${t}.asm)
endforeach()

add_custom_target(test-errorhandler-core-fullexception DEPENDS ${out}/FullException.gen)
add_test(NAME errorhandler-core/fullexception
	COMMAND ${CMAKE_COMMAND} --build ${CMAKE_BINARY_DIR} --target test-errorhandler-core-fullexception)
add_custom_target(test-errorhandler-core-guesscaller DEPENDS ${out}/GuessCaller.gen)
add_test(NAME errorhandler-core/guesscaller
	COMMAND ${CMAKE_COMMAND} --build ${CMAKE_BINARY_DIR} --target test-errorhandler-core-guesscaller)
