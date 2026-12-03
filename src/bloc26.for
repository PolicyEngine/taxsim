c
c                                                                               
c  tax brackets 2026                                                           
c                                                                               
      block data bloc26                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab26/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     j 0d0,24800d0,100800d0,211400d0,403550,512450d0,768700d0,1d29,
     h 0d0,17700d0,67450d0,105700d0,201750d0,256200d0,640600d0,1d29,
     s 0d0,12400d0,50400d0,105700d0,201775d0,256225d0,640600d0,1d29/
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
