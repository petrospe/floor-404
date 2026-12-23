"""Generate the shared front elevation in rack-local millimetres. Python 3, stdlib only."""
import struct
import zlib
from pathlib import Path

SIZE = 2048
rows = [bytearray(bytes.fromhex("343c45") * SIZE) for _ in range(SIZE)]


def box(x, y, w, h, color):
    left, right = [round(1024 + t * .86) for t in (x, x + w)]
    top, bottom = [round(1960 - t * .86) for t in (y + h, y)]
    line = bytes.fromhex(color) * (right - left)
    for row in rows[top:bottom]:
        row[left*3:right*3] = line


def panel(x, y, w, h, color="424d57"):
    box(x, y, w, h, "0b1017")
    box(x+2, y+3, w-4, h-5, "79828a")
    box(x+2, y+3, w-4, h-7, color)


def vents(x, y, cols, count):
    for j in range(count):
        for i in range(cols):
            a, b = x + i*11 + (j % 2)*5, y + j*9
            box(a, b, 7, 6, "69747c")
            box(a, b+1, 7, 5, "101822")


def lamps(x, y, count):
    for i in range(count):
        a = x + i*21
        box(a, y, 15, 13, "090e14")
        box(a+3, y+3, 9, 7, ["35ff91", "37e990", "394548", "ff952a"][i % 4])


def ports(x, y, count):
    for i in range(count):
        a = x + i*34
        panel(a, y, 31, 26, "090e15")
        for t in range(6):
            box(a+7+t*3, y+16, 2, 6, "ba995a")
        box(a+11, y, 9, 6, "151a20")


# Left power cabinet, inset display and bank of breakers.
panel(-1130, 25, 719, 1775, "454e58")
panel(-1137, 1878, 734, 160, "202a34")
for i in range(4):
    x = -1065 + 154*i
    panel(x, 1910, 126, 96, "c1c6be")
    for j in range(11):
        box(x+13+j*10, 1979, 2, 12 if j%5 == 0 else 6, "303741")
    for j in range(36):
        box(x+54+(i-1)*j*.5, 1935+j, 3, 2, "202833")
    box(x+45, 1925, 36, 10, "333a43")
panel(-804, 1409, 323, 175, "10252d")
for i in range(5):
    box(-778, 1440+i*25, 245, 9, "263e43")
    box(-778, 1440+i*25, [140, 180, 95, 205, 168][i], 9, "67bbaa")
for i in range(3):
    x = -1060+i*200
    panel(x, 1100, 176, 236, "242d36")
    lamps(x+24, 1298, 6)
    for j in range(4):
        panel(x+16+37*j, 1152, 34, 118, "a4adb1")
        panel(x+19+37*j, 1200 if j!=2 else 1170, 28, 43, "16202b")
    box(x+19, 1120, 138, 12, "9aa3a7")
for y in (70, 680, 860):
    vents(-1074, y, 55, 13)
panel(-900, 310, 402, 151, "252c34")
ports(-868, 395, 10)
lamps(-869, 350, 8)
lamps(-964, 1620, 6)
vents(-1065, 1680, 54, 7)

# Centre chassis. Each face aligns with a separate shelf in the mesh.
for y, h in [(229,182), (437,182), (640,88), (737,87), (836,115), (1440,94)]:
    panel(-331, y, 609, h, "303a44")
    for x in [-316, 248]:
        for b in [y+13, y+h-26]:
            box(x, b, 12, 12, "abb5ba")
            box(x+2, b+5, 8, 2, "18232a")
    if h>150:
        for i in range(6):
            x = -290+i*89
            panel(x, y+13, 84, h-26, "19212b")
            vents(x+9, y+76, 6, 8)
            panel(x+10, y+44, 64, 23)
            lamps(x+11, y+22, 2)
    else:
        ports(-287, y+17, 10)
        lamps(-286, y+h-30, 8)
        vents(74, y+14, 14, (h-25)//9)
panel(-204, 951, 355, 493, "16202a")
for y in range(1080, 1410, 68):
    panel(-181, y, 305, 58)
    vents(-167, y+10, 18, 4)
    lamps(53, y+21, 3)
panel(-48, 951, 235, 107)
ports(-28, 981, 5)

# Right smoked door with recessed equipment and three rotary switches.
panel(364, 38, 548, 1490, "0c1821")
for i in range(14):
    y = 71+i*102
    panel(388, y, 495, 97, "1b2b35")
    for j in range(7):
        x = 405+j*59
        box(x, y+12, 54, 73, "0c161e")
        box(x+6, y+25, 42, 51, "21303b")
    if i%3 == 0:
        lamps(828, y+40, 2)
panel(952, 13, 201, 1540)
for y in (1206, 1330, 1458):
    panel(976, y-44, 84, 88, "1c2630")
    box(1013, y, 8, 29, "ccd2cd")
    lamps(1080, y, 2)
for y in (884, 959, 1034):
    panel(977, y, 148, 58, "7a8994")
    box(995, y+21, 80, 14, "202934")
    lamps(1095, y+21, 1)
vents(977, 92, 13, 62)
for x, w in [(-347, 642), (341, 798)]:
    panel(x, 1581, w, 76)
    vents(x+16, 1597, (w-140)//11, 5)
    lamps(x+w-106, 1612, 4)


def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag+data))


if __name__ == "__main__":
    header = struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0)
    pixels = zlib.compress(b"".join(bytes(1)+row for row in rows), 9)
    target = Path(__file__).resolve().parents[1] / "godot_project/models/blendkit/rack_front.png"
    target.write_bytes(bytes.fromhex("89504e470d0a1a0a") + chunk(b"IHDR", header)
                       + chunk(b"IDAT", pixels) + chunk(b"IEND", b""))
