# Changes:

## mac_tile_zg.v
- The og tile only zeroes the multiplier inputs of disabled PEs. The adder keeps receiving the changing psum (c_q) every cycle, so it keeps switching.
- mac_tile_zg also isolates the adder input and bypasses the MAC output whenever there's nothing to compute: a disabled PE, a zero weight, or a zero activation.

### In a nurshell:
1. Decide: skip = PE disabled, OR weight is zero (checked once at load), OR activation is zero (checked every cycle).
2. Silence: AND both MAC inputs (multiplier and adder) with ~skip, so the MAC logic stops switching.
3. Staying correct: when skipping, pass the incoming psum straight down (out_s = c_q), since adding 0 changes nothing

## l0_en.v
- The og L0 writes and reads all 8 row FIFOs every cycle, even for disabled input channels, so pruned rows keep moving data into the array.
- l0_en adds a row_enable input: a disabled row's FIFO is never written or read, and its output is forced to 0.
- Because the row's output is constant 0, every PE in that row sees a zero activation (skip = 1), and the a_q chain across the row stops switching too.

### In a nutshell:
1. Gate the FIFO: wr & row_enable[i], rd_en[i] & row_enable[i], so a disabled row's FIFO does nothing.
2. Zero the output: out[i] = fifo_out[i] & {bw{row_enable[i]}}, so the row feeds constant 0 into the array.
3. Staying correct: all PEs in a disabled row are already disabled, so feeding 0 changes nothing.

## ofifo_en.v
- The original OFIFO writes all 8 column FIFOs, even for disabled output channels (it stores a column of zeros).
- ofifo_en adds a col_enable input: a disabled column's FIFO is never written or read, and its output is forced to 0.
- o_valid ignores disabled columns, so an empty disabled FIFO never blocks the read (no deadlock, even when all columns are off).

### In a nutshell:
1. Gate the FIFO: wr[i] & col_enable[i], rd & col_enable[i], so a disabled column's FIFO does nothing.
2. Zero the output: out[i] = fifo_out[i] & {bw{col_enable[i]}}, which is the correct result for a pruned output channel.
3. Keep the handshake working: o_valid = &(~empty | ~col_enable), so only enabled columns must have data.