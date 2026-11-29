# Reduced physical PE arrays (Part 1, weight stationary)

This is a separate hardware variant derived from the uploaded `masking/` directory.
It does not overwrite the original masking or baseline RTL. Copy `reduced_pe/`
into the repository root as a sibling of `masking/`.

## Input/output contract

The original text stimulus is unchanged: 32-bit activation words, eight 32-bit
weight words per kernel offset (nine files), 11-bit accumulation addresses,
and 128-bit output reference words. The three header lines are preserved.
Original channel 0 occupies the least significant nibble/lane. A mask is an
8-bit hexadecimal word, with bit 0 denoting original channel 0; 1 means retained.
The mask population must equal the compiled physical dimension. Default masks
retain the lowest `row` and `col` channels. Noncontiguous masks are supported.

The testbench (host/controller) selects original channels in increasing order,
compacts activation/weight input nibbles, skips deleted output-channel weight
words, and stores compact words in the reduced-width SRAM. The RTL itself
receives compact words, not the original full-width bus. On verification the
testbench scatters compact psums into the original eight output lanes, using
zero for removed channels. It independently computes the masked reference from
the original files and compares both pre-ReLU and post-ReLU values. The original
unpruned `out.txt` is checked only with all channels enabled. Use
`+CHECK_OUT_FILE` with a separately exported **pruned** 128-bit golden file.

Example: `INPUT_MASK=55`, `OUTPUT_MASK=AA` retain input channels 0,2,4,6 and
output channels 1,3,5,7. The array is physically 4x4, with 16 MACs.

## Run in WSL/Linux

Install Icarus Verilog if necessary (`sudo apt install iverilog`). From this
folder run the full regression (both included datasets, 18 cases):

```bash
bash part3/run_reduced_tests.sh
```

Set `DUMP_VCD=1` before the command to retain waveforms. Logs are written to
`reduced_results/`. For one 4x4 run:

```bash
iverilog -g2012 -Wall -s core_tb -Pcore_tb.row=4 -Pcore_tb.col=4 \
    -o reduced.vvp -f filelist part3/core_tb.v
(cd part4_actual && vvp ../reduced.vvp +INPUT_MASK=55 +OUTPUT_MASK=AA +NO_VCD)
```

For 1x1, replace both `=4` parameters with `=1` and use single-bit masks,
for example `+INPUT_MASK=80 +OUTPUT_MASK=01`. Rectangular arrays are also
supported, from 1 to 8 lanes in each dimension. To check mapping alone:

```bash
python3 part3/check_compact_mapping.py
```

## RTL changes

- `mac_array.v`: replace negative-width-prone instruction concatenation with
  a shift and insertion, allowing a single row.
- `l0.v`: parameterize FIFO-full index and read-enable shift/reset.
- `ofifo.v`: parameterize FIFO-full index.
- `sram_32b_w2048.v`, `sram_128b_w2048.v`: add DATA_WIDTH parameter (original defaults retained).
- `core.v`: configure SRAM widths from physical rows/columns.
- `core_tb.v`: separate original stimulus dimensions from physical PE dimensions,
  compact inputs and weight words, compare expanded outputs to independent
  original-index reference, validate masks, retain original execution/SFP sequence.
- `corelet_fixed.v`: synthesis wrappers with fixed physical dimensions and all
  physical lane enables tied high. `corelet`, `mac_row`, `mac_tile`, `mac`,
  `sfp`, and FIFO internals otherwise remain unchanged.

## Quartus

Add `corelet_fixed.v`, `corelet.v`, `mac_array.v`, `mac_row.v`, `mac_tile.v`,
`mac.v`, `l0.v`, `ofifo.v`, `fifo_depth64.v`, and `sfp.v` from `netlists/`.
Select `corelet_8x8`, `corelet_4x4`, `corelet_2x2`, or `corelet_1x1` as top-level
entity and use the same device, timing constraints and activity settings for
comparisons. These wrappers synthesize the corelet only, not testbench or SRAM.
The instruction interface remains 34 bits. Physical data widths are rows*4 and
columns*16. The wrappers omit runtime mask inputs because all instantiated PEs
are active; use the same wrapper approach for the 8x8 baseline.

## Scope and verification status

- Part 1 only: unsigned 4-bit activations, signed 4-bit weights, 16-bit psums,
  nine kernel offsets. No changes to Part 2 differential-frame processing.
- Stimulus compatibility means the testbench accepts the original file format;
  a physical FPGA host must perform equivalent channel packing. Host mapping
  logic/cost is not included in corelet synthesis.
- Assumes global input/output channel pruning (one shared mask across all nine
  offsets). It does not infer masks from zeros or exploit arbitrary sparse
  weights or per-offset pruning, and cannot execute zero-channel layers.
- Existing 64-entry FIFO depth, SRAM addresses, spatial dimensions, and pipeline
  scheduling are retained. The regression covers the two original 36-input,
  16-output-position fixtures. Larger spatial layers need separate scheduling.
- Software channel compaction and expanded reference checks passed all 18 cases
  (see mapping_check.log). RTL compilation/simulation and FPGA synthesis have
  NOT been run: no Verilog simulator or Quartus is installed in the environment.
  Run the supplied regression before using the design for measurements.
