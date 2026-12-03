c                                                                               
c  tax brackets 2020                                                            
c                                                                               
      block data bloc20                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab20/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,19750.d0,80250.d0,171050.d0,326600.d0,414700.d0,                    
     1 622050.d0,1.e29,                                                         
     2 0.d0,14100.d0,53700.d0, 85500.d0,163300.d0,207350.d0,                    
     2 518400.d0,1.e29,                                                         
     3 0.d0, 9875.d0,40125.d0, 85525.d0,163300.d0,207350.d0,                    
     3 518400.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
