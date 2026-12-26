
# ConvSym version history

### Version 2.15 (2026-10-22)

* `deb1` and `deb2` output formats:
	- ConvSym now pads symbol table to even number of bytes by default;
	- Added `/padToEvenSize` option, which you can disable if you want legacy behavior (no padding);
	- Improved internal bitstream implementation which now removes trailing bytes in some cases and results in subtle size reduction in formats output.

* `asm68k_sym` input format:
	- Properly ignore local symbols with unexpected starting characters when `/processLocals` is disabled. If assembler switched local symbol character on the fly (e.g. some macros may swap between `@` and `.`), any local labels added during the swap wouldn't be recognized as such.

### Version 2.14 (2026-09-05)

* Added `-rmprefix` option to remove a given prefix if symbols start with it.

* Added `-verbose` option which makes ConvSym report quite a bit of additional info, useful for troubleshooting. Overall logging has been slightly improved as well.

* `-range` option now can accept symbol references instead of raw offsets: e.g. `-range @MyStartLabel @MyEndLabel` will make ConvSym limit output to everything between `MyStartLabel` and `MyEndLabel`, inclusive (similarly to `-org` and `-ref` options, `@` denotes a symbol instead of an offset).

* `-range` option now defaults to `0 FFFFFFFF` to cover all addressable space (offsets are still appropriately truncated to 24 bits unless `-mask` option is changed).

* Added `-ifilter [regex]` option as a case insensitive alternative to `-filter`.

* Filtering (via `-ifilter`/`-filter` options) now happens before all transformations: options like `-toupper`, `-addprefix` etc. will no longer disrupt filtering in some circumstances and filtering behavior becomes overall more predictable.

* `asm68k_sym` input format:
	- Psy-Q linker support: Fixed an oversight in parsing "Inc SLD by word" records, which resulted in skipping wrong number of bytes;
	- Optimized parser: it now requires a single pass to process final symbol table when `/processLocals` option is disabled, and an optional second pass when it's enabled (required to concat local labels to their closet "global" parent) is also faster;
	- Since optimization slightly changes *when* offsets are truncated from 32 to 24 bits (when using the default `-mask` option), in rare circumstances it may change which symbols make it to the final table if their 32-bit offsets were different, but *collide* after truncation to 24 bits (e.g. `FF0000` <-> `FFFF0000`).

* `asm68k_lst` input format (deprecated):
	- Breaking change: Parser no longer ignores out of order symbols (e.g. if RAM symbols are encountered before ROM symbols, latter could become "out of order"). This greatly improves parsing quality and allows to parse RAM symbols safely (bringing `asm68k_lst` on par with `asm68k_sym` parser). You may still force old behavior with new `/strictSymbolOrder+` option;
	- Fixed a rare edge-case bug when trying to parse opcode or macro following the label;
	- Slightly improved error reporting when parsing macro definitions;

* `as_lst_exp` input format (deprecated):
	- Similarly to a breaking change in `asm68k_lst` parser, this parser no longer ignores out of order symbols by default and may parse RAM symbols correctly. Due to AS quirk of dumping Z80 and M68K symbols in the same table, this now allows Z80 symbols to slip in, but that's the expected behavior matching `as_lst` parser, which avoids it in most disassemblies by filtering out symbols starting with `z` (per disassembly conventions). You may still force old behavior with new `/strictSymbolOrder+` option.

* `txt` input format:
	- Changed default format string (see `/fmt` option) from `%s %X` to `%1023s %X` to avoid buffer overflows if symbol string happens to be extremely long.

* `deb2` output format:
	- Reject symbol tables with offsets larger than 24 bits instead of silently truncating them, because it's a sign of misconfiguration and may result in broken outputs.

* `deb1` output format (deprecated):
	- Fixed a minor oversight where symbols outside of supported offset range (0..3FFFFF) still participated in character frequency statistics, making compression less efficient.

* ConvSym now refuses to run if `-ref` option is passed without `-a` or `-org`, because it doesn't work outside of "append mode" forced by these flags.

