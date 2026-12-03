c                                                                               
c  tax brackets for 1999                                                        
c                                                                               
      block data bloc99                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab99/ toptab(18),tmrtab(18),ibeg(3)                              
      data ibeg /13,1,7/                                                        
      data toptab /                                                             
     1 0.,43050.,104050.,158550.,283150.,1.e29,                                 
     2 0.,34550., 89150.,144400.,283150.,1.e29,                                 
     3 0.,25750., 62450.,130250.,283150.,1.e29/                                 
      data tmrtab /                                                             
     1 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     2 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     3 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0/                                     
c                                                                               
      end                                                                       
