import os
import sys
import getpass

ESC = "\x1b"

# ---------- colors ----------

def mix(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))

def make_palette(base):
    """7 shades from light to dark, derived from one base color."""
    light = mix(base, (255, 255, 255), 0.5)
    dark = tuple(round(c * 0.45) for c in base)
    return [mix(light, dark, i / 6) for i in range(7)]

# your purple, exactly as in your config (index 0 = "1", index 6 = "7")
PURPLE = [
    (200, 198, 231), (167, 166, 217), (146, 144, 208), (126, 124, 198),
    (106, 105, 176), (89, 88, 151), (72, 72, 122),
]

# distro ID (from /etc/os-release) -> base color
DISTRO_BASE = {
    "arch":          (23, 147, 209),
    "opensuse-tumbleweed": (115, 186, 37),
    "opensuse-leap": (115, 186, 37),
    "opensuse":      (115, 186, 37),
    "fedora":        (81, 162, 218),
    "debian":        (215, 10, 83),
    "ubuntu":        (233, 84, 32),
    "alpine":        (13, 89, 127),
}

def c(rgb):
    """Bold truecolor escape, wrapped so zsh doesn't count it as visible width."""
    return "%{" + f"{ESC}[1;38;2;{rgb[0]};{rgb[1]};{rgb[2]}m" + "%}"

RESET = "%{" + f"{ESC}[0m" + "%}"

# ---------- environment detection ----------

def distro_id():
    try:
        with open("/etc/os-release") as f:
            for line in f:
                if line.startswith("ID="):
                    return line.strip().split("=", 1)[1].strip('"')
    except OSError:
        pass
    return ""

def in_distrobox():
    return bool(os.environ.get("CONTAINER_ID")) or os.path.exists("/run/.containerenv")

# ---------- path shortening (your dir_abbrev logic) ----------

def shorten(s):
    return s[:2] if s.startswith(".") else s[:1]

def home_candidates():
    """Every way the home directory might be spelled (Silverblue: /home -> /var/home)."""
    user = getpass.getuser()
    cands = set()
    home = os.environ.get("HOME") or os.path.expanduser("~")
    if home:
        cands.add(home.rstrip("/"))
        cands.add(os.path.realpath(home).rstrip("/"))
    cands.add(f"/home/{user}")
    cands.add(f"/var/home/{user}")
    cands.discard("")
    # longest first so the most specific match wins
    return sorted(cands, key=len, reverse=True)

def dir_abbrev(path):
    path = path.rstrip("/") or "/"
    prefix = ""

    for h in home_candidates():
        if path == h or path.startswith(h + "/"):
            prefix = "~"
            path = path[len(h):]
            break

    parts = [p for p in path.split("/") if p]

    if not parts:
        return prefix or "/"

    new = prefix
    for p in parts[:-1]:
        new += "/" + shorten(p)
    new += "/" + parts[-1]
    return new

# ---------- build prompt ----------

def main():
    cwd = sys.argv[1] if len(sys.argv) > 1 else os.getcwd()

    boxed = in_distrobox()
    if boxed:
        base = DISTRO_BASE.get(distro_id())
        pal = make_palette(base) if base else make_palette((150, 150, 150))
    else:
        pal = PURPLE

    out = ""

    # venv
    venv = os.environ.get("VIRTUAL_ENV")
    if venv:
        out += c(pal[4]) + f"({os.path.basename(venv)}) "

    # distrobox tag
    if boxed:
        name = os.environ.get("CONTAINER_ID", "box")
        out += c(pal[0]) + f"[⬢ {name}] "

    # user@host
    out += c(pal[1]) + "%n" + c(pal[3]) + "@%m "

    # path (escape % so zsh doesn't expand it)
    out += c(pal[2]) + dir_abbrev(cwd).replace("%", "%%") + " "

    # prompt char
    out += c(pal[0]) + ">" + RESET + " "

    print(out, end="")

main()
