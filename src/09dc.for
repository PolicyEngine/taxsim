                                                      
      subroutine dctax77(d,c, statax,law)
c guessed bbrack,xmp
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical in,dcelc,lowok
      common/mrhc/mrh
      common/xcom/xa(55)
      dimension xmp(1977:last)
c  ylowj,ylows,ylowh through 2017(2018+ Low Income tax crd eliminated)          
      dimension ylowj(0:4,1987:2017),xtra(1987:2017)                            
      dimension ylows(0:2,1987:2017), ylowh(0:2,1987:2017)                      
      dimension v(255),cc(255)
      dimension d(255),c(255),aif92(1992:2012)                          
      dimension tab77(2,10), tab87(2,3), tab88(2,3)                             
     &,tab00(2,3),tab01(2,3),tab05(2,3),tab06(2,3),tab07(2,3),tab12(2,4)        
     &,tab15(2,5),tab16(2,6),tab22(2,7)                                                    
      dimension bbrack(3,2018:last),zbrmin(2018:last)                           
      integer dx2,sep                                                           
      dimension reic(2000:last)
      integer lowtab(10,56),lictab(10,14,2001:2013),irow,nex
c D-40 booklets, Low Income Credit Table, by federal exemptions:
c single, head of household, joint, separate; in each by the number
c of age 65 and blindness boxes. The 2002 table repeats 2001's.
      data ((lictab(i,irow,2001),i=1,10),irow=1,14)/
     & 204,281,356,434,517,629,746,858,974,1091,
     & 191,266,344,421,496,611,723,839,956,1068,
     & 176,254,331,406,484,588,704,821,933,1049,
     & 241,316,394,471,569,686,798,914,1031,1143,
     & 226,304,381,456,551,663,779,896,1008,1124,
     & 214,291,366,444,528,644,761,873,989,1102,
     & 0,434,513,629,746,858,974,1087,1203,1319,
     & 0,409,486,596,708,824,937,1053,1169,1282,
     & 0,386,464,558,674,787,903,1019,1132,1248,
     & 0,364,439,524,637,753,869,982,1098,1211,
     & 0,339,416,491,603,719,832,948,1061,1177,
     & 216,294,369,446,536,648,764,877,993,1109,
     & 194,269,346,424,499,614,727,843,959,1072,
     & 169,246,324,399,476,577,693,809,922,1038/
      data ((lictab(i,irow,2002),i=1,10),irow=1,14)/
     & 204,281,356,434,517,629,746,858,974,1091,
     & 191,266,344,421,496,611,723,839,956,1068,
     & 176,254,331,406,484,588,704,821,933,1049,
     & 241,316,394,471,569,686,798,914,1031,1143,
     & 226,304,381,456,551,663,779,896,1008,1124,
     & 214,291,366,444,528,644,761,873,989,1102,
     & 0,434,513,629,746,858,974,1087,1203,1319,
     & 0,409,486,596,708,824,937,1053,1169,1282,
     & 0,386,464,558,674,787,903,1019,1132,1248,
     & 0,364,439,524,637,753,869,982,1098,1211,
     & 0,339,416,491,603,719,832,948,1061,1177,
     & 216,294,369,446,536,648,764,877,993,1109,
     & 194,269,346,424,499,614,727,843,959,1072,
     & 169,246,324,399,476,577,693,809,922,1038/
      data ((lictab(i,irow,2003),i=1,10),irow=1,14)/
     & 221,306,389,474,588,712,839,963,1091,1218,
     & 211,294,379,464,569,697,821,948,1076,1199,
     & 199,284,369,451,554,678,806,933,1057,1184,
     & 266,349,434,528,652,779,903,1031,1158,1282,
     & 254,339,424,509,637,761,888,1016,1139,1267,
     & 244,329,411,496,618,746,873,997,1124,1248,
     & 0,566,689,817,944,1068,1196,1319,1447,1574,
     & 0,532,659,787,911,1038,1162,1289,1417,1541,
     & 0,502,629,753,881,1004,1136,1259,1383,1511,
     & 0,481,596,723,847,974,1102,1226,1353,1477,
     & 0,459,566,689,817,944,1068,1196,1319,1447,
     & 271,356,439,536,663,787,914,1038,1166,1293,
     & 251,334,419,506,629,757,881,1008,1136,1259,
     & 229,314,399,481,599,723,851,978,1102,1229/
      data ((lictab(i,irow,2004),i=1,10),irow=1,14)/
     & 221,306,389,474,588,712,839,963,1091,1218,
     & 211,294,379,464,569,697,821,948,1076,1199,
     & 199,284,369,451,554,678,806,933,1057,1184,
     & 266,349,434,528,652,779,903,1031,1158,1282,
     & 254,339,424,509,637,761,888,1016,1139,1267,
     & 244,329,411,496,618,746,873,997,1124,1248,
     & 0,566,689,817,944,1068,1196,1319,1447,1574,
     & 0,532,659,787,911,1038,1162,1289,1417,1541,
     & 0,502,629,753,881,1004,1136,1259,1383,1511,
     & 0,481,596,723,847,974,1102,1226,1353,1477,
     & 0,459,566,689,817,944,1068,1196,1319,1447,
     & 271,356,439,536,663,787,914,1038,1166,1293,
     & 251,334,419,506,629,757,881,1008,1136,1259,
     & 229,314,399,481,599,723,851,978,1102,1229/
      data ((lictab(i,irow,2005),i=1,10),irow=1,14)/
     & 241,334,424,524,663,798,937,1072,1211,1349,
     & 236,326,419,517,652,791,926,1064,1203,1338,
     & 229,321,414,506,644,779,918,1057,1192,1331,
     & 289,379,471,596,731,869,1004,1143,1282,1417,
     & 281,374,466,584,723,858,997,1136,1271,1409,
     & 276,369,459,577,712,851,989,1124,1263,1398,
     & 0,626,761,899,1038,1173,1312,1447,1586,1724,
     & 0,596,734,873,1008,1147,1282,1421,1559,1694,
     & 0,569,708,843,982,1117,1256,1394,1529,1668,
     & 0,543,678,817,952,1091,1229,1364,1503,1638,
     & 0,513,652,787,926,1064,1199,1338,1473,1612,
     & 291,384,474,599,738,873,1016,1147,1286,1424,
     & 286,376,469,592,727,866,1023,1139,1278,1413,
     & 279,371,464,581,719,854,993,1132,1267,1406/
      data ((lictab(i,irow,2006),i=1,10),irow=1,14)/
     & 201,282,363,444,567,693,819,945,1071,1197,
     & 190,271,352,433,550,676,802,928,1054,1180,
     & 179,260,341,422,532,658,784,910,1036,1162,
     & 242,323,404,504,630,756,882,1008,1134,1260,
     & 231,312,393,487,613,739,865,991,1117,1243,
     & 219,300,381,469,595,721,847,973,1099,1225,
     & 0,550,676,802,928,1054,1180,1306,1432,1558,
     & 0,515,641,767,893,1019,1145,1271,1397,1523,
     & 0,480,606,732,858,984,1110,1236,1362,1488,
     & 0,447,571,697,823,949,1075,1201,1327,1453,
     & 0,424,536,662,788,914,1040,1166,1292,1418,
     & 258,339,420,529,655,781,907,1033,1159,1285,
     & 246,327,408,511,637,763,889,1015,1141,1267,
     & 235,316,397,494,620,746,872,998,1124,1250/
      data ((lictab(i,irow,2007),i=1,10),irow=1,14)/
     & 183,259,325,417,531,645,759,873,987,1101,
     & 182,258,334,415,529,643,757,871,985,1099,
     & 174,250,326,403,517,631,745,859,973,1087,
     & 230,306,382,487,601,715,829,943,1057,1171,
     & 222,298,374,475,589,703,817,931,1045,1159,
     & 214,290,366,463,577,691,805,919,1033,1147,
     & 0,520,634,748,862,976,1090,1204,1318,1432,
     & 0,493,607,721,835,949,1063,1177,1291,1405,
     & 0,466,580,694,808,922,1036,1150,1264,1378,
     & 0,439,553,667,781,895,1009,1123,1237,1351,
     & 0,412,526,640,754,868,982,1096,1210,1324,
     & 240,316,392,502,616,730,844,958,1072,1186,
     & 232,308,384,490,604,718,832,946,1060,1174,
     & 224,300,376,478,592,706,820,934,1048,1162/
      data ((lictab(i,irow,2008),i=1,10),irow=1,14)/
     & 131,205,277,351,435,546,654,765,873,984,
     & 119,191,265,337,417,525,636,744,855,963,
     & 105,179,251,325,396,507,615,726,834,945,
     & 167,239,313,385,489,597,708,816,927,1035,
     & 153,227,299,373,468,579,687,798,906,1017,
     & 141,213,287,359,450,558,669,777,888,996,
     & 0,435,543,654,762,873,981,1092,1200,1311,
     & 0,397,507,615,726,834,945,1053,1164,1272,
     & 0,373,468,579,687,798,906,1017,1125,1236,
     & 0,347,432,540,651,759,870,978,1089,1197,
     & 0,323,395,504,612,723,831,942,1050,1161,
     & 191,265,337,417,525,636,744,855,963,1074,
     & 179,251,325,397,507,615,726,834,945,1053,
     & 165,239,311,385,486,597,705,816,924,1035/
      data ((lictab(i,irow,2009),i=1,10),irow=1,14)/
     & 148,227,306,385,495,613,732,850,969,1087,
     & 137,216,295,374,478,597,715,834,952,1071,
     & 126,205,284,363,462,580,699,817,936,1054,
     & 187,266,345,435,553,672,790,909,1027,1146,
     & 176,255,334,418,537,655,774,892,1011,1129,
     & 165,244,323,402,520,639,757,876,994,1113,
     & 0,481,600,718,837,955,1074,1192,1311,1429,
     & 0,447,565,684,802,921,1039,1158,1276,1395,
     & 0,412,531,649,768,886,1005,1123,1242,1360,
     & 0,386,496,615,733,852,970,1089,1207,1326,
     & 0,363,462,580,699,817,936,1054,1173,1291,
     & 228,307,386,496,615,733,852,970,1089,1207,
     & 217,296,375,480,598,717,835,954,1072,1191,
     & 206,285,364,463,582,700,819,937,1056,1174/
      data ((lictab(i,irow,2010),i=1,10),irow=1,14)/
     & 147,227,305,385,495,615,732,852,969,1089,
     & 137,215,295,373,480,597,717,834,954,1071,
     & 125,205,283,363,462,582,699,819,936,1056,
     & 189,267,347,438,558,675,795,912,1032,1149,
     & 177,257,335,423,540,660,777,897,1014,1134,
     & 167,245,325,405,525,642,762,879,999,1116,
     & 0,483,600,720,837,957,1074,1194,1311,1431,
     & 0,447,566,686,803,923,1041,1158,1278,1395,
     & 0,414,531,651,768,888,1005,1125,1242,1362,
     & 0,385,498,615,735,852,972,1089,1209,1326,
     & 0,363,462,582,699,819,936,1056,1173,1293,
     & 227,307,385,498,615,735,852,972,1089,1209,
     & 217,295,375,480,600,717,837,954,1074,1191,
     & 205,285,363,465,582,702,819,939,1056,1176/
      data ((lictab(i,irow,2011),i=1,10),irow=1,14)/
     & 151,231,309,389,501,621,738,858,975,1095,
     & 141,219,299,377,486,603,723,840,960,1077,
     & 129,209,287,367,468,588,705,825,942,1062,
     & 195,273,353,447,567,684,804,921,1041,1158,
     & 183,263,341,432,549,669,786,906,1023,1143,
     & 173,251,331,414,534,651,771,888,1008,1125,
     & 0,495,612,732,849,969,1086,1206,1323,1443,
     & 0,459,578,698,815,935,1053,1170,1290,1407,
     & 0,426,543,663,780,900,1017,1137,1254,1374,
     & 0,393,510,627,747,864,984,1101,1221,1338,
     & 0,371,474,594,711,831,948,1068,1185,1305,
     & 231,311,389,504,621,741,858,978,1095,1215,
     & 221,295,379,486,606,723,843,960,1080,1197,
     & 209,289,367,471,588,708,825,945,1062,1182/
      data ((lictab(i,irow,2012),i=1,10),irow=1,14)/
     & 163,249,333,429,555,684,810,939,1065,1194,
     & 155,239,325,414,543,669,798,924,1053,1179,
     & 145,231,315,402,528,657,783,912,1038,1167,
     & 207,291,377,492,621,747,876,1002,1131,1257,
     & 197,283,367,480,606,735,861,990,1116,1245,
     & 189,273,359,465,594,720,849,975,1104,1230,
     & 0,531,657,786,912,1041,1167,1296,1422,1551,
     & 0,498,627,753,882,1008,1137,1263,1392,1518,
     & 0,468,594,723,849,978,1104,1233,1359,1488,
     & 0,435,564,690,819,945,1074,1200,1329,1455,
     & 0,405,531,660,786,915,1041,1170,1296,1425,
     & 243,329,420,549,675,804,930,1059,1185,1314,
     & 235,319,408,534,663,789,918,1044,1173,1299,
     & 225,311,395,522,648,777,903,1032,1158,1287/
      data ((lictab(i,irow,2013),i=1,10),irow=1,14)/
     & 169,259,347,456,588,723,855,990,1122,1257,
     & 163,251,341,444,579,711,846,978,1113,1245,
     & 155,245,333,435,567,702,834,969,1101,1236,
     & 217,305,395,525,660,792,927,1059,1194,1326,
     & 209,299,387,516,648,783,915,1050,1182,1317,
     & 203,291,381,504,639,771,906,1038,1173,1305,
     & 0,555,687,822,954,1089,1221,1356,1488,1623,
     & 0,525,660,792,927,1059,1194,1326,1461,1593,
     & 0,498,630,765,897,1032,1164,1299,1431,1566,
     & 0,468,603,735,870,1002,1137,1269,1404,1536,
     & 0,441,573,708,840,975,1107,1242,1374,1509,
     & 251,341,444,579,711,846,978,1113,1245,1380,
     & 245,333,435,567,702,834,969,1101,1236,1368,
     & 237,327,423,558,690,825,957,1092,1224,1359/
