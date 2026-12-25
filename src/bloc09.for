c                                                                               
c                                                                               
c  tax brackets 2009                                                            
c                                                                               
      block data bloc09                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab09/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,16700.d0,67900.d0,137050.d0,208850.d0,372950.d0,1.e29,              
     2 0.d0,11950.d0,45500.d0,117450.d0,190200.d0,372950.d0,1.e29,              
     3 0.d0, 8350.d0,33950.d0, 82250.d0,171550.d0,372950.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
