      block data blocvars
      parameter(nx=58)
      character(len=16) vars(2,nx)
      common/varsc/vars
      data vars/
     &  "taxsimid" ,"P", "year"     ,"P", "state"   ,"P","mstat"   ,"P",
     5  "page"     ,"P", "sage"     ,"P", "depx"    ,"P","dep13"   ,"P",
     9  "dep17"    ,"P", "dep18"    ,"P", "pwages"  ," ","swages"  ," ",
     3  "dividends","P", "intrec"   ," ", "stcg"    ," ","ltcg"    ," ",
     7  "otherprop"," ", "nonprop"  ," ", "pensions","P","gssi"    ,"P",
     1  "ui"       ,"P", "transfers","P", "rentpaid","P","proptax" ,"P",
     5  "otheritem"," ", "childcare","P", "mortgage","P","scorp"   ," ",
     9  "pbusinc"  ," ", "pprofinc" ," ", "sbusinc" ," ","sprofinc"," ",
     3  "idtl"     ,"P", "mtr"      ,"P", "pui"     ,"P","sui"     ,"P",
     7  "dep6"     ,"P", "dep19"    ,"P", "opt1"    ,"P","opt1v"   ," ",
     1  "opt2"     ,"P", "opt2v"    ," ", "age1"    ,"P","age2"    ,"P",
     5  "age3"     ,"P", "age4"     ,"P", "age5"    ,"P","age6"    ,"P",
     9  "age7"     ,"P", "age8"     ,"P", "age9"    ,"P","age10"   ,"P",
     3  "psemp"    ," ", "ssemp"   ," ","statefip"," ",
     6  "charcash" ,"P", "charprop" ,"P", "charother","P"/
       end
