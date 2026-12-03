c                                                                               
c  tax brackets for 1997                                                        
c                                                                               
      block data bloc97                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab97/ toptab(18),tmrtab(18),ibeg(3)                              
      data ibeg /13,1,7/                                                        
      data toptab /                                                             
     1 0.,41200.,99600.,151750.,271050.,1.e29,                                  
     2 0.,33050.,85350.,138200.,271050.,1.e29,                                  
     3 0.,24650.,59750.,124650.,271050.,1.e29/                                  
      data tmrtab /                                                             
     1 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     2 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     3 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0/                                     
c                                                                               
      end                                                                       
