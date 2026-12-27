; ===============================================================
; ---------------------------------------------------------------
; Constants
; ---------------------------------------------------------------

; ----------------------------
; Arguments formatting flags
; ----------------------------

; General arguments format flags
_f_hex		equ		$80			; flag to display as hexadecimal number
#ifdef BUNDLE-AXM68K
## For AXM68K compatibility, we replace "dec" with "deci"
_f_deci		equ		$90			; flag to display as decimal number
#else
_f_dec		equ		$90			; flag to display as decimal number
#endif
_f_bin		equ		$A0			; flag to display as binary number
_f_sym		equ		$B0			; flag to display as symbol (treat as offset, decode into symbol +displacement, if present)
_f_symdisp	equ		$C0			; flag to display as symbol's displacement alone (DO NOT USE, unless complex formatting is required, see notes below)
_f_str		equ		$D0			; flag to display as string (treat as offset, insert string from that offset)

	if DEBUGGER__LEGACY_FSTRING_CONSTANTS
hex		equ		$80				; flag to display as hexadecimal number
#ifdef BUNDLE-AXM68K
deci	equ		$90				; flag to display as decimal number
#else
dec		equ		$90				; flag to display as decimal number
#endif
bin		equ		$A0				; flag to display as binary number
sym		equ		$B0				; flag to display as symbol (treat as offset, decode into symbol +displacement, if present)
symdisp	equ		$C0				; flag to display as symbol's displacement alone (DO NOT USE, unless complex formatting is required, see notes below)
str		equ		$D0				; flag to display as string (treat as offset, insert string from that offset)
	endif

; NOTES:
;	* By default, the "sym" flag displays both symbol and displacement (e.g.: "Map_Sonic+$2E")
;		In case, you need a different formatting for the displacement part (different text color and such),
;		use "sym|split", so the displacement won't be displayed until symdisp is met
;	* The "symdisp" can only be used after the "sym|split" instance, which decodes offset, otherwise, it'll
;		display a garbage offset.
#ifdef BUNDLE-AXM68K
;	* No other argument format flags (hex, deci, bin, str) are allowed between "sym|split" and "symdisp",
#else
;	* No other argument format flags (hex, dec, bin, str) are allowed between "sym|split" and "symdisp",
#endif
;		otherwise, the "symdisp" results are undefined.
;	* When using "str" flag, the argument should point to string offset that will be inserted.
;		Arguments format flags CAN NOT be used in the string (as no arguments are meant to be here),
;		only console control flags (see below).


; Additional flags ...
#ifdef BUNDLE-AXM68K
; ... for number formatters (hex, deci, bin)
#else
; ... for number formatters (hex, dec, bin)
#endif
_f_signed	equ		8			; treat number as signed (display + or - before the number depending on sign)

; ... for symbol formatter (sym)
_f_split	equ		8			; DO NOT write displacement (if present), skip and wait for "symdisp" flag to write it later (optional)
_f_forced	equ		4			; display "<unknown>" if symbol was not found, otherwise, plain offset is displayed by the displacement formatter

; ... for symbol displacement formatter (symdisp)
_f_weak	equ		8			; DO NOT write plain offset if symbol is displayed as "<unknown>"

; Argument type flags:
; - DO NOT USE in formatted strings processed by macros, as these are included automatically
; - ONLY USE when writting down strings manually with DC.B
_f_byte	equ		0
_f_word	equ		1
_f_long	equ		3

	if DEBUGGER__LEGACY_FSTRING_CONSTANTS
signed		equ		8
split		equ		8
forced		equ		4
weak		equ		8
byte		equ		0
word		equ		1
long		equ		3
	endif

; -----------------------
; Console control flags
; -----------------------

; Plain control flags: no arguments following
_f_endl	equ		$E0			; "End of line": flag for line break
_f_cr		equ		$E6			; "Carriage return": jump to the beginning of the line
_f_pal0	equ		$E8			; use palette line #0
_f_pal1	equ		$EA			; use palette line #1
_f_pal2	equ		$EC			; use palette line #2
_f_pal3	equ		$EE			; use palette line #3

	if DEBUGGER__LEGACY_FSTRING_CONSTANTS
endl	equ		$E0				; "End of line": flag for line break
cr		equ		$E6				; "Carriage return": jump to the beginning of the line
pal0	equ		$E8				; use palette line #0
pal1	equ		$EA				; use palette line #1
pal2	equ		$EC				; use palette line #2
pal3	equ		$EE				; use palette line #3
	endif

; Parametrized control flags: followed by 1-byte argument
_f_setw		equ		$F0			; set line width: number of characters before automatic line break
_f_setoff	equ		$F4			; set tile offset: lower byte of base pattern, which points to tile index of ASCII character 00
_f_setpat	equ		$F8			; set tile pattern: high byte of base pattern, which determines palette flags and $100-tile section id
_f_setx		equ		$FA			; set x-position

	if DEBUGGER__LEGACY_FSTRING_CONSTANTS
setw	equ		$F0				; set line width: number of characters before automatic line break
setoff	equ		$F4				; set tile offset: lower byte of base pattern, which points to tile index of ASCII character 00
setpat	equ		$F8				; set tile pattern: high byte of base pattern, which determines palette flags and $100-tile section id
setx	equ		$FA				; set x-position
	endif

; -----------------------------
; Error handler control flags
; -----------------------------

; Screen appearence flags
_eh_address_error	equ	$01		; use for address and bus errors only (tells error handler to display additional "Address" field)
_eh_show_sr_usp		equ	$02		; displays SR and USP registers content on error screen
_eh_hide_caller		equ	$04		; don't guess and print caller in the header (in SGDK and C/C++ projects naive caller detection isn't reliable)

; Advanced execution flags
; WARNING! For experts only, DO NOT USE them unless you know what you're doing
_eh_return			equ	$20
_eh_enter_console	equ	$40
_eh_align_offset	equ	$80
