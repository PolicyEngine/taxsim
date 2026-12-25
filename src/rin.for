
      logical function rin(r,rmin,rmax)                                    
      implicit double precision(a-h,o-z) 
      rin = .false.                                                              
      if (r.ge.rmin.and.r.le.rmax) rin = .true.                        
      return                                                                    
      end                                                                       
