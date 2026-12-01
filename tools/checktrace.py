"""Reference for the seven opcodes used by bringup.S. Compare an RVFI CSV prefix."""
import csv
from pathlib import Path
import sys

MASK = 0xffffffff
def signed(value, width):
    return (value ^ (1 << (width - 1))) - (1 << (width - 1))

def reference(words):
    regs, memory, pc = [0] * 32, list(words), 0
    for order in range(2000):
        if pc % 4 or not 0 <= pc < 1024:
            raise ValueError(f"bad model PC {pc:#x}")
        insn = memory[pc // 4]
        op = insn & 127
        rd, rs1, rs2 = (insn >> 7) & 31, (insn >> 15) & 31, (insn >> 20) & 31
        f3, nxt, value = (insn >> 12) & 7, pc + 4, 0
        if op == 0x37: value = insn & 0xfffff000
        elif op == 0x13 and f3 == 0: value = regs[rs1] + signed(insn >> 20,12)
        elif op == 0x33 and f3 == 0 and insn >> 25 == 0: value = regs[rs1] + regs[rs2]
        elif op == 0x63 and f3 == 1:
            offset = ((insn >> 31) << 12) | (((insn >> 7) & 1) << 11)
            offset |= (((insn >> 25) & 63) << 5) | (((insn >> 8) & 15) << 1)
            if regs[rs1] != regs[rs2]: nxt = pc + signed(offset,13)
            rd = 0
        elif op == 0x23 and f3 == 2:
            imm = ((insn >> 25) << 5) | ((insn >> 7) & 31)
            address = (regs[rs1] + signed(imm,12)) & MASK
            if address < 1024 and address % 4 == 0: memory[address // 4] = regs[rs2]
            elif address not in (0x10000000,0x10000004): raise ValueError("unknown store")
            rd = 0
        elif op == 0x03 and f3 == 2:
            address = (regs[rs1] + signed(insn >> 20,12)) & MASK
            if address >= 1024 or address % 4: raise ValueError("unknown load")
            value = memory[address // 4]
        elif insn == 0x0000006f: nxt = pc  # demonstrator's terminal JAL x0,0
        else: raise ValueError(f"unknown instruction {insn:08x} at {pc:08x}")
        value &= MASK
        if rd: regs[rd] = value
        yield order, pc, insn, rd, value if rd else 0
        pc = nxt & MASK

def compare(csv_path, image_path):
    words = [int(s,16) for s in Path(image_path).read_text().split()]
    rows = list(csv.DictReader(Path(csv_path).read_text().splitlines()))
    if not rows: raise ValueError("retirement trace is empty")
    expected = reference(words)
    last = None
    for row in rows:
        want = next(expected)
        rd = int(row["rd"])
        got = (int(row["order"]), int(row["pc"],16), int(row["insn"],16), rd,
               int(row["wdata"],16) if rd else 0)
        if got != want:
            fields = ("order", "pc", "insn", "rd", "wdata")
            differences = [f"{field} expected 0x{a:08x}, observed 0x{b:08x}"
                           for field, a, b in zip(fields, want, got) if a != b]
            raise ValueError(f"first divergence at order {want[0]}, PC 0x{want[1]:08x}: "
                             + "; ".join(differences))
        last = got
    if last[1] != 0x40: raise ValueError("trace ended before the terminal loop")
    return len(rows)

if __name__ == "__main__":
    root = Path(__file__).resolve().parents[1]
    try:
        n = compare(sys.argv[1], root / "firmware/bringup.hex")
    except (OSError, ValueError) as error:
        sys.exit(f"FAIL trace {error}")
    print(f"PASS trace {n} retirement records")
