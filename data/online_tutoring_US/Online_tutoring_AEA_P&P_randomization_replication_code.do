* part 1: select the 268 students who will be part of wave 1

forval i=1/3000   {
	    use online_tutoring_randomization.dta, clear
		keep if returning==1
				
		set seed `i'
		gen randnum=runiform()

		bysort grade: egen randrank=rank(randnum)
		gen wave1=1 if randrank<=92 & grade==6
		replace wave1=1 if randrank<=78 & grade==7
		replace wave1=1 if randrank<=98 & grade==8
		replace wave1=0 if wave1==.

		quietly ttest math_s, by(wave1)
		quietly gen p_math=r(p)
		quietly ttest reading_s, by(wave1)
		quietly gen p_reading=r(p)
		quietly prtest female, by(wave1)
		quietly gen p_female=r(p)
		quietly prtest ell, by(wave1)
		quietly gen p_ell=r(p)
		quietly prtest Hispanic, by(wave1)
		quietly gen p_hispanic=r(p)
		quietly prtest Black, by(wave1)
		quietly gen p_black=r(p)
		
		quietly prtest checc_none, by(wave1)
		quietly gen p_checc_none=r(p)
		quietly prtest checc_control, by(wave1)
		quietly gen p_checc_control=r(p)
		quietly prtest checc_KP, by(wave1)
		quietly gen p_checc_KP=r(p)
		quietly prtest checc_PA, by(wave1)
		quietly gen p_checc_PA=r(p)
		quietly prtest checc_PK, by(wave1)
		quietly gen p_checc_PK=r(p)
		quietly egen p_min=rowmin(p_math p_reading p_female p_ell p_hispanic p_black p_checc_control p_checc_KP p_checc_PA p_checc_PK)
				
		di  `i' + 0
		list p_min if _n==1
		gen split_iterations=`i'
		if (p_min[1] > 0.4) continue, break
			
}

list p_math p_reading p_female p_ell p_hispanic p_black p_checc_control p_checc_KP p_checc_PA p_checc_PK if _n==1
bysort wave1: sum math_s reading_s female ell Hispanic Black checc_control checc_KP checc_PA checc_PK

gen wave2=wave1==0

keep wave1 wave2 studentid_num

save wave_members.dta, replace


* part 2: Wave 1 randomization of these 268 students into treatment or control
forval i=1/3000    {
	    use online_tutoring_randomization.dta, clear
		merge 1:1 studentid_num using wave_members.dta
		drop _merge
		keep if wave1==1
				
		set seed `i'
		
		gen randnum=runiform() 

		bysort grade: egen randrank=rank(randnum) 
		
		gen treatment_wave1=1 if randrank<=46 & grade==6 
		replace treatment_wave1=1 if randrank<=39 & grade==7 
		replace treatment_wave1=1 if randrank<=49 & grade==8
		replace treatment_wave1=0 if treatment_wave1==.

		quietly ttest math_s, by(treatment_wave1) 
		quietly gen p_math_wave1=r(p)
		quietly ttest reading_s, by(treatment_wave1)
		quietly gen p_reading_wave1=r(p)
		quietly prtest female, by(treatment_wave1)
		quietly gen p_female_wave1=r(p)
		quietly prtest ell, by(treatment_wave1)
		quietly gen p_ell_wave1=r(p)
		quietly prtest Hispanic, by(treatment_wave1)
		quietly gen p_hispanic_wave1=r(p)
		quietly prtest Black, by(treatment_wave1)
		quietly gen p_black_wave1=r(p)
		
		quietly prtest checc_none, by(treatment_wave1)
		quietly gen p_checc_none_wave1=r(p)
		quietly prtest checc_control, by(treatment_wave1) 
		quietly gen p_checc_control_wave1=r(p)
		quietly prtest checc_KP, by(treatment_wave1)
		quietly gen p_checc_KP_wave1=r(p)
		quietly prtest checc_PA, by(treatment_wave1)
		quietly gen p_checc_PA_wave1=r(p)
		quietly prtest checc_PK, by(treatment_wave1)
		quietly gen p_checc_PK_wave1=r(p)
		quietly egen p_min_wave1=rowmin(p_math_wave1 p_reading_wave1 p_female_wave1 p_ell_wave1 p_hispanic_wave1 p_black_wave1 p_checc_none_wave1 p_checc_control_wave1 p_checc_KP_wave1 p_checc_PA_wave1 p_checc_PK_wave1)
		
		*list p_math p_reading p_female p_ell p_hispanic p_black p_checc_control p_checc_KP p_checc_PA p_checc_PK if _n==1
		
		di  `i' + 0
		list p_min if _n==1
		gen wave1_iterations=`i'
		if (p_min[1] > 0.4) continue, break
			
}

