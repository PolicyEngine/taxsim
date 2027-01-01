      subroutine bldver(ver,cmt)
c Release version and git commit of this executable, which the version
c probe prints. A release also names the results' last column (out).
c tools/build.sh writes both into build/taxsim.f: the release is the
c version tag CI builds from, or none, and the commit is the
c checked-out commit. A build made without tools/build.sh reports
c unknown for both.
      character(len=*) ver,cmt
      ver='unknown'
      cmt='unknown'
      return
      end
