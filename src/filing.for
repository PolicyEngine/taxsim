c                                                                               
c     This function returns appropriate values based on marital status.         
c     First variable is MARITAL STATUS [data(02]                                
c     Second variable is value for filing as a SINGLE                           
c     Third variable is value for filing JOINTLY                                
c     Fourth variable is value for filing as HEAD of HOUSEHOLD                  
c     Fifth variable is value for filing MARRIED but SEPARATELY                 
c                                                                               
      double precision function filing(mstat,single,joint,hoh,separ)            
      implicit double precision (A-H,O-Z)                                       
      real single,joint,hoh,separ                                               
      integer mstat                                                             
      filing = single                                                           
      if (mstat.eq.2.or.mstat.eq.5) filing = joint                              
      if (mstat.eq.4.or.mstat.eq.7) filing = hoh                                
      if (mstat.eq.3.or.mstat.eq.6) filing = separ                              
      if(single.lt.0.or.single.gt.1e7) stop 6
      if(joint.lt.0.or.joint.gt.1e7) stop 7
      if(hoh.lt.0.or.hoh.gt.1e7) stop 8
      if(separ.lt.0.or.separ.gt.1e7) stop 8
      return
      end

c Filing column when the law favors only a joint return. There a
c surviving spouse gets the amount for other unmarried filers.
      integer function jstat(mstat)
      implicit none
      integer mstat
      jstat=mstat
      if(mstat.eq.5) jstat=1
      end

c taxsim.for hands the state routines a surviving spouse with a
c dependent as a head of household. For a state whose own law or
c form gives them the joint column, this returns their status, 5.
c filing() puts 5 in the joint column. Tests like mst.eq.2 don't.
      integer function mstsurv(mstat)
      implicit none
      integer mstat
      double precision x
      logical isexe,agevars,depvars,ispuf
      common/xcom/x(55)
      common/comexe/isexe,agevars,depvars,ispuf
      mstsurv=mstat
      if(isexe.and.mstat.eq.4.and.x(4).eq.5d0) mstsurv=5
      end
