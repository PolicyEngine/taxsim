c                                                                               
c  tax brackets for 1998                                                        
c                                                                               
      block data bloc98                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab98/ toptab(18),tmrtab(18),ibeg(3)                              
      data ibeg /13,1,7/                                                        
      data toptab /                                                             
     1 0.,42350.,102300.,155950.,278450.,1.e29,                                 
     2 0.,33950., 87700.,142000.,278450.,1.e29,                                 
     3 0.,25350., 61400.,128100.,278450.,1.e29/                                 
      data tmrtab /                                                             
     1 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     2 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     3 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0/                                     
c                                                                               
      end                                                                       
