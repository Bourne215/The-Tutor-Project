*************************************************************************
* Variable creation
*************************************************************************
use online_tutoringB.dta, clear

bysort grade: egen diagmath_spring_mA=mean(diagmath_spring) if treatment==0
bysort grade: egen diagmath_spring_m=mean(diagmath_spring_mA)
bysort grade: egen diagmath_spring_sdA=sd(diagmath_spring) if treatment==0
bysort grade: egen diagmath_spring_sd=mean(diagmath_spring_sdA)
gen diagmath_spring_s=(diagmath_spring - diagmath_spring_m)/diagmath_spring_sd

bysort grade: egen diagread_spring_mA=mean(diagread_spring) if treatment==0
bysort grade: egen diagread_spring_m=mean(diagread_spring_mA)
bysort grade: egen diagread_spring_sdA=sd(diagread_spring) if treatment==0
bysort grade: egen diagread_spring_sd=mean(diagread_spring_sdA)
gen diagread_spring_s=(diagread_spring - diagread_spring_m)/diagread_spring_sd

bysort grade: egen IAR_math_mA=mean(IAR_math) if treatment==0
bysort grade: egen IAR_math_m=mean(IAR_math_mA)
bysort grade: egen IAR_math_sdA=sd(IAR_math) if treatment==0
bysort grade: egen IAR_math_sd=mean(IAR_math_sdA)
gen IAR_math_s=(IAR_math - IAR_math_m)/IAR_math_sd

bysort grade: egen IAR_read_mA=mean(IAR_read) if treatment==0
bysort grade: egen IAR_read_m=mean(IAR_read_mA)
bysort grade: egen IAR_read_sdA=sd(IAR_read) if treatment==0
bysort grade: egen IAR_read_sd=mean(IAR_read_sdA)
gen IAR_read_s=(IAR_read - IAR_read_m)/IAR_read_sd

label variable diagmath_spring_s "iReady diagnostic test math score,  by grade level (6th, 7th, 8th) using control mean and standard deviation"
label variable diagread_spring_s "iReady diagnostic test reading score,  by grade level (6th, 7th, 8th) using control mean and standard deviation"
label variable IAR_math_s "IAR test math score, standardized by grade level (6th, 7th, 8th) using control mean and standard deviation"
label variable IAR_read_s "IAR test reading score, standardized by grade level (6th, 7th, 8th) using control mean and standard deviation"


save online_tutoring.dta, replace

*************************************************************************
* Create pooled test data - 4 observations for each student
* if the student took all 4 tests
*************************************************************************

* iReady math
use online_tutoring.dta, clear

gen test="iReady math"
gen test_num=1

rename diagmath_spring_s testscore_s

save iReady_math.dta, replace


* IAR math
use online_tutoring.dta, clear

gen test="IAR math"
gen test_num=2

rename IAR_math_s testscore_s

save IAR_math.dta, replace

* iReady reading
use online_tutoring.dta, clear

gen test="iReady reading"
gen test_num=3

rename diagread_spring_s testscore_s

save iReady_read.dta, replace

* IAR reading
use online_tutoring.dta, clear

gen test="IAR reading"
gen test_num=4

rename IAR_read_s testscore_s

save IAR_read.dta, replace

*** stack the data
use iReady_math.dta, clear
append using IAR_math.dta
append using iReady_read.dta
append using IAR_read.dta

save online_tutoring_pooled_tests.dta, replace


*************************************************************************
* Table 1. Effect of tutoring on student achievement in math and reading
*************************************************************************

*******************************
* Row 1: ITT, full sample
*******************************

* (1) All tests pooled together
use online_tutoring_pooled_tests.dta, clear
reg testscore_s 		treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3, cluster(studentid_num)

use online_tutoring.dta, clear
* (2) Math iReady
reg diagmath_spring_s	treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3
* (3) Math IAR
reg IAR_math_s 			treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3
* (4) Reading iReady
reg diagread_spring_s 	treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3
* (5) Reading IAR
reg IAR_read_s 			treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3

*******************************
* Row 2: ITT, wave 1
*******************************

* (1) All tests pooled together
use online_tutoring_pooled_tests.dta, clear
reg testscore_s 		treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade7 grade8 if wave1==1, cluster(studentid_num)

use online_tutoring.dta, clear
* (2) Math iReady
reg diagmath_spring_s	treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade7 grade8 if wave1==1
* (3) Math IAR
reg IAR_math_s 			treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade7 grade8 if wave1==1
* (4) Reading iReady
reg diagread_spring_s 	treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade7 grade8 if wave1==1
* (5) Reading IAR
reg IAR_read_s 			treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade7 grade8 if wave1==1

