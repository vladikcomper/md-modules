# This Makfile shouldn't be invoked directly!
#
# NOTE: this file is also included by the modules' Makefiles, so it must not
# define generic variable names (e.g. BUILD_DIR) — they would shadow the
# modules' own `VAR ?=` definitions and redirect their outputs.

ifndef UTILS_DIR
$(error UTILS_DIR wasn't specified. Don't invoke this file directly!)
endif

# Extra CMake flags, e.g.: make CMAKE_FLAGS=-DCMAKE_BUILD_TYPE=Release
CMAKE_FLAGS ?=

# A plain `make` (no CMAKE_FLAGS) means a normal, untyped build: drop any
# build type cached by a previous run, so a one-off Release build doesn't
# linger in the build tree.
ifdef CMAKE_FLAGS
EXTRA_CMAKE_FLAGS :=
else
EXTRA_CMAKE_FLAGS := -UCMAKE_BUILD_TYPE
endif

CONVSYM := $(UTILS_DIR)/../build/utils/convsym
CBUNDLE := $(UTILS_DIR)/../build/utils/cbundle
BLOBTOASM := $(UTILS_DIR)/blobtoasm/blobtoasm.py

# The targets stay phony (as they were before the CMake migration): every
# invocation hands off to CMake, so flag changes (CMAKE_FLAGS) and refreshed
# third-party deps are always honored. The compiles themselves remain
# incremental thanks to Ninja.
.PHONY: all $(CONVSYM) $(CBUNDLE)

all:	$(CONVSYM) $(CBUNDLE)

$(CONVSYM):
	python3 $(UTILS_DIR)/../thirdparty/download.py
	cmake -S $(UTILS_DIR)/convsym -B $(UTILS_DIR)/../build/convsym -G Ninja $(CMAKE_FLAGS) $(EXTRA_CMAKE_FLAGS)
	cmake --build $(UTILS_DIR)/../build/convsym

$(CBUNDLE):
	cmake -S $(UTILS_DIR)/cbundle -B $(UTILS_DIR)/../build/cbundle -G Ninja $(CMAKE_FLAGS) $(EXTRA_CMAKE_FLAGS)
	cmake --build $(UTILS_DIR)/../build/cbundle