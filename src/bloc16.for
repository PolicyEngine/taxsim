c                                                                               
c  tax brackets 2016                                                            
c                                                                               
      block data bloc16                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab16/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,18550.d0,75300.d0,151900.d0,231450.d0,413350.d0,                    
     1 466950.d0,1.e29,                                                         
     2 0.d0,13250.d0,50400.d0,130150.d0,210800.d0,413350.d0,                    
     2 441000.d0,1.e29,                                                         
     3 0.d0, 9275.d0,37650.d0, 91150.d0,190150.d0,413350.d0,                    
     3 415050.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0/                         
c                                                                               
      end                                                                       
