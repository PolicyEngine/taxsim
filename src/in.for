 

      logical function in(lawyr,year1,year2)                                    
c                                                                               
c     In(lawyr,year1,year2) returns a value of .true. if the year               
c     Contained in LAWYR is between year1 and year2, INCLUSIVE.                 
c     Year1 must be smaller than year2.                                         
c                                                                               
      integer year1,year2,lawyr                                                 
      in = .false.                                                              
      if (lawyr.ge.year1.and.lawyr.le.year2) in = .true.                        
      return                                                                    
      end                                                                       
