c
c                                                                               
c  tax brackets 2025                                                           
c                                                                               
      block data bloc25                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab25/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     j 0d0,23850d0,96950d0,206700d0,394600d0,501050d0,751600d0,1d29,
     h 0d0,17000d0,64850d0,103350d0,197300d0,250500d0,626350d0,1d29,
     s 0d0,11925d0,48475d0,103350d0,197300d0,250525d0,626350d0,1d29/
      data tmrtab /                                                             
     1 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     2 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0,                          
     3 0.d0,.10d0,.12d0,.22d0,.24d0,.32d0,.35d0,.37d0/                          
c                                                                               
      end                                                                       
