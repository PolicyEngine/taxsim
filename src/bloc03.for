c                                                                               
c  tax brackets 2003                                                            
c                                                                               
      block data bloc03                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab03/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,14000.d0,56800.d0,114650.d0,174700.d0,311950.d0,1.e29,              
     2 0.d0,10000.d0,38050.d0, 98250.d0,159100.d0,311950.d0,1.e29,              
     3 0.d0, 7000.d0,28400.d0, 68800.d0,143500.d0,311950.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
