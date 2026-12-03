c                                                                               
c  tax brackets 2005                                                            
c                                                                               
      block data bloc05                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab05/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,14600.d0,59400.d0,119950.d0,182800.d0,326450.d0,1.e29,              
     2 0.d0,10450.d0,39800.d0,102800.d0,166450.d0,326450.d0,1.e29,              
     3 0.d0, 7300.d0,29700.d0, 71950.d0,150150.d0,326450.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
