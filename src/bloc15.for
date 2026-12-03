c                                                                               
c  tax brackets 2015                                                            
c                                                                               
      block data bloc15                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab15/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,18450.d0,74900.d0,151200.d0,230450.d0,411500.d0,                    
     1 464850.d0,1.e29,                                                         
     2 0.d0,13150.d0,50200.d0,129600.d0,209850.d0,411500.d0,                    
     2 439000.d0,1.e29,                                                         
     3 0.d0, 9225.d0,37450.d0, 90750.d0,189300.d0,411500.d0,                    
     3 413200.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0/                         
c                                                                               
      end                                                                       
