c                                                                               
c    Second set of Tax table lookup for 1977 and 1978                           
c                                                                               
      subroutine tax77 (taxinc,sepret,nfile,rate,tax)                           
      implicit double precision (A-H,O-Z)                                       
      common /tab77/  ibeg(3),iend(3),toptab(83),tmrtab(83),                    
     &                     acctab(83)                                           
      integer sepret                                                            
      ttax = 0.                                                                 
      atab = 0.                                                                 
      btab = 0.                                                                 
      faster = taxinc*sepret                                                    
      itab = ibeg(nfile) - 1                                                    
10    itab = itab+1                                                             
      atab = toptab(itab)                                                       
      if (faster.le.atab) goto 200                                              
      trate = tmrtab(itab)                                                      
      ttax = ttax+trate*(atab-btab)                                             
      btab = atab                                                               
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      tax = (ttax+rate*(faster-btab))/sepret                                    
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       

c Invert the 1977-78 schedule for Reg. 1.58-9(c)(3)(iii).
c Find the income above the zero bracket covered by credits,
c grossing up at each successive marginal rate.
      double precision function shield77(credits,sepret,nfile)
      implicit double precision (A-H,O-Z)
      common /tab77/ ibeg(3),iend(3),toptab(83),tmrtab(83),
     &               acctab(83)
      integer sepret
      totalcr = credits*sepret
      bottom = 0.d0
      do itab = ibeg(nfile),iend(nfile)-1
         if (totalcr.le.acctab(itab+1)) exit
         bottom = toptab(itab)
      enddo
      shield77 = (bottom+(totalcr-acctab(itab))/tmrtab(itab))/sepret
      end

c Reg. 1.42A-1(a)(2), (b)(2), before the regular tax limit.
      double precision function general77(income,exemps,sepret)
      implicit none
      double precision income,exemps
      integer sepret
      general77 = 35.d0*exemps
      if (sepret.eq.1) general77 = max(general77,
     &                                 min(180.d0,.02d0*income))
      end

c 1977-78 Form 4625, current year only. Credits in order are
c general, elderly, political, child care and residential energy.
      double precision function min77(base,pref,offset,exemps,
     &                     cr,eldfull,taxbc,regtax,sepret,nfile)
      implicit none
      integer sepret,nfile,i
      double precision base,pref,offset,exemps,cr(5),eldfull,
     &   taxbc,regtax,general77,shield77,restored,full(5),used(5),
     &   freed(5),portion(5),left,available,rate,benefit,excess,
     &   prior,covered,reduction,unused,carry
c Reg. 1.58-9(c)(2). Compare credits actually usable with and
c without preferences. Limit both totals to the respective tax.
      restored = max(0.d0,base+pref)
      call tax77(restored,sepret,nfile,rate,available)
      full = cr
      full(1) = general77(restored,exemps,sepret)
      full(2) = eldfull
      left = taxbc
      do i = 1,5
         used(i) = min(left,cr(i))
         left = left-used(i)
         freed(i) = min(available,full(i))-used(i)
         available = available-min(available,full(i))
      enddo
c (c)(3). Gross up only the net additional credits, in order,
c from the first additional dollar. The elderly credit may fall
c when the capital gain deduction is restored. Only unused
c credits can be freed (57 FR 19254). Restoring income can
c increase the general credit beyond what was available.
      left = min(max(0.d0,sum(freed)),sum(cr-used))
      available = regtax
      covered = max(0.d0,base)
      do i = 1,5
         freed(i) = min(left,max(0.d0,freed(i)))
         left = left-freed(i)
         prior = covered
         if (freed(i).gt.0.d0) then
            available = available+freed(i)
            covered = min(restored,shield77(available,sepret,nfile))
         endif
         portion(i) = covered-prior
      enddo
      benefit = max(0.d0,restored-covered)
c (c)(4)-(5)(ii),(iv). Apply excess exemption in the same order.
c A reduction cannot consume credits unused even without the
c preferences. General credit uses exemption but never line 17.
      excess = max(0.d0,offset-benefit)
      carry = 0.d0
      do i = 1,5
         reduction = min(freed(i),.15d0*max(0.d0,portion(i)-excess))
         excess = max(0.d0,excess-portion(i))
         unused = cr(i)-used(i)
         if (i.gt.1) carry = carry+max(0.d0,unused-reduction)
      enddo
      min77 = max(0.d0,.15d0*(benefit-offset)-carry)
      end