* Further performance and stability improvements:
	- Massively improved `-filter` performance by switching from `std::regex` to PCRE2 library;
	- Massively improved overall symbol table performance internally by optimizing underlying data structures, insert operations and memory allocations;
	- Fixed potential crashes and invalid output in `deb1` and `deb2` output formats if symbols include non-ASCII characters (which shouldn't happen normally);
	- Slightly optimized Huffman encoding used by `deb1` and `deb2` formats;
	- Fixed potential issues when applying `-toupper`/`-tolower` transformation to non-ASCII characters;
	- Added assertions to eliminate undefined behavior in extremely rare circumstances (which may not even happen in practice).

### Version 2.13 (2026-08-30)

* `asm68k_sym` input format:
	- Parser now supports .sym files with Source Line Data (SLD) blocks produced by Psy-Q Linker (not by ASM68K itself);
	- Parser now properly validates .sym file header and rejects any invalid files;
	- `/ignoreConstants[+|-]` option (passed using `-inopt`) to ignore linker-defined constants (e.g. `_ROM_OBJ`; defaults to `+`).

* `as_lst` input format:
	- Fixed a bug where any format-specific options passed via `-inopt` argument had no effect;

* `asm` and `log` output formats:
	- These formats now fully work with append flag (`-a`), just like binary `deb1` and `deb2`, which allows to append their output to existing file instead of overwriting it;
	- Symbol table dump options (`-org [offset]`, `-ref [offset]`) are now also supported, even though they have limited usability for text formats.

* Officially deprecated the following formats as not recommended:
	- `asm68k_lst` input format - use `asm68k_sym` (default) instead;
	- `as_lst_exp` input format - use `as_lst` instead;
	- `deb1` output format - use `deb2` (default) instead.

* ConvSym's codebase was heavily refactored and improved (including underlying utility functions), which resulted in the following changes:
	- Unknown command line arguments now throw an error instead of a warning;
	- Parsing of `-inopt` and `-outopt` (additional format options) is now more robust with better error reporting; unknown options or unexpected characters are no longer tolerated (older versions just showed a warning);
	- Improved and overhauled logging: FATAL-level logs are now errors and ERROR-level logs are warnings (because older versions treated errors as recoverable); log format and various messages are slightly different (generally, error reporting has been improved);
	- Slight performance and stability improvements.

### Version 2.12.1 (2024-12-14)

*This version was distributed with MD Debugger 2.6 and MD Shell 2.6.*

* `deb2` output format:
	- Fixed an edge-case bug where if one block is too large and symbol heap exceeds 64 kb, all further blocks are skipped.

* Improve README, including some wording and terminology (e.g. "input/output parsers" -> "input/output formats").

### Version 2.12 (2024-12-11)

* Added support for symbol references instead of raw offsets in `-ref` and `-org` options:
  - Specify `-ref @MySymbol` to substitute offset of `MySymbol` from the symbol table (before any transformations or filtering);
  - This is useful, for example, if you need to write symbol table pointer in ROM, but you don't know pointer's offset beforehand - you can now reference it by symbol name.

* Minor stability improvements and general optimizations;
* Document more usage examples in the README.

### Version 2.11 (2024-12-08)

* Added new `txt` input parser to parse arbitrary text files; ConvSym can now parse SGDK's `symbols.txt` file.

* `asm` and `log` output formats:
  - Implement proper options support in `-outopt`. You can configure line format as `-outopt "/fmt='format-string'"` now (legacy `-outopt "format-string"` syntax is preserved). This goes in line with the new `txt` parser (which also has `/fmt` option among others and will allow to add additional options in the future;
  - Warn if line format string is incorrect (e.g. too few arguments specified).

* `log` input parser:
  - Log failed to parse lines on DEBUG level.

* `as_lst_exp` input parser:
  - Show a warning that `-inopt` is unsupported if user tries to set it.

* `deb2` and `deb1` output formats:
  - Made tree flattening algorithm introduced in 2.10 deterministic.

* Document all default parser options in ConvSym's usage message (printed when invoked without arguments), document `-debug` option.

### Version 2.10 (2024-12-07)

* Added `-addprefix` option to prepend any string to output symbols.

* `deb2` and `deb1` output formats:
  - Fixed a rare symbol encoding issue where data with unusual entropy would produce long prefix trees with some codes exceeding 16-bits. Respective characters (usually extremely rare) would then fail to decode properly corrupting a small set of symbol texts. A custom tree rebalancing algorithm was implemented to fix trees with codes longer than 16-bit;
  - Fixed a minor memory leak (<2 kb in a lifetime) on nodes in encoding function;
  - Fixed a tiny (several bytes) memory leak due to an unreleased file handle.

* `asm` and `log` output formats:
  - Properly report I/O error if output file couldn't be opened.

### Version 2.9.1 (2023-03-22)

*This version was distributed with MD Debugger 2.5.*

* `asm68k_sym` parser:
  - Fixed incorrect behavior of `/processLocals-` option switch, if local labels were present in the symbol file. ConvSym would just add local labels in raw unprocessed form (e.g. `@local`, not `globalParent.local`) instead of ignoring them.

### Version 2.9 (2023-01-05)

* When appending symbol data to the end of ROM (when using `-a` flag), ConvSym now auto-aligns it on the even offset;
* `-noalign` option was added to force the old behavior (don't align on append).

* `asm68k_lst` parser:
  - Fixed missing support for multiple labels (symbols) on the same offset.

### Version 2.8 (2022-12-28)

* Completely overhauled `as_lst` parser; it's now stable and "Production-ready".
* The old experimental parser is still available as `as_lst_exp`;
* Improved built-in help (displayed in the command line): added usage examples, sorted options by groups, added README references;
* Improved README, documented `as_lst` and `as_lst_exp` parsers.

### Version 2.7.2 (2022-08-12)

* Fix SEGFAULT in `deb1` and `deb2` parsers due to out of boundary labels lookup.

### Version 2.7.1 (2022-07-23)

* Fix incorrect newlines produced by `log` and `asm` output formats on Windows;
* Fix a minor memory leak when a parser crashes;
* Overall stability and portability improvements.

### Version 2.7 (2021-04-27)

* Added support for multiple labels sharing the same offset for all input and output wrappers;

* `deb1` and `deb2` output formats:
	- Add `/favorLastLabels` option, which toggles choosing last labels when there are multiple labels at the same offset (first labels are preferred otherwise).

### Version 2.6 (2021-02-01)

* Implemented offset masks support for all the input wrappers; leave only lower 24-bits of offsets by default;
* Added `-mask` option to configure offset masking;
* Added `-in` and `-out` options as shortcuts for `-input` and `-output` respectively;
* Added STDIN and STDOUT support when processing input and output respectively.

* `asm68k_sym` input parser:
	- Added local labels support (local labels are produced when assembled with v+ option);
	- Fixed missing offset boundary and transformation logic (applied by `-range`, `-base` and `-mask` options);
	- Added `/localSign`, `/localJoin` and `/processLocals` options to configure local labels processing.
* `asm68k_lst` and `as_lst` input parsers:
	- Fixed a bug that prevented offsets >=$80000000 to be added due to incorrect signed boundary check;
	- When several labels occur on the same offset, use the last label met, not the first;
	- Track last global label name correctly (it previously didn't update the label when it was filtered via boundary or other checks).
* `deb1` output format:
	- Fix memory corruption when symbol map requires more than 64 memory blocks;
	- Explicitly limit symbols map to 64 blocks, display an error when overflow was about to occur.
* `deb2` output format:
	- Fix infinite loop when the full the last block id was 0xFFFF;
	- Limit symbols map to 256 blocks, display error if more blocks were requested.

### Version 2.5.2 (2020-08-09)

* Fix SEGFAULT when attempting to write inaccessible output file.
* Minor error handling improvements.

### Version 2.5.1 (2020-01-25)

* Fix displaying of certain error messages.

### Version 2.5 (2018-10-30)

* Optimized and improved `asm68k_lst` parser.
* Improved handling of conflicting command-line options.
* Fixed memory leaks on program termination (in both successful and failure states).
* Overall stability and error handling improvements.

### Version 2.1 (2018-07-08)

* Added `-toupper` and `-tolower` options to convert all the processed symbols to uppercase or lowercase accordingly. This helps to reduce size of symbol data in DEB1/DEB2 formats, as the compression takes advantage of it.
* Added new `log` input parser to support plain-text **.log**/**.txt** files as input.

### Version 2.0 (2018-01-14)

*This version was distributed with MD Debugger 2.0.*

Initial version 2.x release.
