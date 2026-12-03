c                                                                               
c  tax brackets 2004                                                            
c                                                                               
      block data bloc04                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab04/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,14300.d0,58100.d0,117250.d0,178650.d0,319100.d0,1.e29,              
     2 0.d0,10200.d0,38900.d0,100500.d0,162700.d0,319100.d0,1.e29,              
     3 0.d0, 7150.d0,29050.d0, 70350.d0,146750.d0,319100.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