c 2014 single, head of household, joint.
      data ((lowtab(i,irow),i=1,10),irow=1,11)/
     & 171,261,349,459,591,726,858,993,1125,1260,
     & 165,253,343,447,582,714,849,981,1116,1248,
     & 157,247,335,438,570,705,837,972,1077,1239,
     & 219,307,397,528,663,795,930,1062,1197,1329,
     & 211,301,389,519,651,786,918,1053,1185,1320,
     & 205,293,383,507,642,774,909,1041,1176,1308,
     &   0,355,447,582,714,849,981,1116,1248,1383,
     &   0,321,417,549,684,816,951,1083,1218,1350,
     &   0,301,389,519,651,786,918,1053,1185,1320,
     &   0,279,368,486,621,753,888,1020,1155,1287,
     &   0,258,347,456,588,723,855,990,1122,1257/
c 2015 in the same order, then separate. Survivors use joint.
      data ((lowtab(i,irow),i=1,10),irow=12,25)/
     & 133,223,311,402,534,669,801,936,1068,1203,
     & 125,213,303,391,522,654,789,921,1056,1188,
     & 115,205,293,383,507,642,774,909,1041,1176,
     & 129,217,307,395,528,660,795,927,1062,1194,
     & 119,209,297,387,513,648,780,915,1047,1182,
     & 111,199,289,377,501,633,768,900,1035,1167,
     &   0,349,456,591,723,858,990,1125,1257,1392,
     &   0,327,426,558,693,825,960,1092,1227,1359,
     &   0,307,395,528,660,795,927,1062,1194,1329,
     &   0,285,375,495,630,762,897,1029,1164,1296,
     &   0,265,353,465,597,732,864,996,1131,1266,
     & 133,223,311,402,534,669,801,936,1068,1203,
     & 113,201,291,379,504,636,771,903,1038,1170,
     &  91,181,269,359,471,606,738,873,1005,1140/
c 2016 and 2017, D-40 booklets page 17, in the 2015 order.
      data ((lowtab(i,irow),i=1,10),irow=26,39)/
     & 135,227,317,414,549,687,822,960,1095,1233,
     & 127,217,309,399,537,672,810,945,1083,1218,
     & 117,209,299,391,522,660,795,933,1068,1206,
     & 133,223,315,408,546,681,819,954,1092,1227,
     & 123,215,305,397,531,669,804,942,1077,1215,
     & 115,205,297,387,519,654,792,927,1065,1200,
     &   0,353,465,603,738,876,1011,1149,1284,1422,
     &   0,331,435,570,708,843,981,1116,1254,1389,
     &   0,311,402,540,675,813,948,1086,1221,1359,
     &   0,289,381,507,645,780,918,1053,1191,1326,
     &   0,269,359,477,612,750,885,1023,1158,1296,
     & 135,227,317,414,549,687,822,960,1095,1233,
     & 115,205,297,387,519,654,792,927,1065,1200,
     &  93,185,273,367,486,624,759,897,1032,1170/
      data ((lowtab(i,irow),i=1,10),irow=40,53)/
     & 119,211,301,393,525,663,798,936,1071,1209,
     & 111,201,293,383,513,648,786,921,1059,1194,
     & 101,193,283,375,498,636,771,909,1044,1182,
     &  83,173,265,355,471,606,744,879,1017,1152,
     &  73,165,255,347,456,594,729,867,1002,1140,
     &  65,155,247,337,444,579,717,852,990,1125,
     &   0,279,371,492,630,765,903,1038,1176,1311,
     &   0,259,349,462,597,735,870,1008,1143,1281,
     &   0,237,329,429,567,702,840,975,1113,1248,
     &   0,217,307,399,534,672,807,945,1080,1218,
     &   0,195,287,377,504,639,777,912,1050,1185,
     & 119,211,301,393,525,663,798,936,1071,1209,
     &  99,189,281,371,495,630,768,903,1041,1176,
     &  77,169,259,351,462,600,735,873,1008,1146/
c 2014 separate, D-40 booklet page 13.
      data ((lowtab(i,irow),i=1,10),irow=54,56)/
     & 255,344,439,582,715,849,984,1116,1251,1383,
     & 248,336,438,573,705,840,972,1107,1239,1374,
     & 241,329,429,561,696,828,963,1095,1230,1362/
      dimension zbrmindep(2018:last)
