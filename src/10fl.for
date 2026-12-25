        subroutine fltax(d,c,statax,law)
        implicit double precision(a-h,o-z)
        dimension c(255),d(255)
        common/calc/x(25)
        statax=0d0
        c(74)=statax
        return
        end
