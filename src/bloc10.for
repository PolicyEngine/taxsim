c                                                                               
c                                                                               
c                                                                               
c  tax brackets 2010                                                            
c                                                                               
      block data bloc10                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab10/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,16750.d0,68000.d0,137300.d0,209250.d0,373650.d0,1.e29,              
     2 0.d0,11950.d0,45550.d0,117650.d0,190550.d0,373650.d0,1.e29,              
     3 0.d0, 8375.d0,34000.d0, 82400.d0,171850.d0,373650.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,                                
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0/                                
c                                                                               
      end                                                                       
