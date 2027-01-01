# Building Error Handler

The module must be built with CMake + Ninja from the repository root (see the root [README](../../README.md)):

```sh
cd ../..	# Go back to repo's root
cmake -S . -B build -G Ninja   # once
ninja -C build errorhandler
```

Bundles will be generated in `build/modules/errorhandler`.

## Testing

Various tests are also provided in form of compilable Mega-Drive ROMs to make sure the error handler is stable and usable.

To build and check the tests:

```sh
ninja -C build test                 	   	 # everything
ctest --test-dir build -R "^errorhandler/"   # just this module
```

ROMs will be generated in `build/modules/errorhandler/tests`. Note that **this won't actually test anything yet**! You need to manually run ROMs in your favorite Sega Mega-Drive emulator to see the results.