c Dependent filer worksheet line 2 (D-40 booklets 2018-2024):
c earned income plus 350 (2018-21), 400 (2022-23), 450 (2024).
      data zbrmindep/4*350d0,2*400d0,2*450d0/
c      dimension astd(2018:2025)
c      data astd/65,70,64,64,64,62,65,64/

      dimension chcrklim(2,2018:last)
c Schedule ELC line 11 per child and the taxable income limit.
      data chcrklim/
     8  1000,750000, 1000,150000,
     &  1010,151900, 1020,153400,
     2  1045,157200, 1115,167400,
     4  1160,174300, 1200,180100/

                      
      data reic/
     & .1d0,4*.25d0,3*.35d0,7*.4d0,7*.4d0,2*.7d0,.85d0,
     5 1.00d0/
      data bbrack/1600.d0,1300.d0,1600.d0, 1650.d0,1300.d0,1650.d0,             
     &            1650.d0,1300.d0,1650.d0, 1700.d0,1350.d0,1700.d0,
     2            1750.d0,1400.d0,1750.d0, 1850.d0,1500.d0,1850.d0,
     4            1950.d0,1550.d0,1950.d0, 2000.d0,1600.d0,2000.d0/
      data zbrmin/1050.d0,3*1100.d0,1150.d0,1250d0,1300d0,1350d0/
      data tab77 /  1000.0d0, 2.0d0,  2000.0d0, 3.0d0,  3000.0d0, 4.0d0,        
     & 4000.0d0,  5.0d0,                                                        
     &  5000.0d0, 6.0d0, 10000.0d0, 7.0d0, 13000.0d0, 8.0d0, 17000.0d0,         
     & 9.0d0, 25000.0d0, 10.0d0,                                                
     &  1.e20, 11.0d0/                                                          
  

      data tab87/  10000.0d0, 6.0d0, 20000.0d0, 8.0d0, 1.e20, 10.0d0/           
      data tab88/  10000.0d0, 6.0d0, 20000.0d0, 8.0d0, 1.e20, 9.50d0/           
      data tab00/  10000.0d0, 5.0d0, 20000.0d0, 7.5d0, 1.e20, 9.50d0/           
      data tab01/  10000.0d0, 5.0d0, 30000.0d0, 7.5d0, 1.e20, 9.30d0/           
      data tab05/  10000.0d0, 5.0d0, 30000.0d0, 7.5d0, 1.e20, 9.00d0/           
      data tab06/  10000.0d0, 4.5d0, 40000.0d0, 7.0d0, 1.e20, 8.70d0/           
      data tab07/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 1.e20, 8.50d0/           
      data tab12/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0,                          
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/                         
      data tab15/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 7.0d0,        
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/                         
      data tab16/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 6.5d0,        
     &            350000.0d0, 8.5d0,      1.e6, 8.75d0,   1.e20, 8.95d0/
      data tab22/10000.d0,4.d0,  40000.d0,6.d0,  60000.d0,6.5d0,
     &          250000.d0,8.5d0,500000.d0,9.25d0,1.e6, 9.75d0,
     &          1e20,    10.75d0/        
      data aif92/                                                               
     &   1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0, 1.212d0,             
     &   1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0, 1.395d0,             
     &   1.4270d0, 1.4595d0, 1.5050d0, 1.5640d0, 1.5995d0, 1.668d0,             
     & 2*1.6955d0, 1.7365d0/                                                    
c 2018+ personal exemptions eliminated                                          
      data xmp/                                                                 
     &   10*750.0d0,  885.0d0, 1025.0d0, 1160.0d0, 1270.0d0,15*1370.0d0,        
     &   2*1500.0d0,6*1675.d0, 1725.0d0, 3*1775.0d0,7*0.d0,las*0.d0/                     
c     starting points for low income credit                                     
c low income credit numbers for 1998 are only guessed                           
c 2018+ low income credit is eliminated                                         
      data ylowj/                                                               
     & 227.4d0,284.7d0,267.6d0,250.5d0,233.40d0,293.0d0,266.0d0,                
     & 242.0d0,215.0d0,191.0d0,293.0d0,260.0d0,227.0d0,194.0d0,                 
     & 158.0d0,302.0d0,263.0d0,227.0d0,191.0d0,152.0d0,                         
     & 317.0d0,272.0d0,230.0d0,188.0d0,143.0d0,353.0d0,311.0d0,                 
     & 272.0d0,233.0d0,191.0d0,371.0d0,329.0d0,290.0d0,251.0d0,                 
     & 209.0d0,392.0d0,353.0d0,317.0d0,281.0d0,242.0d0,410.0d0,                 
     & 371.0d0,335.0d0,299.0d0,260.0d0,425.0d0,389.0d0,356.0d0,                 
     & 323.0d0,287.0d0,449.0d0,413.0d0,380.0d0,347.0d0,311.0d0,                 
     &           455.0d0,  430.0d0,   397.0d0,  366.0d0,  332.0d0,              
     &           479.0d0,  446.0d0,   415.0d0,  386.0d0,  353.0d0,              
     &           411.0d0,  384.0d0,   359.0d0,  334.0d0,  306.0d0,              
     &           434.0d0,  409.0d0,   386.0d0,  364.0d0,  339.0d0,              
     &           434.0d0,  409.0d0,   386.0d0,  364.0d0,  339.0d0,              
     &           566.0d0,  532.0d0,   502.0d0,  481.0d0,  459.0d0,              
     &           566.0d0,  532.0d0,   502.0d0,  481.0d0,  459.0d0,              
     &           626.0d0,  596.0d0,   569.0d0,  543.0d0,  513.0d0,              
     &           550.0d0,  515.0d0,   480.0d0,  447.0d0,  424.0d0,              
     &           520.0d0,  493.0d0,   466.0d0,  439.0d0,  412.0d0,              
     &           435.0d0,  397.0d0,   373.0d0,  347.0d0,  323.0d0,              
     &           481.0d0,  447.0d0,   412.0d0,  386.0d0,  363.0d0,              
     &           483.0d0,  447.0d0,   414.0d0,  385.0d0,  363.0d0,              
     &           495.0d0,  459.0d0,   426.0d0,  393.0d0,  371.0d0,              
     &           531.0d0,  498.0d0,   468.0d0,  435.0d0,  405.0d0,              
     &           555.0d0,  525.0d0,   498.0d0,  468.0d0,  441.0d0,              
     &           355.0d0,  321.0d0,   301.0d0,  279.0d0,  258.0d0,              
     &           349.0d0,  327.0d0,   307.0d0,  285.0d0,  265.0d0,              
     &           353.0d0,  331.0d0,   311.0d0,  289.0d0,  269.0d0,              
     &           279.0d0,  259.0d0,   237.0d0,  217.0d0,  195.0d0/              
                                                                                
      data ylows/93.30d0,112.8d0,104.70d0,116.0d0,101.0d0, 83.0d0,              
     & 116.0d0, 92.00d0,  68.0d0,  122.0d0,  95.0d0,  65.0d0,                   
     & 131.0d0, 101.0d0,  68.0d0,  152.0d0, 125.0d0,  95.0d0,                   
     & 161.0d0, 134.0d0, 104.0d0,  173.0d0, 149.0d0, 122.0d0,                   
     & 182.0d0, 158.0d0, 131.0d0,  191.0d0, 170.0d0, 146.0d0,                   
     & 206.0d0, 185.0d0, 161.0d0,  211.0d0, 181.0d0, 164.0d0,                   
     & 221.0d0, 203.0d0, 182.0d0,  191.0d0, 179.0d0, 164.0d0,                   
     & 204.0d0, 191.0d0, 176.0d0,  204.0d0, 191.0d0, 176.0d0,                   
     & 221.0d0, 211.0d0, 199.0d0,  221.0d0, 211.0d0, 199.0d0,                   
     & 241.0d0, 236.0d0, 229.0d0,  201.0d0, 190.0d0, 179.0d0,                   
     & 183.0d0, 182.0d0, 174.0d0,  131.0d0, 119.0d0, 105.0d0,                   
     & 148.0d0, 137.0d0, 126.0d0,  147.0d0, 137.0d0, 125.0d0,                   
     & 151.0d0, 141.0d0, 129.0d0,  163.0d0, 155.0d0, 145.0d0,                   
     & 169.0d0, 163.0d0, 155.0d0,  171.0d0, 165.0d0, 157.00d0,                  
     & 133.0d0, 125.0d0, 115.0d0,  133.0d0, 127.0d0, 117.0d0,                   
     & 119.0d0, 111.0d0, 101.0d0/                                               
      data ylowh/40.2d0,143.7d0,135.6d0,140.0d0,122.0d0,107.0d0,                
     & 134.0d0, 110.0d0, 86.0d0,  137.0d0, 107.0d0,  80.0d0,                    
     & 146.0d0, 113.0d0, 83.0d0,  170.0d0, 140.0d0, 113.0d0,                    
     & 185.0d0, 155.0d0,128.0d0,  200.0d0, 173.0d0, 149.0d0,                    
     & 212.0d0, 185.0d0,161.0d0,  224.0d0, 200.0d0, 179.0d0,                    
     & 239.0d0, 215.0d0,194.0d0,  248.0d0, 218.0d0, 200.0d0,                    
     & 263.0d0, 242.0d0,224.0d0,  226.0d0, 211.0d0, 199.0d0,                    
     & 241.0d0, 226.0d0,214.0d0,  241.0d0, 226.0d0, 214.0d0,                    
     & 266.0d0, 254.0d0,244.0d0,  266.0d0, 254.0d0, 244.0d0,                    
     & 289.0d0, 281.0d0,276.0d0,  242.0d0, 231.0d0, 219.0d0,                    
     & 230.0d0, 222.0d0,214.0d0,  167.0d0, 153.0d0, 141.0d0,                    
     & 187.0d0, 176.0d0,165.0d0,  189.0d0, 177.0d0, 167.0d0,                    
     & 195.0d0, 183.0d0,173.0d0,  207.0d0, 197.0d0, 189.0d0,                    
     & 217.0d0, 209.0d0,203.0d0,  219.0d0, 211.0d0, 205.0d0,                    
     & 129.0d0, 119.0d0,111.0d0,  133.0d0, 123.0d0, 115.0d0,                    
     &  83.0d0,  73.0d0, 65.0d0/                                                
