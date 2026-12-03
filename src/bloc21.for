c                                                                               
c  tax brackets 2021                                                            
c                                                                               
      block data bloc21                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab21/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,19900.d0,81050.d0,172750.d0,329850.d0,418850.d0,                    
     1 628300.d0,1.e29,                                                         
     2 0.d0,14200.d0,54200.d0, 86350.d0,164900.d0,209400.d0,                    
     2 523600.d0,1.e29,                                                         
     3 0.d0, 9950.d0,40525.d0, 86375.d0,164925.d0,209425.d0,                    
     3 523600.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
