      subroutine matax(data,comnew,statax,law)
      implicit double precision (A-H,O-Z)
      dimension data(255),comnew(255)
      entry mitax(data,comnew,statax,law)
      entry mntax(data,comnew,statax,law)
      entry mstax(data,comnew,statax,law)
      entry motax(data,comnew,statax,law)
      entry mttax(data,comnew,statax,law)
      entry netax(data,comnew,statax,law)
      entry nhtax(data,comnew,statax,law)
      entry njtax(data,comnew,statax,law)
      entry nmtax(data,comnew,statax,law)
      entry nytax(data,comnew,statax,law)
      entry nctax(data,comnew,statax,law)
      entry ndtax(data,comnew,statax,law)
      do 1 i=1,255
      data(i) = data(i)
1     comnew(i) = comnew(i)
      statax = 0
      return
      end
