c                                                                               
c                                                                               
c  initialization amtpi                                                         
c                                                                               
      block data amptpi                                                         
      implicit double precision (A-H,O-Z)                                       
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      data xndx/0.0d0/                                                          
      data amtpi/1.0d0/                                                         
      data almnpx/0.0d0/                                                        
      data egtrra/1.0d0/                                                        
      data almzbr/1.0d0/                                                        
      data almst/0.0d0/                                                         
c  initialization The President Tax Cut 2003                                    
c enders - continue gjtrra                                                      
      data enders/0.0d0/                                                        
      data gjtrra/0.0d0/                                                        
      data ratmul/1.0d0/                                                        
      data cgmul/1.0d0/                                                         
      data amtmul/1.0d0/                                                        
      data tipra/1.0d0/                                                         
c wilhlc for Mark Wilhelm                                                       
      data wilhlc/0.0d0/                                                        
      data extnd /101*0.0d0/                                                    
      end                                                                       
