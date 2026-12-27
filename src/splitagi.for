
      subroutine splitagi(agi,exclh,excls,d,c,agit,agis)
c subroutine divides agi into agih and agiw.
c agi is what agi[ts] should sum to before exclusion
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common/xcom/x(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/uisplitc/uisplit
      common/uimoved/uimove
      logical uisplit,uiopen,older,senh,sens
      logical, save :: older0=.false.
      common/mtrstep/fdiff,mtr
      if(int(d(2)).eq.2) then
          seih = d(212)+d(211)+d(17)-d(216)
          seis = d(215)+d(214)+d(216)
          seitot = seih+seis
c Use the federal year even when option 79 shifts the state year.
c Keep each spouse's full Schedule SE deduction out of shared AGI.
c IRC 164(f) first reduced federal AGI in 1990.
          if(d(101).lt.1990.and..not.uiopen(d)) then
             secah = 0d0
             secas = 0d0
          elseif(d(101).eq.2011.or.d(101).eq.2012) then
             secah = c(251)
             secas = c(252)
          else
             secah = c(209)/2
             secas = c(210)/2
          endif
          if(uisplit) then 
             pui=d(82)-d(180)
             sui=d(180)
             ui=d(82)
          else
             ui=d(82)
             pui=ui/2d0
             sui=ui/2d0
          endif
          pension=d(20)+d(72)+c(79)
          if(d(205).ge.55.and.d(206).lt.55) then 
             pent=pension
             pens=0
          elseif(d(205).lt.55.and.d(206).ge.55) then 
             pent=0
             pens=pension
          else  
             pent=pension/2
             pens=pension/2
          endif

c assignable income tinc,sinc
          tinc = d(85)+seih+pui-exclh+pent
          sinc = d(86)+seis+sui-excls+pens
          cinc =0.5d0*(agi-tinc-sinc+secah+secas)
          agit = tinc+cinc-secah
          agis = sinc+cinc-secas
c West Virginia takes up to $8,000 of a spouse's own income off at 65.
c If the couple shares interest, dividends, gains or a pension, the
c input doesn't say whose it is. The older split can then be nearer:
c if one spouse owns all of what they share. So it stays for them.
c uimove is what the unemployment pay that federal income leaves out
c moved in the older split.
          if(abs(d(6)).eq.49d0.and.d(101).lt.1990.and.
     &       .not.uiopen(d)) then
             shift=.25d0*(c(210)-c(209))+uimove
             senh=d(205).ge.65
             sens=d(206).ge.65
             share=2d0*abs(cinc)
             if(d(205).ge.55.eqv.d(206).ge.55) share=share+abs(pension)
             older=.false.
             if(share.gt..01d0+abs(fdiff)) then
                do i=-1,1,2
                   own=wvsenior(.5d0*i*share)
                   older=older.or.abs(own-wvsenior(shift)).lt.
     &               abs(own-wvsenior(0d0))-1d-6
                enddo
             endif
c The marginal pass follows the return itself.
             if(fdiff.eq.0d0) older0=older
             older=older0
             if(older) agit=agit+shift
             if(older) agis=agis-shift
          endif
          uimove=0d0
          if(.false.) then
             open(8,file="fort.8")
             write(*,*)'uui', int(pui),int(sui),int(c(78)),int(d(82))
             write(*,*)'uagi ',int(agi)
             write(*,*)'usei ',int(seih),int(seis)
             write(*,*)'useca',int(secah),int(secas)
             write(*,*)'upen',int(pent),int(pens)
             write(*,*)'utinc',int(tinc),int(sinc),int(cinc)
             write(*,*)'uagit',int(agit),int(agis),int(agi)
             write(*,*)'uagi ',int(agit+agis)
             write(*,*)'upen ',int(pent),int(pens)
             write(*,*)'uexcl',int(exclh),int(excls)

          endif
      else
          agit=agi
          agis=0d0
      endif
      return

      contains

c What comes off for spouses of 65 if x more is the first spouse's.
      double precision function wvsenior(x)
      double precision x
      wvsenior=0d0
      if(senh) wvsenior=min(8000d0,max(0d0,agit+x))
      if(sens) wvsenior=wvsenior+min(8000d0,max(0d0,agis-x))
      end function
      end

c d as v, with the unemployment pay that federal income has. Before
c 1987 it left out part or all of it, and a state that starts from
c federal income mustn't count that part as a spouse's own.
      subroutine uiowned(d,c,v)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),v(255)
      common/uisplitc/uisplit
      common/uimoved/uimove
      logical uiopen,uisplit
      v=d
      uimove=0d0
      if(int(d(2)).ne.2.or.d(101).ge.1990.or.uiopen(d)) return
      if(d(82).le.0d0.or.c(78).ge.d(82)) return
      call uitaxed(d,c,v(82),v(180))
      if(uisplit) uimove=.5d0*(d(82)-v(82))-(d(180)-v(180))
      end

c Federal years before 1990, a couple with unemployment pay when the
c input doesn't say which spouse got it. Correct columns could move
c such a couple away from the law, so it keeps the older split. The
c CSV's own amount leaves out the cent that mtr=82 adds.
      logical function uiopen(d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common/xcom/x(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/uisplitc/uisplit
      logical uisplit,isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      unemp=d(82)
      if(isexe) unemp=max(x(21),x(35)+x(36))
      uiopen=int(d(2)).eq.2.and.d(101).lt.1990.and.unemp.gt.0d0.and.
     &   (.not.uisplit.or.x(21).gt.x(35)+x(36)+.005d0)
      end
