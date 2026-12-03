c
c                                                                               
c  tax brackets 2023                                                            
c                                                                               
      block data bloc23                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab23/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,22000.d0,89450.d0,190750.d0,364200.d0,462500.d0,                    
     1 693750.d0,1.e29,                                                         
     2 0.d0,15700.d0,59850.d0, 95350.d0,182100.d0,231250.d0,                    
     2 578125.d0,1.e29,                                                         
     3 0.d0,11000.d0,44725.d0, 95375.d0,182100.d0,231250.d0,                    
     3 578125.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
