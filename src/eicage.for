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
