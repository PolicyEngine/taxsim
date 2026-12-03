c                                                                               
c  tax brackets 2014                                                            
c                                                                               
      block data bloc14                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab14/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,18150.d0,73800.d0,148850.d0,226850.d0,405100.d0,                    
     1 457600.d0,1.e29,                                                         
     2 0.d0,12950.d0,49400.d0,127550.d0,206600.d0,405100.d0,                    
     2 432200.d0,1.e29,                                                         
     3 0.d0, 9075.d0,36900.d0, 89350.d0,186350.d0,405100.d0,                    
     3 406750.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0/                         
c                                                                               
      end                                                                       
