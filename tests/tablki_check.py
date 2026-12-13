#!/usr/bin/env python3
"""Property check for tablki (src/00util.for), the interpolating table lookup.

tablki(table, n, y): table(1,k) are thresholds (table(1,n) > 1e19) and
table(2,k) the amount for y below table(1,k). By default it interpolates
inside each band; with option 88 it returns the step amount. For random
rising, falling and mixed tables this checks that:
- below table(1,1) the result is table(2,1), and from table(1,n-1) on it is table(2,n);
- inside band k (table(1,k-1) <= y < table(1,k), 1 < k < n) the result runs
  from table(2,k-1) at the lower threshold to table(2,k) at the upper one,
  stays between them, and never reverses direction;
- with option 88 the result is table(2,k) in band k.

Usage: python3 tests/tablki_check.py   (needs gfortran, or FC)
"""
import os, random, re, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FC = os.environ.get("FC", "gfortran")

DRIVER = """\
      program tkchk
      implicit double precision (a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision tablki
      dimension t(2,8),d(255)
      d=0d0
      extnd=0d0
      read(*,*) ntab
      do it=1,ntab
        read(*,*) n,iopt
        read(*,*) ((t(i,k),i=1,2),k=1,n)
        extnd(88)=iopt
        read(*,*) m
        do j=1,m
          read(*,*) y
          write(*,'(es26.17e3)') tablki(t,n,y,d)
        enddo
      enddo
      end
"""


def extract_tablki():
    src = open(os.path.join(ROOT, "src", "00util.for")).read().split("\n")
    start = next(i for i, l in enumerate(src)
                 if re.match(r"\s+double precision function tablki\(", l))
    end = next(i for i in range(start + 1, len(src))
               if re.match(r"\s+end\s*$", src[i]))
    return "\n".join(src[start:end + 1]) + "\n"


def make_tables(rng):
    tables = []
    for shape in ("rising", "falling", "mixed") * 40:
        n = rng.randint(3, 7)
        th = sorted(rng.sample(range(1000, 200000, 500), n - 1))
        th = [float(x) for x in th] + [1e20]
        if shape == "rising":
            amt = sorted(rng.uniform(0, 1) for _ in range(n))
        elif shape == "falling":
            amt = sorted((rng.uniform(0, 1) for _ in range(n)), reverse=True)
        else:
            amt = [rng.uniform(0, 1) for _ in range(n)]
        tables.append((th, amt))
    return tables


def points(th):
    n = len(th)
    ys = [th[0] - 100.0]
    for k in range(1, n - 1):           # band k+1 in Fortran numbering
        lo, hi = th[k - 1], th[k]
        ys += [lo, lo + 0.25 * (hi - lo), lo + 0.5 * (hi - lo),
               lo + 0.75 * (hi - lo), hi - 1e-6]
    ys += [th[n - 2], th[n - 2] + 1000.0]
    return ys


def main():
    rng = random.Random(20261213)
    tables = make_tables(rng)
    with tempfile.TemporaryDirectory() as tmp:
        f = os.path.join(tmp, "tkchk.f")
        open(f, "w").write(DRIVER + "\n" + extract_tablki())
        exe = os.path.join(tmp, "tkchk")
        subprocess.run([FC, "-O0", "-w", "-o", exe, f], check=True)
        lines, cases = ["%d" % (2 * len(tables))], []
        for opt in (0, 1):
            for th, amt in tables:
                ys = points(th)
                lines.append("%d %d" % (len(th), opt))
                lines.append(" ".join("%r %r" % (a, b) for a, b in zip(th, amt)))
                lines.append("%d" % len(ys))
                lines += ["%r" % y for y in ys]
                cases.append((opt, th, amt, ys))
        out = subprocess.run([exe], input="\n".join(lines) + "\n",
                             capture_output=True, text=True, check=True)
    vals = [float(v) for v in out.stdout.split()]
    errors, failed, pos = [], set(), 0
    for opt, th, amt, ys in cases:
        got = vals[pos:pos + len(ys)]
        pos += len(ys)
        n = len(th)

        def bad(msg):
            failed.add(id(th) * 2 + opt)
            errors.append("opt88=%d table=%s amounts=%s: %s" % (
                opt, th[:-1], [round(a, 4) for a in amt], msg))

        if abs(got[0] - amt[0]) > 1e-12:
            bad("below the first threshold %r, expected %r" % (got[0], amt[0]))
        if abs(got[-2] - amt[-1]) > 1e-12 or abs(got[-1] - amt[-1]) > 1e-12:
            bad("last band: %r, %r, expected %r" % (got[-2], got[-1], amt[-1]))
        i = 1
        for k in range(1, n - 1):
            band = got[i:i + 5]
            i += 5
            a, b = amt[k - 1], amt[k]
            if opt:
                if any(abs(v - b) > 1e-12 for v in band):
                    bad("band %d with option 88: %s, expected %r" % (k + 1, band, b))
                continue
            if abs(band[0] - a) > 1e-9 or abs(band[-1] - b) > 1e-6:
                bad("band %d runs %r..%r, expected %r..%r" % (
                    k + 1, band[0], band[-1], a, b))
            lo, hi = min(a, b), max(a, b)
            if any(v < lo - 1e-12 or v > hi + 1e-12 for v in band):
                bad("band %d leaves [%r, %r]: %s" % (k + 1, lo, hi, band))
            steps = [y - x for x, y in zip(band, band[1:])]
            if any(s * (b - a) < -1e-12 for s in steps):
                bad("band %d reverses direction: %s" % (k + 1, band))
    if errors:
        print("tablki: %d of %d tables fail" % (len(failed), len(cases)))
        for e in errors[:10]:
            print("  " + e)
        sys.exit(1)
    print("tablki: %d tables pass (%d with option 88)" % (len(cases), len(tables)))


if __name__ == "__main__":
    main()
