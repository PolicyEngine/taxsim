c IRC 170(b)(1)(A), (C) and (G). Pub. 526 Worksheet 2.
c Ordinary public-charity cash reduces the 50% room for both
c capital gain property inputs. The flags for the marginal
c rate compare gifts with limits in whole cents.
      subroutine giftlimit(base,cash,asset,pchar1,pchar2)
      implicit none
      double precision base,cash,asset,pchar1,pchar2,room
      logical overcent
      pchar1=0d0
      pchar2=0d0
      if(overcent(cash,.6d0*base)) pchar1=1d0
      cash=min(cash,.6d0*base)
      room=max(0d0,.5d0*base-cash)
c With exactly 20% in cash the 30% limit on property binds.
      if(overcent(.3d0*base,room)) then
         if(overcent(asset,room).and..not.
     &      overcent(cash,.5d0*base)) pchar1=1d0
      else if(overcent(asset,.3d0*base)) then
         pchar2=1d0
      endif
      asset=min(asset,.3d0*base,room)
      end

c Cash and property gifts for a state that works out its own
c limit. nlaw restores the gift that option 49 leaves out.
      subroutine stategifts(d,cash,asset)
      implicit none
      double precision d(255),cash,asset
      double precision xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      integer i49
      i49=int(extnd(49))
      cash=merge(0d0,d(58),i49.eq.58)
      asset=merge(0d0,d(59),i49.eq.59)+merge(0d0,d(60),i49.eq.60)
      end

c Is x more than y, with each rounded to the nearest cent?
      logical function overcent(x,y)
      implicit none
      double precision x,y,rndup
      overcent=anint(100d0*rndup(x)).gt.anint(100d0*rndup(y))
      end

c CARES Act Sec. 2205 and CAA 2021 Div. EE Sec. 213.
c Elected cash uses the contribution base left after property.
      subroutine giftelect(base,cash,asset)
      implicit none
      double precision base,cash,asset
      asset=min(.3d0*base,max(0d0,asset))
      cash=min(max(0d0,cash),base-asset)
      end
