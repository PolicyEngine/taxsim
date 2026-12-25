c                                                                               
c  tax brackets for 2000                                                        
c                                                                               
      block data bloc00                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab00/ toptab(18),tmrtab(18),ibeg(3)                              
      data ibeg /13,1,7/                                                        
      data toptab /                                                             
     1 0.,43850.,105950.,161450.,288350.,1.e29,                                 
     2 0.,35150., 90800.,147050.,288350.,1.e29,                                 
     3 0.,26250., 63550.,132600.,288350.,1.e29/                                 
      data tmrtab /                                                             
     1 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     2 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0,                                     
     3 0.d0,.15d0,.28d0,.31d0,.36d0,.396d0/                                     
c                                                                               
      end                                                                       