list p_math_wave1 p_reading_wave1 p_female_wave1 p_ell_wave1 p_hispanic_wave1 p_black_wave1 p_checc_control_wave1  p_checc_KP_wave1 p_checc_PA_wave1 p_checc_PK_wave1 if _n==1
bysort treatment_wave1: sum math_s reading_s female ell Hispanic Black checc_control checc_KP checc_PA checc_PK

keep studentid_num treatment_wave1

save wave1_treatment.dta, replace

use online_tutoring_randomization.dta, clear
merge 1:1 studentid_num using wave1_treatment.dta
keep studentid_num female ell grade treatment_wave1
gen wave1=treatment_wave1!=.

save wave1_complete.dta, replace


* Part 3: Randomization of wave 2 students into treatment or control. Note we only had 88 additional tutors to assign to the remaining students in this wave.
forval i=1/3000    {
	    use online_tutoring_randomization.dta, clear
		merge 1:1 studentid_num using wave_members.dta
		drop _merge
		keep if wave2==1
		
		set seed `i'
		gen randnum=runiform() 

		bysort grade: egen randrank_w2=rank(randnum)
		
		gen treatment_wave2=1 if randrank_w2<=30 & grade==6
		replace treatment_wave2=1 if randrank_w2<=25 & grade==7
		replace treatment_wave2=1 if randrank_w2<=33 & grade==8
		replace treatment_wave2=0 if treatment_wave2==.
		
		keep studentid_num treatment_wave2
		
		save wave2_treatment.dta, replace
		
		use online_tutoring_randomization.dta, clear
		merge 1:1 studentid_num using wave1_treatment.dta
		drop _merge
		merge 1:1 studentid_num using wave2_treatment.dta
		drop _merge
		
		gen wave1=treatment_wave1!=.
		gen wave2=treatment_wave2!=.

		quietly ttest math_s, by(treatment_wave2) 
		quietly gen p_math_wave2=r(p)
		quietly ttest reading_s, by(treatment_wave2)
		quietly gen p_reading_wave2=r(p)
		quietly prtest female, by(treatment_wave2)
		quietly gen p_female_wave2=r(p)
		quietly prtest ell, by(treatment_wave2)
		quietly gen p_ell_wave2=r(p)
		quietly prtest Hispanic, by(treatment_wave2)
		quietly gen p_hispanic_wave2=r(p)
		quietly prtest Black, by(treatment_wave2)
		quietly gen p_black_wave2=r(p)
		
		quietly prtest checc_none, by(treatment_wave2)
		quietly gen p_checc_none_wave2=r(p)
		quietly prtest checc_control, by(treatment_wave2) 
		quietly gen p_checc_control_wave2=r(p)
		quietly prtest checc_KP, by(treatment_wave2)
		quietly gen p_checc_KP_wave2=r(p)
		quietly prtest checc_PA, by(treatment_wave2)
		quietly gen p_checc_PA_wave2=r(p)
		quietly prtest checc_PK, by(treatment_wave2)
		quietly gen p_checc_PK_wave2=r(p)
		quietly egen p_min_wave2=rowmin(p_math_wave2 p_reading_wave2 p_female_wave2 p_ell_wave2 p_hispanic_wave2 p_black_wave2 p_checc_none_wave2 p_checc_control_wave2 p_checc_KP_wave2 p_checc_PA_wave2 p_checc_PK_wave2)
		
		gen treatment=treatment_wave1 if wave1==1
		replace treatment=treatment_wave2 if wave2==1
		
		quietly ttest math_s, by(treatment)
		quietly gen p_math=r(p)
		quietly ttest reading_s, by(treatment)
		quietly gen p_reading=r(p)
		quietly prtest female, by(treatment)
		quietly gen p_female=r(p)
		quietly prtest ell, by(treatment)
		quietly gen p_ell=r(p)
		quietly prtest Hispanic, by(treatment)
		quietly gen p_hispanic=r(p)
		quietly prtest Black, by(treatment)
		quietly gen p_black=r(p)
		
		quietly prtest checc_none, by(treatment)
		quietly gen p_checc_none=r(p)
		quietly prtest checc_control, by(treatment)
		quietly gen p_checc_control=r(p)
		quietly prtest checc_KP, by(treatment)
		quietly gen p_checc_KP=r(p)
		quietly prtest checc_PA, by(treatment)
		quietly gen p_checc_PA=r(p)
		quietly prtest checc_PK, by(treatment)
		quietly gen p_checc_PK=r(p)
		quietly egen p_min_total=rowmin(p_math p_reading p_female p_ell p_hispanic p_black p_checc_control p_checc_KP p_checc_PA p_checc_PK)
		quietly egen p_min=rowmin(p_math p_reading p_female p_ell p_hispanic p_black p_checc_control p_checc_KP p_checc_PA p_checc_PK p_math_wave2 p_reading_wave2 p_female_wave2 p_ell_wave2 p_hispanic_wave2 p_black_wave2 p_checc_none_wave2 p_checc_control_wave2 p_checc_KP_wave2 p_checc_PA_wave2 p_checc_PK_wave2)
				
		di  `i' + 0
		list p_min if _n==1
		gen wave2_iterations=`i'
		if (p_min[1] > 0.4) continue, break
			
}

list p_min_wave2 if _n==1
list p_min_total if _n==1
list p_min if _n==1
list p_math_wave2 p_reading_wave2 p_female_wave2 p_ell_wave2 p_hispanic_wave2 p_black_wave2 p_checc_none_wave2 p_checc_control_wave2 p_checc_KP_wave2 p_checc_PA_wave2 p_checc_PK_wave2 if _n==1 
list p_math p_reading p_female p_ell p_hispanic p_black p_checc_control p_checc_KP p_checc_PA p_checc_PK if _n==1

bysort treatment: sum math_s reading_s if wave1==1
bysort treatment: sum math_s reading_s if wave2==1
bysort treatment: sum math_s reading_s 

save wave1and2.dta, replace



use wave1and2.dta, clear

* Part 4: wave 3 randomization. 83 new students were made eligible by the school, so these students are in a different dataset.
forval i=1/3000    {
	    use online_tutoring_randomization_wave3.dta, clear
		
		set seed `i'
		gen randnum=runiform() 

		bysort grade: egen randrank_w2=rank(randnum)
		
		gen treatment_wave3=1 if randrank_w2<=16 & grade==6
		replace treatment_wave3=1 if randrank_w2<=10 & grade==7
		replace treatment_wave3=1 if randrank_w2<=16 & grade==8
		replace treatment_wave3=0 if treatment_wave3==.
		
		save wave3_treatment.dta, replace
		
		append using wave1and2.dta, force
		

		quietly ttest math_s, by(treatment_wave3) 
		quietly gen p_math_wave3=r(p)
		quietly ttest reading_s, by(treatment_wave3)
		quietly gen p_reading_wave3=r(p)
		quietly prtest female, by(treatment_wave3)
		quietly gen p_female_wave3=r(p)
		quietly prtest ell, by(treatment_wave3)
		quietly gen p_ell_wave3=r(p)
		quietly prtest Hispanic, by(treatment_wave3)
		quietly gen p_hispanic_wave3=r(p)
		quietly prtest Black, by(treatment_wave3)
		quietly gen p_black_wave3=r(p)
		
		quietly prtest checc_none, by(treatment_wave3)
		quietly gen p_checc_none_wave3=r(p)
		quietly prtest checc_control, by(treatment_wave3) 
		quietly gen p_checc_control_wave3=r(p)
		quietly prtest checc_treatment, by(treatment_wave3)
		quietly gen p_checc_treatment_wave3=r(p)
		quietly egen p_min_wave3=rowmin(p_math_wave3 p_reading_wave3 p_female_wave3 p_ell_wave3 p_hispanic_wave3 p_black_wave3 p_checc_none_wave3 p_checc_control_wave3 p_checc_treatment_wave3)

		drop treatment
		gen treatment=treatment_wave1 if wave1==1
		replace treatment=treatment_wave2 if wave2==1
		replace treatment=treatment_wave3 if wave3==1
		
		quietly ttest math_s, by(treatment)
		quietly gen p_math_total=r(p)
		quietly ttest reading_s, by(treatment)
		quietly gen p_reading_total=r(p)
		quietly prtest female, by(treatment)
		quietly gen p_female_total=r(p)
		quietly prtest ell, by(treatment)
		quietly gen p_ell_total=r(p)
		quietly prtest Hispanic, by(treatment)
		quietly gen p_hispanic_total=r(p)
		quietly prtest Black, by(treatment)
		quietly gen p_black_total=r(p)
		
		quietly prtest checc_none, by(treatment)
		quietly gen p_checc_none_total=r(p)
		quietly prtest checc_control, by(treatment)
		quietly gen p_checc_control_total=r(p)
		quietly prtest checc_KP, by(treatment)
		quietly gen p_checc_KP_total=r(p)
		quietly prtest checc_PA, by(treatment)
		quietly gen p_checc_PA_total=r(p)
		quietly prtest checc_PK, by(treatment)
		quietly gen p_checc_PK_total=r(p)
		drop p_min_total p_min
		quietly egen p_min_total=rowmin(p_math_total p_reading_total p_female_total p_ell_total p_hispanic_total p_black_total p_checc_control_total p_checc_KP_total p_checc_PA_total p_checc_PK_total)
		quietly egen p_min=rowmin(p_math_total p_reading_total p_female_total p_ell_total p_hispanic_total p_black_total p_checc_control_total p_checc_KP_total p_checc_PA_total p_checc_PK_total p_math_wave3 p_reading_wave3 p_female_wave3 p_ell_wave3 p_hispanic_wave3 p_black_wave3 p_checc_none_wave3 p_checc_control_wave3 p_checc_treatment_wave3)
				
		di  `i' + 0
		list p_min if _n==1
		gen wave3_iterations=`i'
		if (p_min[1] > 0.4) continue, break
			
}

list p_min_wave3 if _n==1
list p_min_total if _n==1
list p_min if _n==1
list p_math_wave3 p_reading_wave3 p_female_wave3 p_ell_wave3 p_hispanic_wave3 p_black_wave3 p_checc_none_wave3 p_checc_control_wave3 p_checc_treatment_wave3 if _n==1 
list p_math_total p_reading_total p_female_total p_ell_total p_hispanic_total p_black_total p_checc_control_total p_checc_KP_total p_checc_PA_total p_checc_PK_total if _n==1

bysort treatment: sum math_s reading_s if wave1==1
bysort treatment: sum math_s reading_s if wave2==1
bysort treatment: sum math_s reading_s if wave3==1
bysort treatment: sum math_s reading_s 

save wave1_2_3.dta, replace
* this dataset contains the treatment assignments