cmake_minimum_required(VERSION 3.20)
project(cbundle CXX)

set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}/../../build/utils)

add_executable(cbundle src/main.cpp)

target_include_directories(cbundle PRIVATE ../lib)
target_compile_features(cbundle PRIVATE cxx_std_23)

if(MSVC)
	target_compile_options(cbundle PRIVATE /O2 /W3)
else()
	target_compile_options(cbundle PRIVATE -O2 -pedantic-errors -Wall)
	# Non-Windows Release builds are statically linked, because we don't need dependency hell
	target_link_options(cbundle PRIVATE $<$<CONFIG:Release>:-static>)
endif()
