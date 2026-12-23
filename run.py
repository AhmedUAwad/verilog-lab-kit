"""Compile and test the labs with Icarus Verilog.

    python run.py              all labs
    python run.py counter alu  only these labs
"""
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
LABS = ["full_adder", "ripple_adder", "alu", "counter", "shift_register", "seq_detector"]


def tool(name):
    """Find a program on PATH, or in the usual Windows install folder."""
    path = shutil.which(name) or shutil.which(name, path=r"C:\iverilog\bin")
    if not path:
        sys.exit(f"{name} not found. Install Icarus Verilog and add it to PATH.")
    return path


def run(lab):
    """Return (passed, message) for one lab."""
    out = ROOT / "build" / f"{lab}.vvp"
    build = subprocess.run(
        [tool("iverilog"), "-g2005", "-Wall", "-y", str(ROOT / "rtl"), "-s", f"{lab}_tb",
         "-o", str(out), str(ROOT / "tb" / f"{lab}_tb.v")],
        capture_output=True, text=True, cwd=ROOT)
    if build.returncode:
        return False, build.stderr.strip()
    try:
        sim = subprocess.run([tool("vvp"), str(out)], capture_output=True, text=True,
                             cwd=ROOT, timeout=30)
    except subprocess.TimeoutExpired:
        return False, "simulation did not finish in 30 s"
    lines = [s for s in sim.stdout.splitlines() if "VCD info" not in s and "$finish" not in s]
    text = "\n".join(lines) or sim.stderr.strip()
    return bool(lines) and lines[-1].startswith("PASS"), text


def main(names):
    unknown = [n for n in names if n not in LABS]
    if unknown:
        sys.exit(f"Unknown lab: {', '.join(unknown)}. Choose from: {', '.join(LABS)}")
    (ROOT / "build").mkdir(exist_ok=True)
    failed = 0
    for lab in names or LABS:
        ok, message = run(lab)
        failed += not ok
        print(f"{'ok  ' if ok else 'FAIL'} {lab:<15} {message}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