*******************************
* Row 3: ITT, waves 2 and 3
*******************************

* (1) All tests pooled together
use online_tutoring_pooled_tests.dta, clear
reg testscore_s 		treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave3 grade7_wave2 grade7_wave3 grade8_wave2 grade8_wave3 if wave2==1 | wave3==1, cluster(studentid_num)

use online_tutoring.dta, clear
* (2) Math iReady
reg diagmath_spring_s	treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave3 grade7_wave2 grade7_wave3 grade8_wave2 grade8_wave3 if wave2==1 | wave3==1
* (3) Math IAR
reg IAR_math_s 			treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave3 grade7_wave2 grade7_wave3 grade8_wave2 grade8_wave3 if wave2==1 | wave3==1
* (4) Reading iReady
reg diagread_spring_s 	treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave3 grade7_wave2 grade7_wave3 grade8_wave2 grade8_wave3 if wave2==1 | wave3==1
* (5) Reading IAR
reg IAR_read_s 			treatment 	math_s math_s_2 reading_s reading_s_2 math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave3 grade7_wave2 grade7_wave3 grade8_wave2 grade8_wave3 if wave2==1 | wave3==1

*******************************
* Row 4: TOT, full sample
*******************************

* (1) All tests pooled together
use online_tutoring_pooled_tests.dta, clear
ivregress 2sls  testscore_s 		math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3 (oneday = treatment), cluster(studentid_num)


use online_tutoring.dta, clear
* (2) Math iReady
ivregress 2sls  diagmath_spring_s 	math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3 (oneday = treatment)
* (3) Math IAR 
ivregress 2sls  IAR_math_s 			math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3 (oneday = treatment) 
* (4) Reading iReady
ivregress 2sls  diagread_spring_s 	math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3 (oneday = treatment)
* (5) Reading IAR 
ivregress 2sls  IAR_read_s 			math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3 (oneday = treatment) 


*******************************
* Row 5: TOT, wave 1
*******************************

* (1) All tests pooled together
use online_tutoring_pooled_tests.dta, clear
ivregress 2sls  testscore_s 		math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade7 grade8 (oneday = treatment) if wave1==1, cluster(studentid_num)

use online_tutoring.dta, clear
* (2) Math iReady
ivregress 2sls  diagmath_spring_s 	math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade7 grade8 (oneday = treatment) if wave1==1
* (3) Math IAR 
ivregress 2sls  IAR_math_s 			math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade7 grade8 (oneday = treatment) if wave1==1 
* (4) Reading iReady
ivregress 2sls  diagread_spring_s 	math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade7 grade8 (oneday = treatment) if wave1==1 
* (5) Reading IAR 
ivregress 2sls  IAR_read_s 			math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade7 grade8 (oneday = treatment) if wave1==1

*******************************
* Row 6: TOT, waves 2 and 3
*******************************

* (1) All tests pooled together
use online_tutoring_pooled_tests.dta, clear
ivregress 2sls  testscore_s 		math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave3 grade7_wave2 grade7_wave3 grade8_wave2 grade8_wave3 (oneday = treatment) if wave2==1 | wave3==1, cluster(studentid_num)

use online_tutoring.dta, clear
* (2) Math iReady
ivregress 2sls  diagmath_spring_s 	math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave3 grade7_wave2 grade7_wave3 grade8_wave2 grade8_wave3 (oneday = treatment) if wave2==1 | wave3==1
* (3) Math IAR 
ivregress 2sls  IAR_math_s 			math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave3 grade7_wave2 grade7_wave3 grade8_wave2 grade8_wave3 (oneday = treatment) if wave2==1 | wave3==1
* (4) Reading iReady
ivregress 2sls  diagread_spring_s 	math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave3 grade7_wave2 grade7_wave3 grade8_wave2 grade8_wave3 (oneday = treatment) if wave2==1 | wave3==1
* (5) Reading IAR 
ivregress 2sls  IAR_read_s 			math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave3 grade7_wave2 grade7_wave3 grade8_wave2 grade8_wave3 (oneday = treatment) if wave2==1 | wave3==1

********************************
* Row 7: Average causal response
********************************

* (1) All tests pooled together
use online_tutoring_pooled_tests.dta, clear
ivregress 2sls  testscore_s 		math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3 (TM_h = treatment), cluster(studentid_num)

