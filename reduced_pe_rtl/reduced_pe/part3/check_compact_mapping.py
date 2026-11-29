#!/usr/bin/env python3
"""Check packed channel compaction against the original masked integer reference.
This checks the host mapping, not Verilog timing or RTL compilation.
"""
from pathlib import Path
from mask_reference import read_words, convolve, signed4

ROOT = Path(__file__).resolve().parents[1]
CASES = [(0xff,0xff),(0x55,0xaa),(0x0f,0xf0),(0x81,0x24),
         (0x80,0x01),(0x01,0x80),(0x55,0x81),(0x08,0xff),(0xff,0x40)]

def select(word, lanes):
    return sum(((word >> (4*old)) & 15) << (4*new)
               for new, old in enumerate(lanes))

for dataset in ('part4','part4_actual'):
    d = ROOT/dataset
    x = read_words(d/'activation_tile0.txt',32)
    w = [read_words(d/f'weight_itile0_otile0_kij{k}.txt',32) for k in range(9)]
    addr = read_words(d/'acc_address.txt',11,header=0)
    assert convolve(x,w,addr,255,255)[1] == read_words(d/'out.txt',128)
    for im,om in CASES:
        rows = [r for r in range(8) if im & (1<<r)]
        cols = [c for c in range(8) if om & (1<<c)]
        cx = [select(a,rows) for a in x]
        cw = [[select(kw[c],rows) for c in cols] for kw in w]
        raw, relu = [], []
        for p in range(len(addr)//9):
            vals = [0]*len(cols)
            for a in addr[p*9:p*9+9]:
                k,px = divmod(a,len(x))
                for c in range(len(cols)):
                    vals[c] += sum(((cx[px]>>(4*r))&15)*signed4((cw[k][c]>>(4*r))&15)
                                   for r in range(len(rows)))
            raw.append(sum((v&65535)<<(16*c) for v,c in zip(vals,cols)))
            relu.append(sum(max(v,0)<<(16*c) for v,c in zip(vals,cols)))
        assert (raw,relu) == convolve(x,w,addr,im,om)
        print(f'{dataset}: {len(rows)}x{len(cols)} masks {im:02X}/{om:02X}: {len(raw)} positions PASS (pre/post ReLU)')
print('All 18 software mapping checks passed; no RTL simulation performed.')
