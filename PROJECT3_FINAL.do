

clear all

cd "/Users/ducduongto/Documents/Stata"

import delimited "USA_County.csv", clear


//3a:
gen geoid1 = substr(placedcid,7,11)

//3b:
destring geoid1, replace
rename geoid1 geoid
drop placedcid

//3c
drop source* date*

//3d
drop placename
rename valuecount_person_civilian_singl count_person_civilian_singl
rename valuecount_person_educationalatt count_person_educationalatt
rename valuemedian_age_person median_age_person
rename valuemedian_income_household median_income_household
rename valueunemploymentrate_person unemploymentrate_person

//3e
codebook
drop if missing(count_person_civilian_singl)
drop if missing(count_person_educationalatt)
drop if missing(median_age_person)
drop if missing(median_income_household)
drop if missing(unemploymentrate_person)

//3f
order geoid count_person_civilian_singl count_person_educationalatt median_age_person median_income_household unemploymentrate_person

//4
merge 1:1 geoid using atlas_training.dta, gen(mtrain)

//5
replace count_person_civilian_singl = count_person_civilian_singl/pop
replace count_person_educationalatt = count_person_educationalatt/pop
rename count_person_civilian_singl rate_person_civilian_singl
rename count_person_educationalatt rate_person_educationalatt

//6
sum rate_person_civilian_singl rate_person_educationalatt median_age_person median_income_household unemploymentrate_person kfr_pooled_p25

//7:
global predictorvars "rate_person_civilian_singl rate_person_educationalatt median_age_person median_income_household unemploymentrate_person"

reg kfr_pooled_p25 $predictorvars P_* if training == 1, r
predict rank_hat_ols

//8:
gen pred_error = kfr_pooled_p25 - rank_hat_ols
gen mse_forest = pred_error^2
sum mse_forest if test == 0

// Saving file
save GROUP_NO5_project3.dta, replace

//13: 
use "/Users/ducduongto/Downloads/proj4_results_g5.dta"
keep geoid kfr_pooled_p25 test training predictions_ols predictions_tree

//14:
merge 1:1 geoid using atlas_test.dta

//15:
gen pred_error1 = kfr_actual - predictions_ols
gen pred_error2 = kfr_actual - predictions_tree
gen mse_forest1 = pred_error1^2
gen mse_forest2 = pred_error2^2
sum mse_forest1 if test == 0
sum mse_forest2 if test == 0

//Bonus:
ssc install maptile
ssc install spmap
