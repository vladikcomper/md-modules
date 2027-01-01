cmake_minimum_required(VERSION 3.20)
project(convsym CXX)

set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}/../../build/utils)

add_executable(convsym src/main.cpp)

target_include_directories(convsym PRIVATE ../lib)
target_compile_features(convsym PRIVATE cxx_std_23)

if(MSVC)
	target_compile_options(convsym PRIVATE /O2 /W3)
else()
	target_compile_options(convsym PRIVATE -fno-plt -O2 -pedantic-errors -Wall)
	# Non-Windows Release builds are statically linked, because we don't need dependency hell
	target_link_options(convsym PRIVATE $<$<CONFIG:Release>:-static>)
endif()

target_link_libraries(convsym PRIVATE pcre2-8)