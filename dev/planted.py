"""Faults of the second reader. Each is a small edit of a copy of src/ (b* edit something else)."""
from pathlib import Path
def sub(f, old, new, nth=0, base='src'):
    def do(d):
        p = d / base / f; t = p.read_bytes().decode('latin-1').split('\n'); k = [i for i, l in enumerate(t) if l.rstrip() == old]
        if len(k) <= nth: raise SystemExit(f'{f}: no line {old!r}')
        t[k[nth]] = new; p.write_bytes('\n'.join(t).encode('latin-1'))
    return do
def both(*F): return lambda d: [f(d) for f in F]
X = {}
def add(k, what, edit): X[k] = (what, edit)
OH = '      implicit double precision (A-H,O-Z)'
add('p00-clean', 'no fault', lambda d: None)
add('p01-no-dep18', 'numlt: the count under 19 is never set when the header has no dep18', sub('numlt.for', '            n18=merge(d(203),d(8),has18)', '            if(has18) n18=int(d(203))'))
add('p02-no-sui', "splitagi: the spouse's half of the unemployment pay is never set when the header has no sui", sub('splitagi.for', '             sui=ui/2d0', ''))
add('p03-all-states', "Oregon sets option 27, so in a row with state -1 the states after Oregon get another answer than alone", sub('38or.for', 'c     extnd(27)=extnd27', '      extnd(27)=1d0'))
add('p04-idaho-cents', 'tcalc: the Idaho 1977 rounding (common /idround/) is not reset for each return', sub('tcalc.for', '      if(fdiff.eq.0d0) resid=0d0', ''))
add('p05-mtr-57', 'After a row with mtr 57 the increment stays in slot 57 for every later row', both(sub('taxsim.for', '         data(mtr) = datmtr', '         if(mtr.ne.57) data(mtr) = datmtr', 1)))
add('p06-slots-254-255', 'nlaw clears slots 1 to 253 of common /newshr/ instead of 1 to 255', sub('nlaw.for', '      do 1 i=1,255', '      do 1 i=1,253'))
add('p07-nj-retoth', 'New Jersey: the other retirement income exclusion is never set under 62', sub('31nj77.for', '      retoth=0d0', ''))
add('p07b-nj-rescr', 'New Jersey: a credit that is always 0 is never set', sub('31nj77.for', '      rescr=0d0', ''))
add('p08-nlaw-sales', 'nlaw: the sales tax of a direct federal calculation is never set', sub('nlaw.for', '      sales=0d0', ''))
add('p09-logical-function', "Hawaii: the result of the renter test isn't set for low rent", sub('12hi.for', '      hirentok=.false.', ''))
add('p10-real-function', "Maine: the result of the minimum tax function isn't set without income", sub('20me.for', '      meminimum=0d0', ''))
add('p12-character', 'out: the text for taxsimid is never set', sub('out.for', '      x1=" "', ''))
add('p13-table', 'Missouri: the top rate of 2018 stays in the table for the earlier years', sub('26mo.for', '         motab(2,10)=6.0d0', '         continue'))
add('p14-idtl', 'A row with idtl 0 keeps the idtl of the row before', sub('taxsim.for', '      idtl = int(x(33))', '      if(x(33).ne.0d0) idtl = int(x(33))'))
add('p15-option-table', "Option 46 raises the 2020 top rates in the common table, not in a copy", sub('tax01.for', '             tmrtab(8+8*j) = tmrtab(8+8*j) + extnd(46)', '             tmrtab(8+8*j) = tmrtab(8+8*j) + extnd(46)\n             if(lawyr.eq.2020) tmr20(8+8*j)=tmrtab(8+8*j)'))
add('p16-option-30', 'The switch that option 30 sets (common /mrhc/) is not reset', sub('taxsim.for', '      mrh=0', ''))
add('p18-header', "The header names siitax before fiitax", sub('out.for', "     &'taxsimid,year,state,fiitax,siitax,fica,frate,srate,ficar,tfica,'/", "     &'taxsimid,year,state,siitax,fiitax,fica,frate,srate,ficar,tfica,'/"))
add('p19-stray-line', 'An extra line of text comes after each Colorado row of 2005', sub('taxsim.for', '           call out', "           if(istate.eq.6.and.lawyr.eq.2005) write(*,*) 'debug',agiold\n           call out"))
add('p20-two-options', 'Arizona: the gain deduction is gone for every later row once a row had option 49=70 and option 88=1 together', both(
    sub('03az.for', '      cgded=cgfrac*max(0d0,d(70))', '      cgded=cgfrac*max(0d0,d(70))\n      if(int(extnd(49)).eq.70.and.extnd(88).eq.1d0) omit=.true.'),
    sub('03az.for', '      if(int(extnd(49)).eq.70) cgded=0d0', '      if(int(extnd(49)).eq.70.or.omit) cgded=0d0'),
    sub('03az.for', 'c A.R.S. 43-1022(22). Assume assets acquired after 2011.', '      logical, save :: omit=.false.')))
add('p21-first-row', 'Virginia: the marriage credit limit is taken from the first Virginia couple of the run', lambda d: first(d))
add('p22-slot-105', 'A return claimed by others (mstat 8) leaves its mark for the next row, if that row is a dependent-free couple of 1986 or before', sub('taxsim.for', '      data(105) = 0.', '      if(x(4).ne.2.or.x(7).ne.0.or.lawyr.gt.1986) data(105) = 0.'))
add('p23-second-pass', 'The change of wages from the last marginal pass stays in slots 85 and 86, so a state after it in the state loop starts from it', both(
    sub('taxsim.for', '         data(85) = data85', ''), sub('taxsim.for', '         data(86) = data86      '.rstrip(), '')))
add('p24-crlf', 'A row that ends in a carriage return (a Windows file) is skipped', sub('taxsim.for', '        csvrow=0d0', '        if(index(line,char(13)).gt.0) goto 100\n        csvrow=0d0'))
add('b1-trace-dies', 'The trace program stops at the first unset value from row 1000 on; and the Iowa 0/0 is back', both(
    sub('unset_trace.c', '    note(address);', '    if (xcom_[0] > 1000) _exit(3);\n    note(address);', base='tests'), sub('unset_trace.c', '#include <ucontext.h>', '#include <ucontext.h>\n#include <unistd.h>', base='tests'),
    sub('16ia.for', '            if(c(219)+c(220).gt.0d0)', '            continue'), sub('16ia.for', '     &         seihfrac=seih/(c(219)+c(220))', '            seihfrac=seih/(c(219)+c(220))')))
def first(d):
    p = d / 'src/47va.for'; b = p.read_bytes().decode('latin-1')
    old = '      spa=min(259d0,max(0d0,taxbc-(taxbig+taxles)))'
    assert b.count(old) == 1
    b = b.replace(old, old + '\n      if(top.lt.0d0) top=spa\n      spa=min(spa,max(top,250d0))').replace('      subroutine vaspouse(d,c,tab,agi,eldedt,eldeds,personal,\n     &                    taxinc,taxbc,rt,spa)\n      implicit double precision(a-h,o-z)', '      subroutine vaspouse(d,c,tab,agi,eldedt,eldeds,personal,\n     &                    taxinc,taxbc,rt,spa)\n      implicit double precision(a-h,o-z)\n      double precision, save :: top=-1d0')
    assert 'save :: top' in b; p.write_bytes(b.encode('latin-1'))
