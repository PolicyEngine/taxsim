c                                                                               
c  tax brackets 2008                                                            
c                                                                               
      block data bloc08                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab08/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.,16050.d0,65100.d0,131450.d0,200300.d0,357700.d0,1.e29,                
     2 0.,11450.d0,43650.d0,112650.d0,182400.d0,357700.d0,1.e29,                
     3 0., 8025.d0,32550.d0, 78850.d0,164550.d0,357700.d0,1.e29/                
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
