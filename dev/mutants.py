"""Remove one setting at a time and see which check notices."""
import subprocess, sys, os, json
OUT = sys.argv[1]
M = [("de-stdx", "src/08de77.for", "      stdx=0d0\n", ""),
     ("hi-credno", "src/12hi.for", "      credno = 0d0\n", ""),
     ("va-x14", "src/47va.for", "         x14 = 0.d0\n", ""),
     ("options-stay", "src/taxsim.for", "      extnd = run_extnd\n", ""),
     ("state-tax-stays", "src/tcalc2.for", "      d(50)=0.\n", ""),
     ("old-ages-stay", "src/taxsim.for", "      data(210) = x(37)\n", ""),
     ("saved-count", "src/numlt.for", "      numlt=0\n", "")]
for name, path, a, b in M:
    s = open(path, encoding="latin-1", newline="").read(); n = s.count(a)
    open(path, "w", encoding="latin-1", newline="").write(s.replace(a, b, 1))
    print("=====", name, "found", n, flush=True)
    subprocess.run("sh tools/build.sh build/taxsim", shell=True, env=dict(os.environ, FFLAGS="-O0 -w -static"), stdout=subprocess.DEVNULL)
    for t, k in (("row_order.py build/taxsim", "none.json"), ("unset_values.py", "none2.json")):
        p = subprocess.run(f"python3 tests/{t} --no-cases --rounds 1 --known {k}", shell=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        L = [l for l in p.stdout.splitlines() if l.startswith(("ROW ORDER", "UNSET", "FAULTY ROW", "No ", "DETAILED"))]
        print("--", t, "exit", p.returncode, len(L), flush=True); print("\n".join(x[:200] for x in L[:6]), flush=True)
    open(path, "w", encoding="latin-1", newline="").write(s)
