c                                                                               
c  tax brackets 2022                                                            
c                                                                               
      block data bloc22                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab22/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,20550.d0,83550.d0,178150.d0,340100.d0,431900.d0,                    
     1 647850.d0,1.e29,                                                         
     2 0.d0,14650.d0,55900.d0, 89050.d0,170050.d0,215950.d0,                    
     2 539900.d0,1.e29,                                                         
     3 0.d0,10275.d0,41775.d0, 89075.d0,170050.d0,215950.d0,                    
     3 539900.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
