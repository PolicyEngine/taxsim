c Form 4952 investment income before expenses, 1987 onward.
c No election to tax net capital gain (1993+) or qualified
c dividends (2003+) at ordinary rates. No prior-year input
c for interest carried forward under section 163(d)(2).
      double precision function form4952income(d,lawyr,divo,fullcg)
      implicit none
      integer lawyr
      double precision d(255),divo,fullcg,divs,gain
c Remove taxsim's dividend offset before testing the limit.
      divs=max(0d0,d(12)-.001d0)
      if(lawyr.ge.2003) divs=divo
c Lines 4d-f. Long-term losses can absorb short-term gains,
c but a net loss cannot offset interest or dividends.
      gain=max(0d0,fullcg)
      if(lawyr.ge.1993) gain=max(0d0,min(d(68),fullcg))
      form4952income=max(0d0,d(14)+divs+gain)
      end

c Pre-1987 section 163(d). Use taxable dividends and interest
c after the exclusion (combined in 1981), and net short-term
c gain. Assume portfolio debt with no grandfathered terms.
      double precision function pre87income(d,divall,ints)
      implicit none
      double precision d(255),divall,ints
      pre87income=max(0d0,ints+max(0d0,divall-.001d0)
     &               +max(0d0,d(68))-d(63))
      end
