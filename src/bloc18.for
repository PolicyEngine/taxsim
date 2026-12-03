c                                                                               
c  tax brackets 2018                                                            
c                                                                               
      block data bloc18                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab18/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,19050.d0,77400.d0,165000.d0,315000.d0,400000.d0,                    
     1 600000.d0,1.e29,                                                         
     2 0.d0,13600.d0,51800.d0, 82500.d0,157500.d0,200000.d0,                    
     2 500000.d0,1.e29,                                                         
     3 0.d0, 9525.d0,38700.d0, 82500.d0,157500.d0,200000.d0,                    
     3 500000.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