c ylowrt for 1989 should be 51                                                  
      data xtra/ 60.9d0,   54.0d0,   51.0d0,  45.0d0, 48.0d0, 57.0d0,           
     &           57.0d0,   63.0d0,   69.0d0,  72.0d0, 78.0d0, 85.0d0,           
     &           86.0d0,   84.0d0, 2*77.0d0,2*85.0d0, 93.0d0, 81.0d0,           
     &         114.0d0,2*119.0d0,2*120.0d0,126.0d0,3*109.0d0,2*92.0d0/          
c disqualified income limit for the eitc                                        
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c D-40 gives survivors the joint deduction without income splitting.
      mstd=mst
      if(law.ge.2015) mstd=mstsurv(mst)
      nfile = int(filing(mstd,1.,2.,3.,2.))

C  AGI                                  
      addit=0
      subtra=0                                        
      if(law.le.1981) then                                                      
c The exclusion to add back is the federal year's. With option 49 at
c 14, which leaves interest out of the federal return, stay with the
c state year's.
        iexyr=int(d(101))
        if(int(extnd(49)).eq.14) iexyr=law
        addit=divexc(d,c,iexyr)+c(12)+c(14)+d(30)
        subtra=c(78)+d(22)+d(26)                                     
        agi=c(2)+addit-subtra                                              
      else                                                                      
        agi=c(2)-d(22)                                                  
        if(law.ge.1982.and.law.le.1986) agi = agi + c(32)                  
        if(law.ge.1984)agi=agi-c(79)  
c  government employee pension exclusion                                        
c (TaxSim does not use this exclusion if a pension is                           
c  specifically from government)                                                
c     if(law.ge.1986) agi = agi - min(3000.*d(9),d(72)+d(20))          
      endif                                                                     
c For 2021+ unemployment provided by the federal government/DC/any other state, 
c are excluded in the computation of District gross income.                     
      if(law.ge.2021) agi = agi - c(78)
c  Standard Deduction                                                           
      if(law.le.1981) then                                                      
        stded = twn(.1d0*agi,0.0d0,1000.d0/sep)                                 
      else if(law.ge.1982.and.law.le.1986) then                                 
        stded = 1000.d0/sep                                                     
      else if(law.ge.1987.and.law.le.2005) then                                 
        stded = 2000.d0/sep                                                     
      else if(law.eq.2006.or.law.eq.2007) then                                  
        stded = 2500.d0/sep                                                     
      else if(law.eq.2008.or.law.eq.2009) then                                  
c D-40 line 17 includes real estate taxes claimed as part of
c the federal standard deduction.
        stded = 4000.d0/sep + c(242)
      else if(law.ge.2010.and.law.le.2012) then                                 
        stded = 4000.d0/sep                                                     
      else if(law.eq.2013) then                                                 
        stded = 4100.d0/sep                                                     
      else if(law.eq.2014) then                                                 
        stded = 4150.d0/sep                                                     
      else if(law.ge.2015.and.law.le.2016) then                                 
        if(mst.eq.2.or.mstd.eq.5) then
          stded = 8350.                                                         
        else if(mst.eq.4.or.mst.eq.7) then                                      
          stded = 6500.                                                         
        else                                                                    
          stded = 5200.                                                         
        endif                                                                   
      else if(law.eq.2017) then                                                 
        if(mst.eq.2.or.mstd.eq.5) then
          stded = 10275.                                                        
        else if(mst.eq.4.or.mst.eq.7) then                                      
          stded = 7800.                                                         
        else                                                                    
          stded = 5650.                                                         
        endif                                                                   
      else if(law.ge.2018) then
        blind=0
        if(d(205).ge.65)blind=blind+1
        if(d(206).ge.65)blind=blind+1                                                 
        if(mstd.ne.mst) blind=d(9)+d(10)
        stded = (zbrack(nfile,law)/sep+bbrack(nfile,law)*blind)
        if(d(105).gt.0) then                                                 
c   stded calculations for dependent returns                                    
c D-40 Standard Deduction Worksheet for Dependent Filers: line 4a is
c the smaller of line 2 (the larger of zbrmin and earned income plus
c zbrmindep) and line 3 (basic amount); line 4b adds the aged/blind.
           earnkd = d(11)+max(0.0d0,d(17)-d(124))
           earnkd = earnkd + zbrmindep(law)
           stded = min(zbrack(nfile,law)/sep,max(zbrmin(law),earnkd))
     &           + bbrack(nfile,law)*blind
        endif                                                                   
      endif                                                                     
      deduc = stded                                                             
c  Itemized Deductions                                                          
      xitded = 0.                                                               
c Law 8-17 requires the federal election starting in 1989.
c Before then use allowable expenses before the federal election,
c excluding income tax, if they exceed the local standard amount.
      if(law.lt.1989.or.(c(26).gt.0.and.c(30).gt.0)) then
       if(law.lt.1989) then
        xitded=c(30)
        if(int(extnd(49)).ne.50) xitded=xitded-d(50)
        if(law.le.1981) then
c The 15% limit applies to the full eligible gift, including
c cash and property on a separate D.C. itemized return.
c Exclude disallowed d(60) from gift before applying the 15% cap.
           d60=0d0
           if(int(extnd(49)).ne.60) d60=d(60)
           gift=c(23)
           if(d(101).le.1986) gift=max(c(23),c(231))
           if(in(int(d(101)),1982,1986)) gift=c(21)+c(22)
           gift=max(0d0,gift-d60)
           xitded=xitded-d60-c(25)
     &        -max(gift-.15d0*max(agi,0d0),0d0)
        endif
       else if(law.le.2017.or.int(extnd(49)).eq.50) then
        xitded=max(0.0d0,c(24)-d(50)*c(24)/c(30))
c Option 49 at 50 leaves the state tax out of the federal
c deductions, so D.C. has none to take out in any year.
        if(law.eq.2004.or.law.eq.2007.or.int(extnd(49)).eq.50) then
c From 2018 Schedule A caps income or sales tax together with
c property taxes. Give property taxes first use of the cap.
          if(d(101).ge.2018) then
            proptx=0d0
            if(int(extnd(49)).ne.51) proptx=d(51)
            if(int(extnd(49)).ne.54) proptx=proptx+d(54)
            xitded=max(0d0,c(24)-max(0d0,c(215)-proptx))
          else if(int(extnd(49)).eq.50) then
            xitded=c(24)
          endif
        endif
       else if (law.ge.2018) then                                               
        sttax = min(10000.d0/sep,d(51)+d(50)+d(54))                    
        xitded = c(30) - min(d(50),sttax - (d(51)+d(54)))         
       endif                                                                    
       if(law.ge.2011) then
c D.C. Law 19-21 introduced the 5% limit in 2011.
          call dcitemlim(d,c,agi,sep,xitded,int(extnd(49)))
       endif                                                                    
       tol=64d0*epsilon(1d0)*(abs(c(30))+abs(d(50))+abs(d(60))+
     &    abs(c(25))+abs(agi)+abs(stded))
       if(law.lt.1989.and.xitded.le.stded+tol) then
          xitded=0d0
       else
          deduc=xitded
       endif
      endif                                                                     
c  Taxpayer MUST itemize deductions if he itemized on his Fed Return            
      ided = int(d(4))                                                       
      if(ided.eq.-2.and.law.eq.1999) xitded=0                                   
c  Exemptions                                                                   
c  exemptions equal to exemptions of irs code with modifications                
      amnt=xmp(law)                                                             
      exemp=(d(7)+d(8)+d(9)+d(10))*amnt 
      if(mstd.eq.4.or.mst.eq.7)exemp= exemp+ amnt
      if(d(105).gt.0) exemp = 0.d0                                           
c 2015-2017 Exemption phaseout                                                  
      if(law.ge.2015.and.law.le.2017) then                                      
         exmphl = 150000.                                                       
         ratio = 0.                                                             
         if(agi.gt.275000.d0) ratio = 1.                                        
         if(agi.gt.exmphl.and.agi.le.275000.d0)                                 
     &      ratio = min(1.0d0,.02*max(0.0d0,agi-exmphl)/(2500.d0/sep))          
         amphs =  ratio * exemp                                                 
         exemp = exemp - amphs                                                  
      endif                    
