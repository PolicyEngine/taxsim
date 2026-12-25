c                                                                               
c  tax brackets 2013                                                            
c                                                                               
      block data bloc13                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab13/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,17850.d0,72500.d0,146400.d0,223050.d0,398350.d0,                    
     1 450000.d0,1.e29,                                                         
     2 0.d0,12750.d0,48600.d0,125450.d0,203150.d0,398350.d0,                    
     2 425000.d0,1.e29,                                                         
     3 0.d0, 8925.d0,36250.d0, 87850.d0,183250.d0,398350.d0,                    
     3 400000.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0/                         
c                                                                               
      end                                                                       
