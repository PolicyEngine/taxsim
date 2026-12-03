c                                                                               
c  tax brackets 2011                                                            
c                                                                               
      block data bloc11                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab11/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,17000.d0,69000.d0,139350.d0,212300.d0,379150.d0,1.e29,              
     2 0.d0,12150.d0,46250.d0,119400.d0,193350.d0,379150.d0,1.e29,              
     3 0.d0, 8500.d0,34500.d0, 83600.d0,174400.d0,379150.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
