import subprocess


def ezrun(command) -> str:
    return subprocess.run(
        command, capture_output=True, text=True, shell=True,
        stdin=subprocess.DEVNULL, timeout=10,
    ).stdout

def fastrun(command: list) -> str:
    return subprocess.run(
        command, capture_output=True, text=True,
        stdin=subprocess.DEVNULL, timeout=10,
    ).stdout
