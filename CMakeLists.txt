cmake_minimum_required(VERSION 3.20)
project(md-modules CXX)

set(CMAKE_CXX_EXTENSIONS OFF) # Don't want -std=gnu++23 instead of -std=c++23

find_package(Python3 COMPONENTS Interpreter REQUIRED)
enable_testing()

# Third Party deps
add_subdirectory(thirdparty)

# Utils (CBundle, ConvSym)
add_subdirectory(utils/convsym utils-build/convsym)
add_subdirectory(utils/cbundle utils-build/cbundle)

# Modules (MD Debugger, MD Shell)
include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/SmTools.cmake)
add_subdirectory(modules/mdshell-core modules-build/mdshell-core)
add_subdirectory(modules/errorhandler-core modules-build/errorhandler-core)
add_subdirectory(modules/mdshell modules-build/mdshell)
add_subdirectory(modules/errorhandler modules-build/errorhandler)

# Test suites for everything ...
add_custom_target(run-convsym-tests
	COMMAND ${CMAKE_COMMAND} -E chdir ${CMAKE_CURRENT_SOURCE_DIR}/utils/convsym/tests
		${Python3_EXECUTABLE} test.py
	DEPENDS convsym)
add_test(NAME convsym-tests
	COMMAND ${CMAKE_COMMAND} --build ${CMAKE_BINARY_DIR} --target run-convsym-tests)

add_custom_target(run-cbundle-tests
	COMMAND ${CMAKE_COMMAND} -E chdir ${CMAKE_CURRENT_SOURCE_DIR}/utils/cbundle/tests
		${Python3_EXECUTABLE} test.py
	DEPENDS cbundle)
add_test(NAME cbundle-tests
	COMMAND ${CMAKE_COMMAND} --build ${CMAKE_BINARY_DIR} --target run-cbundle-tests)

include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/SmTests.cmake)
add_subdirectory(modules/errorhandler/tests modules-build/errorhandler/tests)
add_subdirectory(modules/errorhandler-core/tests modules-build/errorhandler-core/tests)
add_subdirectory(modules/mdshell/tests modules-build/mdshell/tests)
