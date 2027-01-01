
      subroutine splitagi(agi,exclh,excls,d,c,agit,agis)
c subroutine divides agi into agih and agiw.
c agi is what agi[ts] should sum to before exclusion
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common/xcom/x(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/uisplitc/uisplit
      common/oneage/lone
      logical uisplit,uiopen
      if(int(d(2)).eq.2) then
          seih = d(212)+d(211)+d(17)-d(216)
          seis = d(215)+d(214)+d(216)
          seitot = seih+seis
c Use the federal year even when option 79 shifts the state year.
c Keep each spouse's full Schedule SE deduction out of shared AGI.
c IRC 164(f) first reduced federal AGI in 1990. West Virginia keeps
c the older split: what a senior takes off turns on who owns the
c income that the couple shares, and the input doesn't say.
c In early Iowa and Montana, UI without a sui column is split in
c half, and no business income moves between the spouses. With
c sui, Delaware, Iowa, Missouri and Montana give the balance
c to the first spouse.
          law=int(d(101))+int(extnd(79))
          if(d(101).lt.1990.and.abs(d(6)).ne.49d0.and.
     &       (.not.uiopen(d).or.uisplit.and.
     &        (abs(d(6)).eq.8.or.abs(d(6)).eq.16.or.
     &         abs(d(6)).eq.26.or.abs(d(6)).eq.27).or.
     &        .not.uisplit.and.
     &        ((abs(d(6)).eq.16.and.law.le.1986).or.
     &         (abs(d(6)).eq.27.and.law.ge.1984)))) then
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
          if(lone.gt.0) then
c Only the pension has a known owner. Share taxable benefits.
             call penalloc(d,d(20)+d(72),55,pent,pens)
             pent=pent+c(79)/2
             pens=pens+c(79)/2
          elseif(d(205).ge.55.and.d(206).lt.55) then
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
      end

c d as v, with the unemployment pay that federal income has. Before
c 1987 it left out part or all of it, and a state that starts from
c federal income mustn't count that part as a spouse's own.
      subroutine uiowned(d,c,v)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),v(255)
      common/uisplitc/uisplit
      logical uiopen,uisplit
      v=d
      if(int(d(2)).ne.2.or.d(101).ge.1990) return
      if(uiopen(d).and..not.(uisplit.and.
     &   (abs(d(6)).eq.26.or.abs(d(6)).eq.27))) return
      if(d(82).le.0d0.or.c(78).ge.d(82)) return
      call uitaxed(d,c,v(82),v(180))
      end

c Federal years before 1990, a couple with unemployment pay when the
c input doesn't say which spouse got it. Use the CSV's own amount
c to leave out the cent that mtr=82 adds.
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
