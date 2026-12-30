
# For $(CONVSYM), $(CBUNDLE)
UTILS_DIR := ./utils
include utils/.Makefile

.PHONY:	all utils modules test clean

all:	utils modules

utils: $(CONVSYM) $(CBUNDLE)

modules:
	$(MAKE) -C modules/mdshell
	$(MAKE) -C modules/errorhandler

test:	all
	cd utils/convsym/tests && ./test.py
	cd utils/cbundle/tests && ./test.py
	$(MAKE) -C modules/mdshell tests
	$(MAKE) -C modules/errorhandler tests
	$(MAKE) -C modules/errorhandler-core tests

clean:
	rm -drf build/modules build/utils build/convsym build/cbundle
