c                                                                               
      block data bloc91                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab91/  toptab(12),tmrtab(12),acctab(13),ibeg(3)                  
      data ibeg /9,1,5/                                                         
      data toptab /                                                             
     1 0.,34000.,82150.,1.e29,                                                  
     2 0.,27300.,70450.,1.e29,                                                  
     3 0.,20350.,49300.,1.e29/                                                  
      data tmrtab   /                                                           
     1 0.,.15d0,.28d0,.31d0,                                                    
     2 0.,.15d0,.28d0,.31d0,                                                    
     3 0.,.15d0,.28d0,.31d0/                                                    
      data acctab   /0.0,                                                       
     1 0.,5100,18582,1.e29,                                                     
     2 0.,4095.,16177,1.e29,                                                    
     3 0.,3052.5,11158.5,1.e29/                                                 
c                                                                               
      end                                                                       
