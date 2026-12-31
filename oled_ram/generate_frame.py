"""Generate a 128x32 OLED frame for the Vivado BRAM test. Requires Python 3."""

from pathlib import Path

# Edit these four lines, then run: python3 oled_ram/generate_frame.py
#MAX you get are 4 lines
# Each line fits 21 characters. Use "" for a blank page.
LINES = [
    "MAC_SRC:",
    "",
    "MAC_DST:",
    "",
]

OUTPUT = Path(__file__).resolve().parent / "mem" / "display.mem"
WIDTH = 128
PAGES = 4
CHAR_WIDTH = 6  # Five columns and a blank column between characters.


#a key to convert each symbol into a byte
FONT = {
    " ": "0000000000", "!": "00005F0000", '"': "0007000700", "#": "147F147F14",
    "$": "242A7F2A12", "%": "2313086462", "&": "3649552250", "'": "0005030000",
    "(": "001C224100", ")": "0041221C00", "*": "14083E0814", "+": "08083E0808",
    ",": "0050300000", "-": "0808080808", ".": "0060600000", "/": "2010080402",
    "0": "3E4141413E", "1": "00427F4000", "2": "4261514946", "3": "2241494936",
    "4": "1814127F10", "5": "2745454539", "6": "3E49494930", "7": "0171090503",
    "8": "3649494936", "9": "064949493E", ":": "0036360000", ";": "0056360000",
    "<": "0814224100", "=": "1414141414", ">": "0041221408", "?": "0201510906",
    "@": "3E415D553E", "A": "7E0909097E", "B": "7F49494936", "C": "3E41414122",
    "D": "7F4141413E", "E": "7F49494941", "F": "7F09090901", "G": "3E4149497A",
    "H": "7F0808087F", "I": "00417F4100", "J": "2040413F01", "K": "7F08142241",
    "L": "7F40404040", "M": "7F020C027F", "N": "7F0408107F", "O": "3E4141413E",
    "P": "7F09090906", "Q": "3E4151215E", "R": "7F09192946", "S": "4649494931",
    "T": "01017F0101", "U": "3F4040403F", "V": "1F2040201F", "W": "7F2018207F",
    "X": "6314081463", "Y": "0304780403", "Z": "6151494543", "[": "007F414100",
    "\\": "0204081020", "]": "0041417F00", "^": "0402010204", "_": "4040404040",
    "`": "0001020400", "a": "2054545478", "b": "7F48444438", "c": "3844444420",
    "d": "384444487F", "e": "3854545418", "f": "087E090102", "g": "0C5252523E",
    "h": "7F08040478", "i": "00447D4000", "j": "2040443D00", "k": "7F10284400",
    "l": "00417F4000", "m": "7C04180478", "n": "7C08040478", "o": "3844444438",
    "p": "7C14141408", "q": "081414187C", "r": "7C08040408", "s": "4854545420",
    "t": "043F444020", "u": "3C4040207C", "v": "1C2040201C", "w": "3C4030403C",
    "x": "4428102844", "y": "0C5050503C", "z": "4464544C44", "{": "0008364100",
    "|": "00007F0000", "}": "0041360800", "~": "0804081008",
}



#this creates the mem address
def render(lines):
    if len(lines) > PAGES:
        raise ValueError(f"The display fits at most {PAGES} lines.")

    frame = bytearray(WIDTH * PAGES)
    for page, line in enumerate(lines):
        if len(line) > WIDTH // CHAR_WIDTH:
            raise ValueError(f"Line {page + 1} exceeds {WIDTH // CHAR_WIDTH} characters.")
        for column, char in enumerate(line):
            if char not in FONT:
                raise ValueError(f"Line {page + 1}, character {column + 1}: unsupported {char!r}")
            address = page * WIDTH + column * CHAR_WIDTH
            frame[address:address + 5] = bytes.fromhex(FONT[char])
    return frame


if __name__ == "__main__":
    try:
        frame = render(LINES)
    except ValueError as error:
        raise SystemExit(str(error))
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text("".join(f"{byte:02X}\n" for byte in frame), encoding="ascii")
    print(f"Wrote {len(frame)} bytes to {OUTPUT}")