c  Taxable Income                                                               
      taxinc=max(0.0d0,agi-deduc-exemp)                                         
c The cut to 9% planned for 2004 came in 2005. The 2004 D-40
c booklet, page 11, has 9.3% (DC Code 47-1806.03(a)(5) and (6)).
      if(law.le.1986) then                                                      
        call look(tab77,taxinc,10,n,statax,1.0d0,0.0d0,rt,d)                 
      else if(law.eq.1987) then                                                 
        call look(tab87,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.1988.and.law.le.1999) then                                 
        call look(tab88,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.eq.2000) then                                                 
        call look(tab00,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.2001.and.law.le.2004) then
        call look(tab01,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.eq.2005) then
        call look(tab05,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.eq.2006) then                                                 
        call look(tab06,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.2007.and.law.le.2011) then                                 
        call look(tab07,taxinc,3,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.2012.and.law.le.2014) then                                 
        call look(tab12,taxinc,4,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.eq.2015) then                                                 
        call look(tab15,taxinc,5,n,statax,1.0d0,0.0d0,rt,d)                  
      else if(law.ge.2016.and.law.le.2021) then                                                 
        call look(tab16,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)
      else if(law.ge.2022) then
        call look(tab22,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)
      endif      
      if(mst.eq.2.and.agi.gt.0) then
         if(law.ge.2021) then 
            pui=d(82)-d(180)
            sui=d(180)                                            
         else
            pui=0
            sui=0
         endif
         v=d
         cc=c
         ownh=0d0
         ownw=0d0
         splagi=agi+d(82)-c(78)
         if(law.le.2010) then
c Calculation J of the D-40 from 2001, before then its columns A and
c B. Years from 2011 keep the older split.
c Line d: from 1984 agi already leaves out taxable benefits, so
c splitagi must not add them to the older spouse's column.
            splagi=agi
            if(law.ge.1984) cc(79)=0d0
c Federal AGI had no self-employment tax deduction before 1990.
            if(int(d(101)).lt.1990) cc(209:210)=0d0
c nlaw restored option 49's input. agi doesn't have it.
            i49=int(extnd(49))
            if(any(i49.eq.[17,20,72,211,212,214,215])) v(i49)=0d0
            if(i49.eq.11) v(85:86)=0d0
            if(i49.eq.17) v(216)=0d0
c With option 79 the federal year can exclude some unemployment.
c Give each spouse the taxable part.
c Through 1986 the federal exclusion applies to the household.
c Prorate by receipts. Without sui, splitagi halves the total.
            if(int(d(101)).le.1986) then
               if(d(82).gt.0d0) v(180)=c(78)*(d(180)/d(82))
            else
               uiex=0d0
               if(int(d(101)).eq.2009) uiex=2400d0
               if(int(d(101)).eq.2020) uiex=10200d0
               if(c(78).lt.d(82)) v(180)=max(0d0,v(180)-uiex)
               v(180)=min(v(180),c(78))
            endif
            v(82)=c(78)
c Through 1981 agi leaves out unemployment pay.
            if(law.le.1981) then
               v(82)=0d0
               v(180)=0d0
            endif
c Line g: each spouse's own exemptions, with the one for age 65.
c The form doesn't say whose the dependents' are. They stay with
c the deduction, which line f lets the couple share as they like.
            ownh=amnt
            ownw=amnt
            if(d(205).ge.65d0) ownh=2d0*amnt
            if(d(206).ge.65d0) ownw=2d0*amnt
c From 1982 to 2000 each spouse has half of the standard deduction:
c 500 in D.C. Law 4-118, 1000 in Law 7-29 and on line 6 of the D-40.
c The booklets from 2002 let the couple share it as they like.
            if(law.ge.1982.and.law.le.2000.and.deduc.eq.stded) then
               ownh=ownh+.5d0*stded
               ownw=ownw+.5d0*stded
            endif
         endif
         call splitagi(splagi,pui,sui,v,cc,agih,agiw)
c         agih=agih-xa(35)
c         agiw=agiw-xa(36)
         dedex=deduc+exemp
c         dedexh=min(agih,.5*dedex)
c         dedexw=min(agiw,.5*dedex)
         call dedalloc(agih-ownh,agiw-ownw,dedex-ownh-ownw,
     &                 taxinh,taxinw)
c         wloss=min(0d0,agiw-dedexw)
c         hloss=min(0d0,agih-dedexh)
c         taxinh=agih-dedexh+hloss-xa(34)
c         taxinw=agiw-dedexw+wloss-xa(35)
c https://github.com/PolicyEngine/policyengine-taxsim/issues/398
         call dcstax(law,taxinh,taxinw,taxbc,d,rth,rtw)
         call pickrt(rt,rth,rtw,statax,taxbc)
         statax = min(statax,taxbc)
      if(int(extnd(30)).eq.109) then 
         write(*,*)'xd0',int(agih),int(agiw)
         write(*,*)'xd1',int(dedexh),int(dedexw)
         write(*,*)'xd2',int(wloss),int(hloss)
         write(*,*)'xd3',int(taxinh),int(taxinw)
         write(*,*)'xd4',int(taxbc),int(statax)
      endif
      else
         dedex=0d0
         hloss=0d0
         wloss=0d0
         taxinh=0d0
         taxinw=0d0
      endif                                                                     
      taxbc=statax
     
c  Credits                                                                      
      credit = 0.                                                               
c  Credit for D.C. campaign contributions through 1988                          
      polcr=0.                                                                  
      if(law.le.1982) then                                                      
        polcr=twn(.5d0*c(25),0.0d0,25.d0*d(7))                          
      elseif(law.ge.1983.and.law.le.1988) then                                  
        polcr=twn(.5d0*c(25),0.0d0,50.d0*d(7))                          
      endif                                                                     
c  Credit for child care expenses 6% of employment related expenses             
c  for years ..-1980,                                                           
c  30% of the credit allowed on the Federal form for 1981-1988                  
c  32% of the credit allowed on the Federal form for 1989-1999                  
      chcr = 0.                                                                 
c  if(law.le.1981) chcr = .06*c(76)                                        
      if(law.ge.1982.and.law.le.1988) then                                      
         chcr = c(176)*.3                                                  
      else                                                                      
         chcr = c(176)*.32                                                 
      endif

c  Credit for Keep Child Care Affordable
      if(law.ge.2018) then
         if(dcelc(taxinc,chcrklim(2,law),d,c,law,
     &            int(extnd(49)),abs(deduc)+abs(exemp))) then
            chcrkca=min(chcrklim(1,law)*ndeplt(4,d),d(64))
         else
            chcrkca=0d0
         endif
         chcr=min(taxbc,chcr)+chcrkca
      endif
                        
      call dcschedh(d,c,law,hy,pcred)
c  low income tax credit in DC 1987-2017                                        
      ycr = 0.                                                                  
c The $.001 dividend adds under .0005 of tax, a cent of income more.
c Option 88 counts whole dollars: under 50 cents of taxable income
c (at most 15%) is none.
      taxtol=5d-4
      if(int(extnd(88)).gt.0) taxtol=.075d0
      lowok=c(52).le.taxtol.and.in(law,1987,2017)
c The booklets of 2010-13 bar the federal alternative minimum tax but
c don't ask for a federal tax of zero. Taxable Social Security, which
c D.C. AGI leaves out, can cause one.
      if(in(law,2010,2013).and.c(70).eq.0d0) lowok=.true.
