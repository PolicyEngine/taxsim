c                                                                               
c  tax brackets 2019                                                            
c                                                                               
      block data bloc19                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab19/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,19400.d0,78950.d0,168400.d0,321450.d0,408200.d0,                    
     1 612350.d0,1.e29,                                                         
     2 0.d0,13850.d0,52850.d0, 84200.d0,160700.d0,204100.d0,                    
     2 510300.d0,1.e29,                                                         
     3 0.d0, 9700.d0,39475.d0, 84200.d0,160725.d0,204100.d0,                    
     3 510300.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
