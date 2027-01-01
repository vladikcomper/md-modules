# MD-Modules

Various debugging modules and utilities for Sega Mega-Drive / Genesis ROMs.

## Repository structure

This repository includes modules for Mega-Drive projects (`modules/` directory) and various utilities (`utils/` directory) in one place, since most of them are tightly integrated or depend on each other. See below for the lists of modules and utilities.

### Modules

* [MD Debugger and Error Handler](modules/errorhandler) - also known as _The Advanced Error Handler and Debugger_, handles exceptions and helps to debug your Mega-Drive ROMs in any emulators and on the real hardware;
* [MD-Shell](modules/mdshell) - a stand-alone easy to use "assembly header" to run small programs as Mega-Drive ROMs, includes MD Debugger.

### Utilities

* [ConvSym](utils/convsym) _(C++23)_ - a symbol extraction and conversion utility;
* [CBundle](utils/cbundle) _(C++23)_ - a custom pre-processor used to build debugger's bundles from the shared "cross-assembler" source files;
* [BlobToAsm](utils/blobtoasm) _(Python 3.14+)_ - a utility to render binary files in M68K assembly with additional tricks (e.g. offset-based expression injection);

## Building from source code

This repository aims to be cross-platform, designed with Linux, Windows, FreeBSD in mind. The build uses CMake + Ninja on every platform.

### Dependencies

- *CMake* 3.20+ and *Ninja* are required to build pretty much everything.

- **Utilities** require a *GCC* or *Clang* compiler with C++23 support and *Python 3.8* or newer.

- **Modules** fully depend on *utilities*, so they require all the dependencies listed above. Non-Windows systems also require *Wine* to run assemblers (they're 32-bit Windows executables).

### Windows

Please install WSL2 with Ubuntu (see [How to install Linux on Windows with WSL](https://learn.microsoft.com/en-us/windows/wsl/install)), then follow Linux instructions.

> [!WARNING]
>
> Make sure to install this repository on Linux-side file system, otherwise a lot of executables may not run!

### Linux

Make sure you have the necessary dependencies using your package manager (this following example uses `apt` under Debian/Ubuntu):

```sh
apt install g++ cmake ninja-build python3 wine
```

To build everything:

```sh
python3 thirdparty/download.py   # fetch third-party deps (e.g. PCRE2)
cmake -S . -B build -G Ninja
ninja -C build
```

Additionally, to run tests and build test ROMs:

```sh
ninja -C build test
```

### FreeBSD

Make sure you have the necessary dependencies:

```sh
pkg install cmake ninja python3 wine
```

> [!NOTE]\
> If you're running a 64-bit system, you'll likely also need a 32-bit installation of Wine. As of FreeBSD 13, the following script may automate the process:
>
> ```sh
> /usr/local/share/wine/pkg32.sh install wine
> ```
> 
> Consult your distribution's manuals for more information.

To build and test, use the same commands as on Linux (including the one-time
`python3 thirdparty/download.py` step).