c Income over the federal standard deduction and exemptions gets no
c credit, though a gain taxed at 0% or itemizing can leave no federal
c tax (D.C. Law 7-29). The D-40 booklets of 2002-09 test federal AGI
c (through 2001: gross income), those from 2010 D.C. AGI. At exactly
c the limit those of 1992-97, 1999 and 2001-09 give no credit ("less
c than"). Those from 2010 do ("less than or equal"). No booklet was
c found for 1987-91, 1998 and 2000: they follow the years around them.
c Through 2000 claimed dependents have a computation of their own that
c asks only for a federal tax of zero. Until 1997 their federal
c deduction is the wages, so income and limit are often equal.
c The forms are in whole dollars, as is this test with option 88.
      if(lowok.and.law.le.2013) then
        testagi=cleanfagi(d,c)
        if(law.ge.2010) testagi=agi-agimill(int(d(101)))/stflate(d)
        ceiling=c(177)+c(83)
        if(d(105).gt.0) ceiling=c(3)+exem(law)*d(7)
        if(int(extnd(88)).gt.0) then
          testagi=wdollar(testagi,d)
          ceiling=wdollar(ceiling,d)
        else
          testagi=wcent(testagi,d)
          ceiling=wcent(ceiling,d)
        endif
        lowok=testagi.lt.ceiling.or.(testagi.eq.ceiling.and.
     &    (law.ge.2010.or.(d(105).gt.0.and.law.le.2000)))
      endif
      if(in(law,2014,2017).and.d(105).eq.0) then
c DC AGI already excludes state refunds and taxable Social Security.
c D-40 (2014) counts dependents and blindness. From 2015 use
c the minimum filing requirement under DC Code 47-1806.04(e)(2).
        mfed=mstsurv(mst)
        nf=int(filing(mfed,1.,2.,3.,2.))
        if(law.eq.2014) then
          addage=1550d0
          if(nf.eq.2) addage=1200d0
          ceiling=zbrack(nf,law)/sep+addage*(d(9)+d(10))
     &           +exem(law)*(d(7)+d(8))
        else
          addage=1550d0
          if(nf.eq.2) addage=1250d0
          ceiling=zbrack(nf,law)+addage*d(9)+exem(law)*d(7)
          if(sep.eq.2) ceiling=exem(law)
        endif
        testagi=agi-agimill(int(d(101)))
        lowok=dnint(100d0*testagi).le.100d0*ceiling
     &        .and.c(70).eq.0d0
      endif
      if(lowok.and.d(105).lt.1) then
        allow=d(8)+d(10)+d(9)
        dx2=int(d(9)+d(10))
        if(mst.ne.2) dx2=min(dx2,2)
        if(law.ge.2014) then
c Age and blindness choose the row, federal exemptions the column.
c The 2014 table has no row for survivors. Later ones use joint.
          irow=1+dx2
          if(mfed.eq.4.or.mfed.eq.7) irow=4+dx2
          if(mfed.eq.2.or.mfed.eq.5) irow=7+dx2
          if(law.ge.2015) irow=irow+11+14*(law-2015)
          if(sep.eq.2) irow=23+dx2+14*(law-2015)
          if(sep.eq.2.and.law.eq.2014) irow=54+dx2
          nex=int(d(7)+d(8))
          ycr=lowtab(min(nex,10),irow)
          if(nex.gt.10) ycr=ycr+(nex-10)*
     &       (lowtab(10,irow)-lowtab(9,irow))
        else if(law.ge.2001) then
c Survivors use the table for heads of household.
          irow=1+dx2
          if(mst.eq.4.or.mst.eq.5.or.mst.eq.7) irow=4+dx2
          if(mst.eq.2) irow=7+dx2
          if(sep.eq.2) irow=12+dx2
          nex=max(1,int(d(7)+d(8)))
          ycr=lictab(min(nex,10),irow,law)
          if(nex.gt.10) ycr=ycr+(nex-10)*
     &       (lictab(10,irow,law)-lictab(9,irow,law))
        else if(mstd.ne.mst) then
c Joint table for two exemptions, by age and blindness, then the
c other dependents.
          ycr=ylowj(dx2,law)+xtra(law)*(d(8)-1d0)
        else if(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then
          ycr = ylowj(dx2,law)/sep                                              
          ycr = ycr + xtra(law)*allow                                           
        else if(mst.eq.1) then                                                  
c  Low Income Credit for Single Taxpayers                                       
          ycr = ylows(dx2,law) + xtra(law)*allow                                
        else                                                                    
          ycr = ylowh(dx2,law) + xtra(law)*allow                                
        endif                                                                   
      else if(lowok.and.d(105).gt.0
     &        .and.wcent(c(3)-stded,d).gt.0d0) then
c The credit uses a different income. Keep the filer's bracket.
       filerate=rt
       if(law.eq.1987) then                                                     
        call look(tab87,c(3)-stded,3,n,ycr,1.0d00,-d(2),rt,d)        
       else if(law.ge.1988.and.law.le.1999) then                                
        call look(tab88,c(3)-stded,3,n,ycr,1.0d00,-d(2),rt,d)        
       else if(law.eq.2000) then
        call look(tab00,c(3)-stded,3,n,ycr,1.0d00,-d(2),rt,d)        
       else if(law.ge.2001.and.law.le.2004) then
        call look(tab01,c(3)-stded,3,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.eq.2005) then
        call look(tab05,c(3)-stded,3,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.eq.2006) then                                                
        call look(tab06,c(3)-stded,3,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.ge.2007.and.law.le.2011) then                                
        call look(tab07,c(3)-stded,3,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.ge.2012.and.law.le.2014) then                                
        call look(tab12,c(3)-stded,4,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.eq.2015) then                                                
        call look(tab15,c(3)-stded,5,n,ycr,1.0d0,-d(2),rt,d)         
       else if(law.ge.2016.and.law.le.2021) then                                
        call look(tab16,c(3)-stded,6,n,ycr,1.0d0,-d(2),rt,d)
       else if(law.ge.2022) then
        call look(tab22,c(3)-stded,6,n,ycr,1.0d0,-d(2),rt,d)
       endif                                                                    
       rt=filerate
c Test the federal filing limit without the dividend marker.
       if(law.ge.2014.and.wcent(cleanfagi(d,c),d).gt.
     &    wcent(c(3)+exem(law)*d(7),d)) ycr=0d0
      endif 
      credit = credit + chcr + polcr                                            
      statax=max(0.0d0,statax-credit)
      stat1 =max(0.0d0,statax-ycr)
c New in 2000 + earned income credit                                            
      earncr = 0                                                                
c D.C. Code 47-1806.04(f). The separate worksheet starts in
c 2015 and uses the qualifying child count even if EIC is zero.
      if(in(law,2000,2014).or.
     &   (law.ge.2015.and.numlt(19,d).gt.0)) then
         earncr=reic(law)*c(59)
      elseif(law.ge.2015) then
         call dcchildless(d,c,law,sep,earncr)
      endif
      stat2 = statax - earncr
c Taxpayer may not claim both the Low Income Credit and the EITC.               
      if(stat1.le.stat2) then                                                  
         statax=stat1 
         credit=credit+ycr+pcred            
      else           
         statax=stat2 
         credit=credit+earncr+pcred
      endif                        
c  Property tax credit is a refund
      statax = statax - pcred   
      return                                                                    
      end                                                                       
      subroutine dcchildless(d,c,law,sep,earncr)
c D.C. credit for filers without a qualifying child.
      implicit none
      integer law,sep
      double precision d(255),c(255),earncr,eicf,earned,dy,
     & tol,disqy,agimax,rate,maximum,limit,peak(2015:2025),
     & start(2015:2025)
c Annual D-40 starts. The statutory ceiling itself reaches zero.
      data start/18111,18292,18622,18862,19239,19489,19743,
     &           20532,21888,22566,23288/
c DC Code 47-1806.04(f)(4) uses the federal earned income amount.
c No qualifying child, 2015-25. Rev. Procs. 2014-61, 2015-53,
c 2016-55, 2018-18, 2018-57, 2019-44, 2021-23, 2021-45,
c 2022-38, 2023-34 and 2024-40, respectively.
      data peak/6580,6610,6670,6780,6920,7030,9820,7320,
     &          7840,8260,8490/
      earncr=0d0
c Section A. Either spouse may meet the age test.
      if(d(105).gt.0.or.sep.eq.2) return
      call eicage(law,d,eicf)
      if(eicf.eq.0d0) return
c 47-1806.04(f)(1)(C) disregards IRC 32(a)(2) but keeps 32(i).
c Filing Schedule E alone does not bar the credit.
      call eicinvest(d,c,disqy,tol)
      if(disqy-dy(law).gt.tol) return
      earned=c(37)
      agimax=max(earned,c(2))
c DC Code 47-1806.04(f)(1)(C)(ii) and 47-1804.07(c).
c Phase out the unrounded maximum, then limit the earnings
c credit to that amount (#361).
      rate=.0765d0
      if(law.eq.2021) rate=.153d0
      maximum=rate*peak(law)
      limit=maximum-.0848d0*max(0d0,agimax-start(law))
      earncr=max(0d0,min(rate*min(earned,peak(law)),limit))
      end

      subroutine dcstax(law,taxyh,taxyw,tax,d,rth,rtw)         
      implicit double precision (A-H,O-Z)
      logical in
      dimension tab77(2,10),tab87(2,3),tab88(2,3),tab08(2,3),tab12(2,4),        
     &tab00(2,3),tab01(2,3),tab05(2,3),tab06(2,3),tab15(2,5),
     &d(255),tab16(2,6),tab22(2,7)                                                      
      data tab77 /  1000.0d0, 2.0d0,  2000.0d0, 3.0d0,  3000.0d0, 4.0d0,        
     &              4000.0d0, 5.0d0,  5000.0d0, 6.0d0, 10000.0d0, 7.0d0,        
     &             13000.0d0, 8.0d0, 17000.0d0, 9.0d0, 25000.0d0,10.0d0,        
     &                 1.e20,11.0d0/                                            
      data tab87/  10000.0d0, 6.0d0, 20000.0d0, 8.0d0, 1.e20, 10.0d0/           
      data tab88/  10000.0d0, 6.0d0, 20000.0d0, 8.0d0, 1.e20,  9.5d0/           
      data tab00/  10000.0d0, 5.0d0, 20000.0d0, 7.5d0, 1.e20,  9.5d0/           
      data tab01/  10000.0d0, 5.0d0, 30000.0d0, 7.5d0, 1.e20,  9.3d0/           
      data tab05/  10000.0d0, 5.0d0, 30000.0d0, 7.5d0, 1.e20,  9.0d0/           
      data tab06/  10000.0d0, 4.5d0, 40000.0d0, 7.0d0, 1.e20,  8.7d0/           
      data tab08/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 1.e20,  8.5d0/           
      data tab12/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0,                          
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/                         
      data tab15/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 7.0d0,        
     &            350000.0d0, 8.5d0,     1.e20, 8.95d0/                         
      data tab16/  10000.0d0, 4.0d0, 40000.0d0, 6.0d0, 60000.0d0, 6.5d0,        
     &            350000.0d0, 8.5d0,      1.e6, 8.75d0,   1.e20, 8.95d0/        
      data tab22/10000.d0,4.d0,  40000.d0,6.d0,  60000.d0,6.5d0,
     &          250000.d0,8.5d0,500000.d0,9.25d0,1.e6, 9.75d0,
     &          1e20,    10.75d0/        

      if(law.le.1986) then                                                      
            call look2(tab77,taxyh,10,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab77,taxyw,10,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.eq.1987) then                                                 
            call look2(tab87,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab87,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.ge.1988.and.law.le.1999) then                                 
            call look2(tab88,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab88,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.eq.2000) then                                                 
            call look2(tab00,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab00,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.ge.2001.and.law.le.2004) then
            call look2(tab01,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab01,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.eq.2005) then
            call look2(tab05,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab05,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.eq.2006) then                                                 
            call look2(tab06,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab06,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.ge.2007.and.law.le.2011) then
            call look2(tab08,taxyh,3,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab08,taxyw,3,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.ge.2012.and.law.le.2014) then                                 
            call look2(tab12,taxyh,4,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab12,taxyw,4,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.eq.2015) then                                                 
            call look2(tab15,taxyh,5,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab15,taxyw,5,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(in(law,2016,2021)) then                                                 
            call look2(tab16,taxyh,6,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab16,taxyw,6,n,taxw,1.0d0,0.0d0,rtw,d)
      else if(law.ge.2022) then
            call look2(tab22,taxyh,7,n,taxh,1.0d0,0.0d0,rth,d)
            call look2(tab22,taxyw,7,n,taxw,1.0d0,0.0d0,rtw,d)
      endif
      tax=taxh+taxw
      return                                                                    
      end                                                                       
      logical function dcelc(taxinc,limit,d,c,law,i49,extra)
c DC Code 47-1806.15(d)(5) excludes income above the limit.
c The full limit does not apply to separate filers. Preserve
c their existing test until the separate threshold is modeled.
      implicit none
      integer law,i49,iyr,iyear,lawf
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      double precision xndx,amtpi,almnpx,egtrra,almzbr,almst,enders
      double precision gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision taxinc,limit,income,d(255),c(255),childtol
      double precision extra,factor,divoff,xndxa
c Option 49, PUF, or <=1986/2001-02 federal law already stripped .001.
      factor=1d0
      iyear=int(d(101))+int(extnd(79))
      if(iyear.gt.2025) then
         lawf=iyear
         if(int(extnd(21)).gt.1) lawf=int(extnd(21))
         factor=xndxa(lawf)/xndxa(2025)
      endif
      iyr=int(d(101))
      divoff=0d0
      if(.not.ispuf.and.i49.ne.12.and.iyr.gt.1986.and.
     &   iyr.ne.2001.and.iyr.ne.2002) divoff=.001d0/factor
      income=taxinc-divoff
      dcelc=income.le.limit+childtol(d,c,law,.false.,extra)
      if(int(d(3)).eq.2) dcelc=taxinc.lt.limit
      end

c DC Law 19-21 sec. 8012, effective 2011. D-40 Calculation F
c protects section 163(d) interest after the other limits.
      subroutine dcitemlim(d,c,agi,sep,xitded,i49)
      implicit none
      integer sep,i49,iyr,iyear,lawf
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      double precision xndx,amtpi,almnpx,egtrra,almzbr,almst,enders
      double precision gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision d(255),c(255),agi,xitded,testagi,excess
      double precision d61,fagi,casu,exempt,factor,divoff,xndxa
c Option 49, PUF, or <=1986/2001-02 federal law already stripped .001.
      factor=1d0
      iyear=int(d(101))+int(extnd(79))
      if(iyear.gt.2025) then
         lawf=iyear
         if(int(extnd(21)).gt.1) lawf=int(extnd(21))
         factor=xndxa(lawf)/xndxa(2025)
      endif
      iyr=int(d(101))
      divoff=0d0
      if(.not.ispuf.and.i49.ne.12.and.iyr.gt.1986.and.
     &   iyr.ne.2001.and.iyr.ne.2002) divoff=.001d0/factor
      testagi=agi-divoff
      fagi=c(2)-divoff
      excess=testagi-200000d0/sep
      if(excess.le.0d0) return
c Form 4684 applies the 10% floor to federal AGI.
      d61=d(61)
      if(i49.eq.61) d61=0d0
      casu=max(0d0,d61-100d0-.1d0*max(0d0,fagi))
      exempt=min(max(0d0,xitded),c(20)+c(236)+casu)
      xitded=exempt+max(0d0,xitded-exempt-.05d0*excess)
      end

      subroutine dctax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2023) then
         call dctax77(d,c,statax,law)
      elseif(law.ge.2024) then
         call dctax24(d,c,statax,law)
      endif
      return
      end
      subroutine testdedalloc
      implicit double precision(a-h,o-z)
      do i=1,3
         agit=i*1000-1000
         do j=1,3
            agis=j*1000-1000
            do k=1,3
               dedex=k*500
      call dedalloc(agit,agis,dedex,dedext,dedexs)
            enddo
         enddo
      enddo
      stop
      end
      
      subroutine dedalloc(agit,agis,dedex,taxint,taxins)
      implicit double precision(a-h,o-z)
      namelist/dc09/mst,dedex,agit,dedt,taxint,agis,deds,taxins,
     & pcredu,agix
      common/xcom/xa(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      if(.false.) then 
         if(agit.ge.agis) then 
            taxint=agit-dedex
            taxins=agis
         else
            taxint=agit
            taxins=agis-dedex
         endif
      else
         diff=abs(agit-agis)
         addsub=min(dedex,.5d0*diff)
         if(agit.ge.agis) then
            diff=agit-agis
            dedt=max(0d0,min(dedex,diff))
            rest=dedex-dedt
            dedt=dedt+.5*rest
            deds=max(0d0,dedex-dedt)
            taxint=agit-dedt
            taxins=agis-deds
         else
            diff=agis-agit
            deds=min(dedex,diff)
            rest=dedex-deds
            deds=deds+.5*rest
            dedt=dedex-deds
            taxint=agit-dedt
            taxins=agis-deds
         endif
      endif
      if(int(extnd(30)).eq.109) write(*,dc09)
      return 
      end
      subroutine dctax24(d,c, statax,law)
c guessed bbrack,xmp
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical in,dcelc
      common/mrhc/mrh
      common/xcom/xa(55)
      dimension d(255),c(255),tab22(2,7)                                                    
      dimension bbrack(3,2024:last),zbrmin(2024:last)                           
      integer dx2,sep                                                           
      dimension reic(2024:last)
      dimension zbrmindep(2024:last)

      dimension chcrklim(2,2024:last)
      data chcrklim/
     4  1160,174300,1200,180100/

c Dependent filer worksheet line 2 (D-40 booklet 2024): earned
c income plus $450. 2025 has no dependent worksheet.
      data zbrmindep/450d0,450d0/
      data reic/ .7d0,1.00d0/
      data bbrack/
     4            1950.d0,1550.d0,1950.d0, 2000.d0,2000.d0,2000.d0/
      data zbrmin/1300d0,1350d0/

      data tab22/10000.d0,4.d0,  40000.d0,6.d0,  60000.d0,6.5d0,
     &          250000.d0,8.5d0,500000.d0,9.25d0,1.e6, 9.75d0,
     &          1e20,    10.75d0/        

      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      mstd=mstsurv(mst)
      nfile = int(filing(mstd,1.,2.,3.,2.))
      blind = d(09)+d(10)                                                 
C  AGI                                  
      if(d(17).lt.-12000d0) then 
         sedis= (-d(17)-12000d0)
      else
         sedis=0d0
      endif
      agi=c(2)-d(22)-c(79)-c(78)+sedis                                                  

c  Standard Deduction                                                           
      if(law.le.2024) then 
         stded = (zbrack(nfile,law)/sep+bbrack(nfile,law)*blind)
      else
         if(mstd.ne.mst) then
            stded=30000+blind*1600
         elseif(mst.eq.2) then
            stded=30000+d(9)*1600
         elseif(mst.eq.4) then 
            stded=22500+d(9)*2000
         else
            stded=15000+d(9)*1600
            if(mst.eq.1) stded=stded+d(9)*400
         endif
      endif
c Dependent filers: 2024 D-40 worksheet lines 2-4c (see dctax77).
c From 2025 D.C. Code 47-1801.04(3A) and (44)(A)(v) give dependent
c filers the full basic standard deduction ($15,000, 2025 D-40 p. 4).
      if(d(105).gt.0.and.law.le.2024) then
c   stded calculations for dependent returns                                    
          earnkd = d(11)+max(0.0d0,d(17)-d(124))
          earnkd = earnkd + zbrmindep(law)
          stded = min(zbrack(nfile,law)/sep,max(zbrmin(law),earnkd))
     &          + bbrack(nfile,law)*blind
      endif                                                                   
      deduc = stded                                                             

c  Itemized Deductions                                                          
      xitded = 0.                                                               
      if(c(26).gt.0..and.c(30).gt.0) then                             
c Calculation F line d takes real estate tax from Schedule A
c line 5b. Before 2018 it is already outside the income tax line.
         xitded=c(24)-c(215)
         if(d(101).ge.2018.and.int(extnd(49)).ne.51)
     &      xitded=xitded+d(51)
         if(d(101).lt.1987) then
            xitded=c(24)
            if(int(extnd(49)).ne.50) xitded=xitded-d(50)
         endif
         xitded=max(0d0,xitded)
         call dcitemlim(d,c,agi,sep,xitded,int(extnd(49)))
         deduc = xitded                                                           
      endif                                                                     

c  Taxpayer MUST itemize deductions if he itemized on his Fed Return            
      ided = int(d(4))                                                       
      exemp=0

c  Taxable Income                                                               
      taxinc=max(0.0d0,agi-deduc-exemp)
      call look(tab22,taxinc,7,n,taxbcreg,1.0d0,0.0d0,rt,d)
      taxbcmb=1d20
      if(mst.eq.2.and.agi.gt.0) then                                            
         pui=d(82)-d(180)
         sui=d(180)
         call splitagi(c(2),0d0,0d0,d,c,agih,agiw)
         agih=agih-xa(35)
         agiw=agiw-xa(36)
         if(d(205).ge.62.and.d(206).lt.62) agih=agih-c(79)
         if(d(206).ge.62.and.d(205).lt.62) agiw=agiw-c(79)
         if(d(205).ge.62.and.d(206).ge.62) then 
             agih=agih-c(79)/2
             agiw=agiw-c(79)/2
         endif
         dedex=deduc+exemp
         dedexh=min(agih,.5*dedex)
         dedexw=min(agiw,.5*dedex)
         call dedalloc(agih,agiw,dedex,taxyh,taxyw)
c https://github.com/PolicyEngine/policyengine-taxsim/issues/398
         call look2(tab22,taxyh,7,n,taxh,1.0d0,0.0d0,rth,d)
         call look2(tab22,taxyw,7,n,taxw,1.0d0,0.0d0,rtw,d)
         if(int(extnd(30)).eq.109) then 
            write(*,*)"d1",int(agih),int(agiw)
            write(*,*)"d2",int(dedexh),int(dedexw)
            write(*,*)"d3",int(taxyh),int(taxyw)
            write(*,*)"d4",int(taxh),int(taxw)
         endif
         taxbcmb=taxh+taxw
      else
         dedex=0d0
         taxinh=0d0
         taxinw=0d0
      endif                                                                     
      
      call pickrt(rt,rth,rtw,taxbcreg,taxbcmb)
      taxbc=min(taxbcreg,taxbcmb)
 
c  Credit for child care expenses and Keep Child Care Affordable             
      chcrreg=c(176)*.32
      if(dcelc(taxinc,chcrklim(2,law),d,c,law,
     &         int(extnd(49)),abs(deduc)+sedis)) then
         chcrkca=min(chcrklim(1,law)*ndeplt(4,d),d(64))
      else
         chcrkca=0d0
      endif
      chcr=min(taxbc,chcrreg)+chcrkca

      call dcschedh(d,c,law,hy,pcred)
c D-40 lines 27d-e. A dependent parent is not an EIC child.
      if(numlt(19,d).gt.0) then
         earncr=reic(law)*c(59)
      else
         call dcchildless(d,c,law,sep,earncr)
      endif
      credno=chcrreg
      credref = chcrkca+earncr+pcred                                      
      statax = max(0d0,taxbc-credno)-credref
      return                                                                    
      end                                                                       

      subroutine dcschedh(d,c,law,hy,pcred)
c Schedule H, Homeowner and Renter Property Tax Credit
      implicit double precision (A-H,O-Z)
      common/times/zitem,ptax,txrate,h
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      integer sep
      dimension d(255),c(255),prop1(2,6),prop2(2,4)
      dimension prop(3,2014:2025)
      namelist/dc09/ptax,maxage,nqu,agix,pcredu,pcred
c Household income brackets through 2013, sections A and B.
      data prop1 /
     &    3000d0,.015d0,  5000d0,.020d0, 7000d0,.025d0,
     &   10000d0,.030d0, 15000d0,.035d0,   1d20,.040d0/
      data prop2 /
     &    5000d0,.010d0, 10000d0,.015d0, 15000d0,.020d0,
     &      1d20,.025d0/
c Federal AGI limits under 70 and at 70 or older, then credit cap.
      data prop/
     4 40000,60000,1000,
     5 40000,60000,1000,
     6 50000,60000,1000,
     7 50500,61900,1025,
     8 51000,62600,1025,
     9 55000,75000,1200,
     & 55700,75900,1200,
     1 56200,76700,1225,
     2 57600,78600,1250,
     3 61300,83700,1325,
     4 63900,87100,1375,
     5 66000,90000,1425/

c DC Code 47-1806.06(e)(2) uses one housing status on Dec. 31.
c With no date in TAXSIM, assume a filer reporting rent ended
c the year renting. Section A alone applies to that residence.
      maxage=max(d(205),d(206))
      pcred=0d0
      ptax=d(51)
      factor=1d0
      iyear=int(d(101))+int(extnd(79))
      if(iyear.gt.2025) then
         lawf=iyear
         if(int(extnd(21)).gt.1) lawf=int(extnd(21))
         factor=xndxa(lawf)/xndxa(2025)
      endif
      if(law.le.2013) then
c Schedule H lines d, f and g include business losses, the
c reported capital gain or loss and alimony received. Include
c the excluded portion of long-term gains in gross income.
         sep=1
         if(int(d(2)).eq.3.or.int(d(2)).eq.6) sep=2
         fullcg=d(68)+d(70)
         if(d(101).ge.1997) fullcg=fullcg+d(18)
         if(fullcg.gt.0d0) then
            hcg=fullcg
         elseif(d(101).le.1986) then
            clslim=3000d0/sep
            if(d(101).le.1977) clslim=2000d0/sep
            if(d(68).ge.0d0) then
               hcg=.5d0*fullcg
            elseif(d(70).ge.0d0) then
               hcg=fullcg
            else
               hcg=d(68)+.5d0*d(70)
            endif
            hcg=max(-clslim,hcg)
         else
            hcg=max(-3000d0/sep,fullcg)
         endif
         divh=d(12)
         if(.not.ispuf) divh=max(0d0,d(12)-.001d0/factor)
         hy=d(11)+divh+d(14)+d(17)+d(19)+d(20)+max(0d0,d(21))
     &      +d(23)+d(41)+d(79)+d(82)+d(91)+sum(d(211:215))+hcg
         hinc=dnint(max(0d0,hy)*100d0)/100d0
         if(hinc.gt.20000d0) return
c Section A disallows a rent share above household income.
c Keep 15% of rent to hundredths of a cent for the comparison.
         share=dnint(.15d0*d(160)*1d4)/1d4
         if(law.ge.2007.and.share.gt.hinc) share=0d0
         if(d(160).gt.0d0) ptax=share
         if(maxage.ge.62.or.d(10).gt.0d0) then
            pcred=ptax-tablk(prop2,4,hinc,d)*hinc
         elseif(law.eq.1977) then
c DC Law 2-45, sec. 4 limits section A to the first $400 of tax.
            base=min(ptax,400d0)
            if(hinc.lt.3000d0) then
               pcred=.80d0*(base-.02d0*hinc)
            elseif(hinc.lt.5000d0) then
               pcred=.70d0*(base-.03d0*hinc)
            elseif(hinc.lt.7000d0) then
               pcred=.60d0*(base-.04d0*hinc)
            endif
         else
            pcred=ptax-tablk(prop1,6,hinc,d)*hinc
            if(hinc.lt.3000d0) then
               pcred=.95d0*pcred
            else
               pcred=.75d0*pcred
            endif
         endif
c Law 2-130 replaced the 1977 schedule. Law 3-37 section 5(c)
c reinstated the $750 ceiling effective November 20, 1979.
         pcred=max(0d0,pcred)
         if(law.ne.1978) pcred=min(750d0,pcred)
      else
         if(d(160).gt.0d0) ptax=.20d0*d(160)
c Remove the synthetic dividend mill's effect on federal AGI before
c rounding to cents for the Schedule H brackets and ceilings.
c Federal law <=1986 and 2001-02 already stripped .001 from c(2).
         iyr=int(d(101))
         dmark=0d0
         if(.not.ispuf.and.int(extnd(49)).ne.12.and.iyr.gt.1986.and.
     &      iyr.ne.2001.and.iyr.ne.2002)
     &      dmark=min(.001d0/factor,max(0d0,c(4)))
         slope=1d0
         if(c(91).gt.0d0) slope=c(91)*factor
         agix=max(0d0,c(2)-dmark*slope)
         hinc=dnint(100d0*agix*factor)/100d0/factor
         nqu=0
         if(maxage.ge.70) nqu=1
         rate=.03d0
         if(nqu.eq.0) then
            if(law.ge.2019.and.hinc.ge.52000d0) then
               rate=.05d0
            elseif(hinc.ge.25000d0) then
               rate=.04d0
            endif
         endif
         pcredu=0d0
         if(hinc.le.prop(1+nqu,law)) pcredu=max(0d0,ptax-rate*agix)
         pcred=min(prop(3,law),pcredu)
      endif
c A dependent claimant must be at least 65.
      if(d(105).gt.0d0.and.d(205).lt.65d0) pcred=0d0
      if(law.ge.2024.and.int(extnd(30)).eq.109) write(*,dc09)
      end
