# Joe Blade Intro: restoration notes

- Original `original/TYO-CrJoeBlade.dms` (74,044 bytes), SHA-256 `378db3d5cc0212085125f53fd5af3776823bf1ee0fd66c6d92f728cf0b0d52ae`.
- Amiga HUNK executable, not a DMS archive. CODE 73,984 bytes, zero RELOC32 entries; BSS 4 bytes.
- SABB payload: 245,760 bytes at $40000–$7bfff; entry $5e000. Existing Arvika Demo 2 decoder verified the embedded checksum. Payload SHA-256 `4c873c43e20abc68c09cea289be33b76b5508dec5a5b4bcdd3fcc875f245f836`.
- The generic toolkit reports unsupported multi-HUNK input; this is a tool limitation, not corruption.

## Memory map

| Original range | Content |
| --- | --- |
| $40030–$40499 | Soundtracker instrument init, start/stop, tick, effects and DMA |
| $4049a–$4053d | Four channel records, sample pointers, replay state |
| $4053e–$40587 | Period table and adjacent original bytes |
| $40588–$508e7 | 66,400 bytes of instrument sample data |
| $508e8–$5373f | Legacy 15-instrument Soundtracker song header + 11 patterns (31 order entries) |
| $5e000–$5e509 | Demo entry, Copper construction, CIA-driven dissolve, scroller and teardown |
| $5e50a–$5eb93 | 1,674-byte active scrolltext, terminated by $ff |
| $60000–$63fff | Logo bitmap asset (2 planes, 320×186, plane separation $1d10, historical padding) |
| $66000–$69fff | Original logo working buffer |
| $6c000–$6f47f | 2-plane scroll font (320×168, 60 glyph positions of 32×28 pixels) |
| $73800 / $74600 | Original two scroll plane working areas |
| $77000 | Generated Copperlist |

Other text survives after the active $ff terminator and is not included in the running scroller. In particular there is a separate badminton anecdote, not part of the active text.

## Validation

Copperline A500 PAL Kickstart 1.3, 512 KiB Chip RAM: original boot and refined ADF boot reach the logo and animated scroll. Stable logo region (top 390 rows of the 716×540 screenshot) matches exactly at pixel level. Refined direct launch returned zero at 23.442s, after a click at 20s. Nine half-second left-channel audio windows from 22–30 seconds of the refined ADF capture align with the original at 1.68227–1.68229 seconds lag and normalized correlation 0.9874–0.9927. The startup delay differs; this is not sample-exact audio validation. The timer-driven dissolve retains the same count and geometry of sweeps using a private LFSR. Exact random pixels are not preserved. A1000 PAL Kickstart 1.2: ADF inserted after the Kickstart disk loaded, logo/scroll captured at 85 seconds, then DOS 1.2 prompt captured at 94 seconds following a click at 85. Stable logo region matches the A500 pixel-for-pixel. Six aligned half-second left-channel audio windows from 22–27s of the A500 capture match A1000 playback at 38.12315–38.12320 seconds lag, correlations 0.9951–0.9980. No real hardware validation.

## Reproduce the original analysis

```sh
python3 tools/init-demo.py
python3 tools/analyze-demo.py
mkdir -p analysis/generated/sabb
python3 ../TYO-Arvika-Demo2/tools/unpack.py original/TYO-CrJoeBlade.dms analysis/generated/sabb/payload.raw
ira -BINARY '-OFFSET=$40000' -A analysis/generated/sabb/payload.raw analysis/generated/sabb/disassembly.asm
```

The sibling repo is only an optional analysis helper. All refined build inputs are in this repository.
