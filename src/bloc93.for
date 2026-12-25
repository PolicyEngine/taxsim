c                                                                               
c     Tax table lookup Clinton 17 Feb 1993 plan                                 
c     This table is used only for 1993, because some brackets are               
c     indexed and some are not.                                                 
c                                                                               
      block data bloc93                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab93/ toptab(18),tmrtab(18),acctab(19),ibeg(3)                   
      data ibeg /13,1,7/                                                        
      data toptab  /                                                            
     1 0.,36900.,89150.,140000.,250000.,1.e29,                                  
     2 0.,29600.,76400.,127500.,250000.,1.e29,                                  
     3 0.,22100.,53500.,115000.,250000.,1.e29/                                  
      data tmrtab /                                                             
     1 0.,.15d0,.28d0,.31d0,.36d0,.396d0,                                       
     2 0.,.15d0,.28d0,.31d0,.36d0,.396d0,                                       
     3 0.,.15d0,.28d0,.31d0,.36d0,.396d0/                                       
      data acctab /0.0,                                                         
     1 0.,5100.,18582.,32775.,68962.,1.e29,                                     
     2 0.,4095.,16177.,26914.,71326.,1.e29,                                     
     3 0.,3052.5,11158.5,19670.,74280.,1.e29/                                   
c                                                                               
      end                                                                       
