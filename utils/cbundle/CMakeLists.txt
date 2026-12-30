cmake_minimum_required(VERSION 3.20)
project(cbundle CXX)

set(CMAKE_CXX_EXTENSIONS OFF)

# Place the binary where the repository's build convention expects it
# (the same location the old Makefile-based build used).
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}/../../build/utils)

add_executable(cbundle src/main.cpp)

target_include_directories(cbundle PRIVATE ../lib)
target_compile_features(cbundle PRIVATE cxx_std_23)

if(MSVC)
	target_compile_options(cbundle PRIVATE /O2 /W3)
else()
	target_compile_options(cbundle PRIVATE -O2 -pedantic-errors -Wall)
	target_link_options(cbundle PRIVATE -s $<$<CONFIG:Release>:-static>)
endif()