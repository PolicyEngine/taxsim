      common / newshr / comnew(255)
      common/year/k,db,id,eps,law
      common/dindiv/data(255)
      dimension taxcut1(1)
      data taxcut1/773./
      open(6,file='statest99.lst',status='unknown')
      write(6,*) 'Test State Tax Calculator: Tax Cut'
      db=1.
      do 10 i=1,255
         data(i) = 0.
         comnew(i) = 0.
10    continue
c disallow income averaging
      data(96) = -1
c Taxpayer #1 : single, one child, data11 = 20000.
      data(3) = 1
      data(2) = 1
      data(7) = 1
      data(8) = 1
      data(11) = 20000.
      data(159) = data(20)+data(12)+data(91)+data(11)
      data(85)  = data(11)
      do 99 i = 1,1
        call acircalc(data(11),0.,1999,i,taxcut1(i))
        statax = comnew(74)
        if(abs(taxcut1(i)-statax).gt.25) write(6,*) 'state',i,
     &' their', taxcut1(i),' our',statax
 99   continue
      stop
      end
      subroutine acircalc(data11,data56,lawyr,idstate,thrs)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/year/k,db,id,eps,law
      common / newshr / comnew(255)
      common/dindiv/data(255)
      db=0.
      data(6)=idstate
      data(11)=data11
      data(56)=data56
      call nlaw(data,lawyr)
      call statax(data,lawyr,comnew)
      return
      end
