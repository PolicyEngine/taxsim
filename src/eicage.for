c                                                                               
c   ****************************************************************************
c    Functions                                                                  
c   ****************************************************************************
c                             

      subroutine eicage(lawyr,d,eicf)
      implicit double precision (a-h,o-z)
      logical in
c disable eic if out of eligible age range and no children
      dimension d(255)
      if(d(8).eq.0.d0) then
        eicf=0.d0
        iageeic=25
        imaxage=64
        if(lawyr.eq.2021) then 
          iageeic=19
          imaxage=115
        endif
        if(in(int(d(205)),iageeic,imaxage)) eicf=1.d0
        if(in(int(d(206)),iageeic,imaxage)) eicf=1.d0
        if(d(205)+d(206).eq.0.d0)           eicf=1.d0
      else
        eicf=1
      endif

      return
      end
