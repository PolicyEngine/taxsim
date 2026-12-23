c IRC 170(b)(1)(A), (C) and (G). Pub. 526 Worksheet 2.
c Ordinary public-charity cash reduces the 50% room for both
c capital gain property inputs. A gift at a limit isn't over it.
c Entries in cents put the limits on multiples of a tenth of a
c cent, so tol is far below any real excess.
      subroutine giftlimit(base,cash,asset,pchar1,pchar2)
      implicit none
      double precision base,cash,asset,pchar1,pchar2,room,tight
      double precision, parameter :: tol=1d-4
      pchar1=0d0
      pchar2=0d0
      if(cash.gt..6d0*base+tol) pchar1=1d0
      cash=min(cash,.6d0*base)
      room=max(0d0,.5d0*base-cash)
c With exactly 20% in cash the 30% limit on property binds.
      tight=.3d0*base-tol
      if(asset.gt..3d0*base+tol.and.room.ge.tight) pchar2=1d0
      if(asset.gt.room+tol.and.room.lt.tight.and.
     &   cash.le..5d0*base+tol) pchar1=1d0
      asset=min(asset,.3d0*base,room)
      end

c CARES Act Sec. 2205 and CAA 2021 Div. EE Sec. 213.
c Elected cash uses the contribution base left after property.
      subroutine giftelect(base,cash,asset)
      implicit none
      double precision base,cash,asset
      asset=min(.3d0*base,max(0d0,asset))
      cash=min(max(0d0,cash),base-asset)
      end
