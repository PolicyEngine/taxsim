#!/usr/bin/env python3
"""Property check for tablki (src/00util.for), the interpolating table lookup.

tablki(table, n, y) selects the first threshold strictly above y. The table
holds the amount up to each threshold. For random rising, falling and mixed
tables with one to three trailing sentinels, check that by default:
- below table(1,1) the result is table(2,1);
- at each finite threshold but the last the result is that threshold's
  amount, approached from both sides, so nothing jumps;
- inside a band the result moves in a straight line from the amount below to
  the band's own amount, so it stays between the two and never rises in a
  falling table;
- at the last finite threshold the result steps to the first sentinel's
  amount, because an open-ended band has no width to interpolate over.
With option 88 the result is exactly table(2,k) in band k.

Usage: python3 tests/tablki_check.py   (needs gfortran, or FC)
"""
import math
import os
import random
import re
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FC = os.environ.get("FC", "gfortran")
# Same constants as tools/build.sh: double precision.
REAL8 = ("-fdefault-real-8", "-fdefault-double-8")

DRIVER = """\
      program tkchk
      implicit double precision (a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision tablki
      dimension t(2,9),d(255)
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
    # New York's single household credit (hhca). A residual credit here
    # can round to zero in the CSV even when the lookup is wrong.
    tables = [([5000, 6000, 7000, 20000, 25000, 28000, 1e20, 1e20, 1e20],
               [75, 60, 50, 45, 40, 20, 0, 0, 0])]
    for shape in ("rising", "falling", "mixed") * 40:
        n = rng.randint(2, 6)
        th = sorted(rng.sample(range(1000, 200000, 500), n))
        # Give each sentinel a distinct amount to catch use of the last slot.
        amt = [rng.random() for _ in range(n + 3)]
        if shape == "rising":
            amt.sort()
        elif shape == "falling":
            amt.sort(reverse=True)
        for count in (1, 2, 3):
            tables.append((th + [1e20] * count, amt[:n + count]))
    return tables


def points(th):
    """Return sorted incomes and, for each, its band (0-based index in th)."""
    n = th.index(1e20)
    ys = [th[0] - 100.0]
    for k in range(1, n):
        lo, hi = th[k - 1], th[k]
        ys += [math.nextafter(lo, 0), lo, math.nextafter(lo, math.inf),
               lo + 0.25 * (hi - lo), lo + 0.5 * (hi - lo),
               lo + 0.75 * (hi - lo), hi - 1e-6]
    ys += [math.nextafter(th[n - 1], 0), th[n - 1], th[n - 1] + 1, th[n - 1] + 100000]
    return [(y, next(k for k, t in enumerate(th) if y < t)) for y in ys]


def main():
    rng = random.Random(20261213)
    tables = make_tables(rng)
    with tempfile.TemporaryDirectory() as tmp:
        f = os.path.join(tmp, "tkchk.f")
        open(f, "w").write(DRIVER + "\n" + extract_tablki())
        exe = os.path.join(tmp, "tkchk")
        subprocess.run([FC, *REAL8, "-O0", "-w", "-o", exe, f], check=True)
        lines, cases = ["%d" % (2 * len(tables))], []
        for opt in (0, 1):
            for th, amt in tables:
                ys = points(th)
                lines.append("%d %d" % (len(th), opt))
                lines.append(" ".join("%r %r" % (a, b) for a, b in zip(th, amt)))
                lines.append("%d" % len(ys))
                lines += ["%r" % y for y, _ in ys]
                cases.append((opt, th, amt, ys))
        out = subprocess.run([exe], input="\n".join(lines) + "\n",
                             capture_output=True, text=True, check=True)
    vals = [float(v) for v in out.stdout.split()]
    if len(vals) != sum(len(ys) for _, _, _, ys in cases):
        sys.exit("tablki: unexpected number of lookup results")
    errors, failed, pos = [], set(), 0
    for opt, th, amt, ys in cases:
        got = vals[pos:pos + len(ys)]
        pos += len(ys)
        n = th.index(1e20)
        eps = 1e-12 * max(abs(a) for a in amt)

        def bad(msg):
            failed.add(id(th) * 2 + opt)
            errors.append("opt88=%d table=%s amounts=%s: %s" % (
                opt, th, [round(a, 4) for a in amt], msg))

        previous = None
        for (y, k), v in zip(ys, got):
            if opt or k in (0, n):
                # The first band, the open-ended one and option 88 are exact.
                if v != amt[k]:
                    bad("%r at %r, expected exactly %r" % (v, y, amt[k]))
            else:
                a, b = amt[k - 1], amt[k]
                expected = a + (y - th[k - 1]) / (th[k] - th[k - 1]) * (b - a)
                if y == th[k - 1] and v != a:
                    bad("%r at the threshold %r, expected %r" % (v, y, a))
                if abs(v - expected) > eps:
                    bad("band %d at %r: %r, expected %r" % (k + 1, y, v, expected))
                if not min(a, b) - eps <= v <= max(a, b) + eps:
                    bad("%r at %r is outside %r to %r" % (v, y, a, b))
            # Adjacent doubles on either side of a threshold, except the
            # last one, give the same amount.
            if not opt and previous is not None and previous[0] == k - 1 < n - 1:
                if abs(v - previous[1]) > eps:
                    bad("jumps from %r to %r at %r" % (previous[1], v, th[k - 1]))
            previous = k, v
    if errors:
        print("tablki: %d of %d tables fail" % (len(failed), len(cases)))
        for e in errors[:10]:
            print("  " + e)
        sys.exit(1)
    print("tablki: %d tables pass (%d with option 88)" % (len(cases), len(tables)))


if __name__ == "__main__":
    main()
