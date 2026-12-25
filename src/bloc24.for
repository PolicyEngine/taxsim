c
c                                                                               
c  tax brackets 2024                                                           
c                                                                               
      block data bloc24                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab24/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     j 0d0,23200d0,94300d0,201050d0,383900d0,487450d0,731200d0,1d29,
     h 0d0,16550d0,63100d0,100500d0,191950d0,243700d0,609350d0,1d29,
     s 0d0,11600d0,47150d0,100525d0,191950d0,243725d0,609350d0,1d29/
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
