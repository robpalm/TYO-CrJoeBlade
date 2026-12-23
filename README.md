# Joe Blade Intro

**The Young Ones · Fenzie · March 1988**

A restoration of the standalone Amiga intro distributed with Joe Blade. The original intro, not the commercial game, is preserved here.

![Refined version running in Copperline](assets/preview/refined-a500.png)

## History

The original scroller identifies Fenzie of The Young Ones and dates the release to 5 March. [Janeway's Fenzie entry](https://janeway.exotica.org.uk/author.php?id=5806) dates the production to March 1988. Robert Palmqvist (Fenzie) confirms that Lorien created all the graphics for the intro.

The scroller also announces the group's demo competition. Entries were to run from CLI on both 512 KB and expanded machines, fit within 200 KB on disk and preferably contain original music.

## Original and Refined

- **Original**: the exact archived `original/TYO-CrJoeBlade.dms`, a SABB-packed Amiga HUNK executable despite the filename extension.
- **Refined**: readable, relocatable Motorola 68000 source, producing `build/TYO-CrJoeBlade-2026` and a bootable ADF.

The archive is untouched. The production's original effects, palette, font, scrolltext and music are retained; the original packing and absolute memory layout are not required by the refined build.

## Demo structure

The intro reveals a large The Young Ones logo using a randomized dissolve. A generated Copperlist produces two repeating 14-step blue and orange gradients across 190 raster lines. Below it, a 32×28 two-plane font is shifted by the Blitter at four pixels per PAL frame. The original four-channel Soundtracker replay accompanies the scroll; the left mouse button starts a 120-frame scroll-out followed by a dissolve back to AmigaDOS.

## Technical challenges

The original unpacker expands 240 KiB to fixed Chip RAM addresses. The executable replaces the level-3 interrupt vector, writes CIA-A timer B for the dissolve and places the bitmap, Copperlist and replay in hardcoded RAM locations. The active scrolltext is at $5e50a; other surviving text fragments are not active.

See [restoration notes and memory map](analysis/baseline.md) for verified addresses and checksums.

## Refined implementation

- Graphics, Copperlist, scroller and replay use linker-relocated symbols rather than absolute RAM addresses.
- Chip DMA memory is allocated through HUNK CHIP sections by AmigaDOS.
- The display is acquired and restored with graphics.library, opened dynamically. The Blitter is explicitly owned, waited on and released.
- Audio is reserved through audio.device; occupied channels are not preempted. Owned DMA, interrupt and modulation settings are restored on exit.
- The original replay is called once per PAL frame instead of replacing the interrupt vector.
- The original dissolve geometry is preserved with a private LFSR instead of appropriating the system CIA timer. Exact random pixels and startup duration are not claimed identical.
- The visible scrolltext can be edited directly in `assets/scrolltext.txt`.

## Graphics and assets

[Logo preview](assets/preview/tyo-logo.png) · [Scroll font preview](assets/preview/scroll-font.png)

The 2-plane bitmap uses a 320×186 layout. A stylized **LORIEN** signature is visible across three otherwise unusual glyph positions ($3b–$3d) in the font sheet, consistent with the confirmed credit to Lorien. The 60 glyph positions are arranged in a 10×6 sheet of 32×28 pixels. Source assets and playback use the original plane data; the PNG previews use the original colours.

## Music

The recovered score is a legacy 15-instrument Soundtracker song named **bluesong**, with 31 order entries and 11 patterns. The original replay has been recovered as assembler with relocatable references.

- [Soundtracker module](assets/preview/bluesong.mod)
- [Recorded playback excerpt](assets/preview/bluesong-excerpt.wav)

The original text tentatively attributes the music to Blizzard (“I think!!”). Independent authorship has not been established.

## Build and run

The usual shared VS Code setup applies. Configure `amiga.baseDir` and the installed emulator/tool paths as for the other restorations.

- **Cmd+Shift+B** builds Refined with vasm and vlink.
- **Amiga: ADF Refined** builds a bootable disk.
- **Amiga: ADF Original** wraps the unchanged archive in a bootable disk.
- Choose **Copperline / Refined / A500 / KS1.3** to run directly, or its ADF variant to boot from disk.
- For A1000, load the Kickstart disk and swap to the demo ADF at the Workbench disk prompt.

Refined does not require the original archive, the private template repository or any unpacker at build time.

## Compatibility and verification

| Configuration | Result |
| --- | --- |
| A500, Kickstart 1.3, PAL, 512 KB Chip | ADF logo/scroll and music verified; direct launch returns to AmigaDOS |
| A1000, Kickstart 1.2, PAL, 512 KB Chip | ADF logo/scroll and music verified; left click returns to DOS 1.2 |
| Later Kickstarts or physical hardware | Not yet tested |

The steady logo matches the original screenshot pixel-for-pixel, and aligned audio windows correlate very closely. The initial dissolve pattern and sample phase need not be identical. See [analysis/baseline.md](analysis/baseline.md).

## Scrolltext

The historical text announces the Joe Blade release and The Young Ones' demo contest. A formatted reading copy is available in [docs/original-scrolltext.txt](docs/original-scrolltext.txt). The edit-friendly build text is [assets/scrolltext.txt](assets/scrolltext.txt) (the original uppercase font encoding); the reading copy omits the historical telephone number.

## Credits

- **Code and text:** Fenzie (Robert Palmqvist), The Young Ones.
- **Graphics:** Lorien (all graphics, including the logo and scroll font), confirmed by Fenzie.
- **Music:** `bluesong`, tentatively attributed to Blizzard in the original scroller.
- Thanks to the contemporary Amiga scene and everyone who preserved the original binary.

## Preservation

The original archive remains unchanged (74,044 bytes; SHA-256 `378db3d5cc0212085125f53fd5af3776823bf1ee0fd66c6d92f728cf0b0d52ae`). This repository documents the intro and its restoration, not the associated commercial game. Original graphics, music and other historical material remain credited to their respective creators.
