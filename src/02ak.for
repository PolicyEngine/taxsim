      subroutine aktax(d,c,statax,law)
      parameter(last=2026,las=2)                                  
c Personal income tax repealed in 1980 after the oil boom.                      
      implicit double precision (A-H,O-Z)                                       
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255)                                           
      dimension aktab1(2,25),aktab2(2,25),aktab3(2,25),cred(1977:1988)          
      dimension akpfd(1982:last)
c https://en.wikipedia.org/wiki/Alaska_Permanent_Fund
      data aktab1 /      2000.0d0,  3.0d0,  4000.0d0, 3.5d0,                     
     &  6000.0d0, 4.0d0,  8000.0d0, 5.0d0, 10000.0d0, 2.5d0,                    
     & 12000.0d0, 6.0d0, 14000.0d0, 7.0d0, 16000.0d0, 7.5d0,                    
     & 18000.0d0, 8.0d0, 20000.0d0, 8.5d0, 22000.0d0, 9.0d0,                    
     & 26000.0d0, 9.5d0, 32000.0d0,10.0d0, 38000.0d0,10.5d0,                    
     & 44000.0d0,11.0d0, 50000.0d0,11.5d0, 60000.0d0,12.0d0,                    
     & 70000.0d0,12.5d0, 80000.0d0,13.0d0, 90000.0d0,13.5d0,                    
     &100000.0d0,14.0d0,150000.0d0,14.0d0, 1.e20, 14.5d0,                       
     &      0.0d0,  0.0d0,       0.0d0,  0.0d0 /                                
      data aktab2/                                                              
     &   4000.0d0, 3.0d0,  8000.0d0, 3.5d0, 12000.0d0, 4.0d0,                   
     &  16000.0d0, 5.0d0, 20000.0d0, 5.5d0, 24000.0d0, 6.0d0,                   
     &  28000.0d0, 7.0d0, 32000.0d0, 7.5d0, 36000.0d0, 8.0d0,                   
     &  40000.0d0, 8.5d0, 44000.0d0, 9.0d0, 52000.0d0, 9.5d0,                   
     &  64000.0d0,10.0d0, 76000.0d0,10.5d0, 88000.0d0,11.0d0,                   
     & 100000.0d0,11.5d0,120000.0d0,12.0d0,140000.0d0,12.5d0,                   
     & 160000.0d0,13.0d0,180000.0d0,13.5d0,200000.0d0,14.0d0,                   
     & 300000.0d0,14.0d0,1.e20, 14.5d0,0.0d0,0.0d0,0.0d0,0.0d0 /                
      data aktab3 /                                                             
     &    2000.0d0, 3.0d0,   4000.0d0, 3.5d0,  6000.0d0, 4.0d0,                 
     &    8000.0d0, 4.5d0,  10000.0d0, 5.0d0, 12000.0d0, 5.5d0,                 
     &   14000.0d0, 6.0d0,  16000.0d0, 6.5d0, 18000.0d0, 7.0d0,                 
     &   20000.0d0, 7.0d0,  22000.0d0, 7.5d0, 24000.0d0, 8.0d0,                 
     &   28000.0d0, 8.5d0,  32000.0d0, 9.0d0, 38000.0d0, 9.5d0,                 
     &   44000.0d0, 10.0d0, 50000.0d0,10.5d0, 60000.0d0,11.0d0,                 
     &   70000.0d0, 11.5d0, 80000.0d0,12.0d0, 90000.0d0,12.5d0,                 
     &  100000.0d0, 13.0d0,150000.0d0,13.5d0,200000.0d0,14.0d0,                 
     &  1.e20, 14.5d0 /                                                         
      data cred/0.0d0,100.0d0,200.0d0,300.0d0,8*0.0d0/                          
      data akpfd/ 
     8                       1000.00d0,  386.15d0,  331.29d0, 
     5  404.00d0,  556.26d0,  708.19d0,  826.93d0,  873.16d0, 
     &  952.63d0,  931.00d0,  915.84d0,  949.46d0,  983.90d0,
     5  990.30d0, 1130.68d0, 1296.54d0, 1540.88d0, 1769.84d0,
     & 1963.86d0, 1850.28d0, 1540.76d0, 1107.56d0,  919.84d0,
     5  845.76d0, 1106.96d0, 1654.00d0, 2069.00d0, 1305.00d0,
     1 1281.00d0, 1174.00d0,  878.00d0,  900.00d0, 1884.00d0,
     5 2072.00d0, 1022.00d0, 1100.00d0, 1600.00d0, 1606.00d0,
     &  992.00d0, 1114.00d0, 3284.00d0, 1312.00d0, 1702.00d0,   
     5 1000.00d0,
c 2026: DOR release 26-004, "2026 Alaska Permanent Fund Dividend
c (PFD) of $1,000.00" (HB 263); not used by aktax.
     & 1000.00d0/
      statax=0.                                                                 
      rt=0.                                                                     
      mst = int(d(2))
      if(law.eq.1979) then                                                      
        agi = c (2)                                                          
c 1978 0 bracket used instead of 1974                                           
        stded=2200.                                                               
        m = 1                                                                     
        if(mst.eq.2.or.mst.eq.5) then                                             
          stded=3200.                                                             
          m = 2                                                                   
        endif                                                                     
        if(mst.eq.3.or.mst.eq.6) stded=1600.                                      
        if(mst.eq.7.or.mst.eq.4) m = 3                                            
        deduc=stded                                                               
        taxinc = agi - deduc                                                      
        if (m.eq.1)                                                               
     &call look(aktab1,taxinc, 23,n, statax,1.0d00,0.0d0,rt,d)               
        if (m.eq.2)                                                               
     &call look(aktab2,taxinc, 23,n, statax,1.0d00,0.0d0,rt,d)               
        if (m.eq.3)                                                               
     &call look(aktab3,taxinc, 25,n, statax,1.0d00,0.0d0,rt,d)               
c   minimum tax                                                                 
        statax=statax+.16*.15*d(81)
        taxbc=statax                                          
        txcred=cred(law)                                                          
        if(mst.eq.2)  txcred=txcred*2.                                            
        credit=min(50.0d0,d(35))                                               
        statax=max(0.0d0,statax-credit-txcred)                                    
        credit=credit+txcred                                                       
      elseif(law.ge.1982) then
c        statax=-akpfd(law)
      endif
      return                                                                    
      end                                                                       
