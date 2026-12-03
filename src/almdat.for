c                                                                               
c  parameter initialization for AMT                                             
c                                                                               
      block data almdat                                                         
      implicit double precision (A-H,O-Z)                                       
      common /alm/ almsp,almr1,almr2                                            
      data almsp/175000.0d0/                                                    
c almr1 - lower rate                                                            
      data almr1/.260d0/                                                        
c almr2 - higher rate                                                           
      data almr2/.280d0/                                                        
c                                                                               
      end                                                                       
