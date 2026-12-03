c                                                                               
c  tax brackets 2012                                                            
c                                                                               
      block data bloc12                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab12/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,17400.d0,70700.d0,142700.d0,217450.d0,388350.d0,1.e29,              
     2 0.d0,12400.d0,47350.d0,122300.d0,198050.d0,388350.d0,1.e29,              
     3 0.d0, 8700.d0,35350.d0, 85650.d0,178650.d0,388350.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
