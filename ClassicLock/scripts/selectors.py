"""Find likely PC-relative selector references in SpringBoard 10B329 only."""
import re
import struct
import sys
from pathlib import Path

binary = Path(sys.argv[1]).read_bytes()
registers = {}
# This is a heuristic for MOVW/MOVT and ADD pc in Thumb code, not a full
# disassembler. Thumb PC is four bytes ahead, and this image starts at 0x1000.
pattern = re.compile(r'\s*([\da-f]+):.*?\t(movw|movt|add)\s+(r\d+), (#\d+|pc)')
for line in Path(sys.argv[2]).open():
    match = pattern.match(line)
    if not match:
        continue
    address, op, reg, operand = match.groups()
    if op == 'movw':
        registers[reg] = int(operand[1:])
    elif op == 'movt':
        registers[reg] = registers.get(reg, 0) + (int(operand[1:]) << 16)
    elif operand == 'pc':
        pointer = registers.pop(reg, 0) + int(address, 16) + 4
        if 0x214000 < pointer < 0x270000:
            target = struct.unpack_from('<I', binary, pointer - 0x1000)[0]
            if 0x1b319c <= target < 0x1e9743:
                start = target - 0x1000
                print(address, binary[start:start+120].split(b'\0', 1)[0].decode(errors='replace'))
