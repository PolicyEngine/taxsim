c                                                                               
c  tax brackets 2007                                                            
c                                                                               
      block data bloc07                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab07/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.,15650.d0,63700.d0,128500.d0,195850.d0,349700.d0,1.e29,                
     2 0.,11200.d0,42650.d0,110100.d0,178350.d0,349700.d0,1.e29,                
     3 0., 7825.d0,31850.d0, 77100.d0,160850.d0,349700.d0,1.e29/                
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
