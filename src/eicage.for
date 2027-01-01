c                                                                               
c   ****************************************************************************
c    Functions                                                                  
c   ****************************************************************************
c                             

      subroutine eicage(lawyr,d,eicf)
      implicit double precision (a-h,o-z)
      logical in
c Section 32(c)(1)(A)(ii) applies the filer age test only when
c there are no qualifying EIC children.
      dimension d(255)
      if(d(225).eq.0d0) then
        eicf=0.d0
        iageeic=25
        imaxage=64
        if(lawyr.eq.2021) then 
          iageeic=19
          imaxage=115
        endif
c IRS Pub 596 / Rev. Rul. 2003-72: a filer born on January 1 attains
c the age on December 31 (elapsed age N - 1/365 counts as age N).
        if(d(205).gt.0d0.and.
     &     in(int(d(205)+1d0/365d0+1d-5),iageeic,imaxage)) eicf=1.d0
        if(d(206).gt.0d0.and.
     &     in(int(d(206)+1d0/365d0+1d-5),iageeic,imaxage)) eicf=1.d0
        if(d(205)+d(206).eq.0.d0)           eicf=1.d0
      else
        eicf=1
      endif

      return
      end

c IRC 152(c)(3). From 2009 a child must be younger than at
c least one filer. A lone joint age has already been copied.
      subroutine youngerchildren(law,ages)
      implicit none
      integer law
      double precision ages(10),x(55),older
      common/xcom/x
      if(law.lt.2009.or.x(5).le.0d0) return
      older=x(5)
      if(x(4).eq.2) then
         if(x(6).le.0d0) return
         older=max(older,x(6))
      endif
c Keep older ages for Kentucky's under-24 family size.
      where(ages.ge.older) ages=max(19d0,ages)
      end

c A state recomputing section 32 by another year's rules needs the
c original ages, not the federal year's filtered ages in /xcom/.
      subroutine stateeicdata(d,law,q)
      implicit none
      integer law
      double precision d(255),q(255),ages(10)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      q=d
      if(.not.agevars.or.int(d(101)).eq.law) return
      ages=d(243:252)
      call youngerchildren(law,ages)
      q(225)=count(ages.gt.0d0.and.ages.lt.19d0)
      end