use online_tutoring.dta, clear
* (2) Math iReady
ivregress 2sls  diagmath_spring_s 	math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3 (TM_h = treatment)
* (3) Math IAR 
ivregress 2sls  IAR_math_s 			math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3 (TM_h = treatment)
* (4) Reading iReady
ivregress 2sls  diagread_spring_s 	math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3 (TM_h = treatment)
* (5) Reading IAR  
ivregress 2sls  IAR_read_s 			math_s math_s_2  reading_s reading_s_2  math_s_imputed reading_s_imputed female Black Hispanic ell checc_control checc_KP checc_PA checc_PK grade6_wave2 grade6_wave3 grade7_wave1 grade7_wave2 grade7_wave3 grade8_wave1 grade8_wave2 grade8_wave3 (TM_h = treatment) 



*************************************************************************
* Figure 1. Hours spent with tutor
*************************************************************************
use online_tutoring.dta, clear

* keep treated observations only
keep if treatment==1

* hours spent with tutor, categorized as 0, between 0 and 1, between 1 and 2,..., between 8 and 9
gen hours0=TM_h==0
gen hours0to1=TM_h>0 & TM_h<=1
gen hours1to2=TM_h>1 & TM_h<=2
gen hours2to3=TM_h>2 & TM_h<=3
gen hours3to4=TM_h>3 & TM_h<=4
gen hours4to5=TM_h>4 & TM_h<=5
gen hours5to6=TM_h>5 & TM_h<=6
gen hours6to7=TM_h>6 & TM_h<=7
gen hours7to8=TM_h>7 & TM_h<=8
gen hours8to9=TM_h>8 & TM_h<=9

* percent of treatment subjects in each category of hours spent with tutor, wave 1 (blue bars)
sum hours0 hours0to1 hours1to2 hours2to3 hours3to4 hours4to5 hours5to6 hours6to7 hours7to8 hours8to9 if wave==1

* percent of treatment subjects in each category of hours spent with tutor, waves 2 and 3 (orange bars)
sum hours0 hours0to1 hours1to2 hours2to3 hours3to4 hours4to5 hours5to6 hours6to7 hours7to8 hours8to9 if wave==2 | wave==3


***********************************************************************************
*
* Online Appendix Tables
* 
***********************************************************************************

***********************************************************************************
* Table A1. Balance of student characteristics by treatment and control: All waves
***********************************************************************************
use online_tutoring.dta, clear

* Column (1): Control
sum math_s reading_s female Black Hispanic ell checc_control checc_KP checc_PA checc_PK if treatment==0

* Column (2): Treatment
sum math_s reading_s female Black Hispanic ell checc_control checc_KP checc_PA checc_PK if treatment==1

* Column (3): p-value of differences of each characteristic between treatment and control
gl controls "math_s reading_s female Black Hispanic ell checc_control checc_KP checc_PA checc_PK"

foreach y in $controls { 
	ttest `y', by(treatment)
}

***********************************************************************************
* Table A2. Balance of student characteristics by treatment and control: Wave 1
***********************************************************************************
use online_tutoring.dta, clear

*keep wave 1 data only
keep if wave==1

* Column (1): Control
sum math_s reading_s female Black Hispanic ell checc_control checc_KP checc_PA checc_PK if treatment==0

* Column (2): Treatment
sum math_s reading_s female Black Hispanic ell checc_control checc_KP checc_PA checc_PK if treatment==1

* Column (3): p-value of differences of each characteristic between treatment and control
gl controls "math_s reading_s female Black Hispanic ell checc_control checc_KP checc_PA checc_PK"

foreach y in $controls { 
	ttest `y', by(treatment)
}



***************************************************************************************
* Table A3. Balance of student characteristics by treatment and control: Waves 2 and 3
***************************************************************************************
use online_tutoring.dta, clear

*keep wave 2 and wave 3 data only
keep if wave==2 | wave==3

* Column (1): Control
sum math_s reading_s female Black Hispanic ell checc_control checc_KP checc_PA checc_PK if treatment==0

* Column (2): Treatment
sum math_s reading_s female Black Hispanic ell checc_control checc_KP checc_PA checc_PK if treatment==1

* Column (3): p-value of differences of each characteristic between treatment and control
gl controls "math_s reading_s female Black Hispanic ell checc_control checc_KP checc_PA checc_PK"

foreach y in $controls { 
	ttest `y', by(treatment)
}