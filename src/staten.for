      block data staten
      character(len=20) states
      common/cstates/states(0:55)
      common/ifip/ifip2irs(0:56)
      data states/'none',
     & 'Alabama'       ,'Alaska'        ,'Arizona'     ,'Arkansas', 
     & 'California'    ,'Colorado'      ,'Connecticut' ,'Delaware',
     & 'DC'            ,'Florida'       ,'Georgia'     ,'Hawaii', 
     & 'Idaho'         ,'Illinois'      ,'Indiana'     ,'Iowa',   
     & 'Kansas'        ,'Kentucky'      ,'Louisiana'   ,'Maine', 
     & 'Maryland'      ,'Massachusetts' ,'Michigan'    ,'Minnesota',
     & 'Mississippi'   ,'Missouri'      ,'Montana'     ,'Nebraska',
     & 'Nevada'        ,'New Hampshire' ,'New Jersey'  ,'New Mexico', 
     & 'New York'      ,'North Carolina','North Dakota','Ohio', 
     & 'Oklahoma'      ,'Oregon'        ,'Pennsylvania','Rhode Island', 
     & 'South Carolina','South Dakota'  ,'Tennessee'   ,'Texas', 
     & 'Utah'          ,'Vermont'       ,'Virginia'    ,'Washington',
     & 'West Virginia' ,'Wisconsin'     ,'Wyoming'     , 4*' '/

      data ifip2irs/
     &  0, 1, 2, 0, 3, 4, 5, 0, 6, 7,
     1  8, 9,10,11, 0,12,13,14,15,16,
     2 17,18,19,20,21,22,23,24,25,26,
     3 27,28,29,30,31,32,33,34,35,36,
     4 37,38,39, 0,40,41,42,43,44,45,
     5 46,47, 0,48,49,50,51/
       end
