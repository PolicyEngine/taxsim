c                                                                               
c  tax brackets 2002                                                            
c                                                                               
      block data bloc02                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab02/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
      data toptab /                                                             
     1 0.d0,12000.d0,46700.d0,112850.d0,171950.d0,307050.d0,1.e29,              
     2 0.d0,10000.d0,37450.d0, 96700.d0,156600.d0,307050.d0,1.e29,              
     3 0.d0, 6000.d0,27950.d0, 67700.d0,141250.d0,307050.d0,1.e29/              
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.27d0,.30d0,.35d0,.386d0,                               
     2 0.d0,.10d0,.15d0,.27d0,.30d0,.35d0,.386d0,                               
     3 0.d0,.10d0,.15d0,.27d0,.30d0,.35d0,.386d0/                               
c                                                                               
      end                                                                       
