c                                                                               
c  tax brackets 2001                                                            
c                                                                               
      block data bloc01                                                         
      implicit double precision (A-H,O-Z)                                       
      common /tab01/ toptab(21),tmrtab(21),ibeg(3)                              
      data ibeg /15,1,8/                                                        
c Schedules X, Y and Z start at 15%. Pad the first interval
c to keep tax01's 2002-12 indexing. See law87 for line 47.
      data toptab /                                                             
     1 0.,0.,45200.,109250.,166500.,297350.,1.e29,
     2 0.,0.,36250., 93650.,151650.,297350.,1.e29,
     3 0.,0.,27050., 65550.,136750.,297350.,1.e29/
      data tmrtab /                                                             
     1 0.d0,2*.15d0,.275d0,.305d0,.355d0,.391d0,
     2 0.d0,2*.15d0,.275d0,.305d0,.355d0,.391d0,
     3 0.d0,2*.15d0,.275d0,.305d0,.355d0,.391d0/
c                                                                               
      end                                                                       
