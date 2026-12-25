c                                                                               
c  tax brackets 2006                                                            
c                                                                               
      block data bloc06                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab06/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.,15100.d0,61300.d0,123700.d0,188450.d0,336550.d0,1.e29,                
     2 0.,10750.d0,41050.d0,106000.d0,171650.d0,336550.d0,1.e29,                
     3 0., 7550.d0,30650.d0, 74200.d0,154800.d0,336550.d0,1.e29/                
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
