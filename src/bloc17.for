c                                                                               
c  tax brackets 2017                                                            
c                                                                               
      block data bloc17                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab17/ toptab(24),tmrtab(24),ibeg(3)                              
      data ibeg /17,1,9/                                                        
      data toptab /                                                             
     1 0.d0,18650.d0,75900.d0,153100.d0,233350.d0,416700.d0,                    
     1 470700.d0,1.e29,                                                         
     2 0.d0,13350.d0,50800.d0,131200.d0,212500.d0,416700.d0,                    
     2 444550.d0,1.e29,                                                         
     3 0.d0, 9325.d0,37950.d0, 91900.d0,191650.d0,416700.d0,                    
     3 418400.d0,1.e29/                                                         
      data tmrtab /                                                             
     1 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     2 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0,                         
     3 0.d0,.10d0,.15d0,.25d0,.28d0,.33d0,.35d0,.396d0/                         
c                                                                               
      end                                                                       
