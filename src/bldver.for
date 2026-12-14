      subroutine bldver(ver,cmt)
c Release version and git commit of this executable, which the version
c probe prints. tools/build.sh writes both into build/taxsim.f: the
c release is the version tag CI builds from, or none, and the commit
c is the checked-out commit. A build made without tools/build.sh
c reports unknown for both.
      character(len=*) ver,cmt
      ver='unknown'
      cmt='unknown'
      return
      end
