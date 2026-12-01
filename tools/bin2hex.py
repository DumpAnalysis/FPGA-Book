"""Convert a flat little-endian RV32 image into 256 memory words."""
from pathlib import Path
import sys

def image(data):
    if not data or len(data) > 1024:
        raise ValueError("expected a nonempty image of at most 1024 bytes")
    data = data.ljust(1024, b"\0")
    return "".join(f"{int.from_bytes(data[i:i+4], 'little'):08x}\n"
                   for i in range(0, len(data), 4))

if __name__ == "__main__":
    Path(sys.argv[2]).write_text(image(Path(sys.argv[1]).read_bytes()), encoding="ascii")
