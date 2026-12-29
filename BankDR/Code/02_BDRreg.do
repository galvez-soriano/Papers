*========================================================================*
/* Bank de-regulation */
*========================================================================*
/* Hoanh Le and Oscar Galvez-Soriano */
*========================================================================*
clear
set more off
gl data= "https://raw.githubusercontent.com/galvez-soriano/Papers/main/BankDR/Data"
gl base= "C:\Users\Oscar Galvez Soriano\OneDrive - The University of Chicago\Documents\Papers\Bank DR\Data"
gl doc= "C:\Users\Oscar Galvez Soriano\OneDrive - The University of Chicago\Documents\Papers\Bank DR\Doc"

graph set window fontface "Times New Roman"
*========================================================================*
use "$data/analysis_panel.dta", clear

gen first_year=intra_year // first affected year
sum first_year
gen last_year = first_year==r(max) // dummy for the latest- or never-treated year

gen K=year-first_year
tab K
/* Define the leads and lags as the min and max values -1, respectively */
forvalues l = 0/30 {
	gen L`l'event = K==`l'
}
forvalues l = 1/10 {
	gen F`l'event = K==-`l'
}
gen L31event=K>=31
replace F1event=0 // normalize K=-1 to zero

gen ln_sales=ln(sales92)
*============================================================*
/* TWFE estimation */ 
*============================================================*
/* TFP */
reghdfe lntfp_cs F*event L*event, ///
absorb(fips year year#region) vce(cluster fips)
estimates store ols_tfp

event_plot ols_tfp, ///
    plottype(scatter) ciplottype(rspike) alpha(0.05) ///
    stub_lead(F#event) ///
    stub_lag(L#event) ///
    together noautolegend ///
	graph_opt( ///
	ylabel(-0.4(0.2)0.4, labs(medium) grid format(%5.2f)) ///
	ytitle("Percentage change in TFP", size(medium) height(5)) ///
	xlabel(-10(1)31, angle(90)) yline(0, lpattern(solid)) ///
	xline(-0.5, lstyle(grid) lpattern(dash) lcolor(red)) ///
	xtitle("Years since policy intervention", size(medium) height(5)) ///
	legend(off) ///
	) ///
    lag_opt1(msize(small) msymbol(O) mfcolor(navy) mlcolor(navy) mlwidth(thin)) lag_ci_opt1(color(navy) lwidth(medthick))
graph export "$doc\PTA_TWFE_TFP.png", replace

/* Costs share */
reghdfe lnx_cs F*event L*event, ///
absorb(fips year year#region) vce(cluster fips)
estimates store ols_cost

event_plot ols_cost, ///
    plottype(scatter) ciplottype(rspike) alpha(0.05) ///
    stub_lead(F#event) ///
    stub_lag(L#event) ///
    together noautolegend ///
	graph_opt( ///
	ylabel(-0.4(0.2)0.4, labs(medium) grid format(%5.2f)) ///
	ytitle("Percentage change in costs share", size(medium) height(5)) ///
	xlabel(-10(1)31, angle(90)) yline(0, lpattern(solid)) ///
	xline(-0.5, lstyle(grid) lpattern(dash) lcolor(red)) ///
	xtitle("Years since policy intervention", size(medium) height(5)) ///
	legend(off) ///
	) ///
    lag_opt1(msize(small) msymbol(O) mfcolor(navy) mlcolor(navy) mlwidth(thin)) lag_ci_opt1(color(navy) lwidth(medthick))
graph export "$doc\PTA_TWFE_costs.png", replace

*============================================================*
/* BJS estimation */ 
*============================================================*
/* TFP */
did_imputation lntfp_cs fips year first_year, horizons(0/15) pretrend(10) ///
cluster(state) fe(fips year region#year) autos minn(0)
estimates store bjs_TFP

event_plot bjs_TFP, ///
    plottype(scatter) ciplottype(rspike) alpha(0.05) ///
    stub_lead(pre#) ///
    stub_lag(tau#) ///
    together noautolegend ///
	graph_opt( ///
	ylabel(-0.6(0.3)0.6, labs(medium) grid format(%5.2f)) ///
	ytitle("Percentage change in TFP", size(medium) height(5)) ///
	xlabel(-10(1)15, angle(90)) yline(0, lpattern(solid)) ///
	xline(-0.5, lstyle(grid) lpattern(dash) lcolor(red)) ///
	xtitle("Years since policy intervention", size(medium) height(5)) ///
	legend(off) ///
	) ///
    lag_opt1(msize(small) msymbol(O) mfcolor(navy) mlcolor(navy) mlwidth(thin)) lag_ci_opt1(color(navy) lwidth(medthick))
graph export "$doc\PTA_BJS_TFP.png", replace

/* Costs share */
did_imputation lnx_cs fips year first_year, horizons(0/15) pretrend(10) ///
cluster(state) fe(fips year region#year) autos minn(0)
estimates store bjs_TFP

event_plot bjs_TFP, ///
    plottype(scatter) ciplottype(rspike) alpha(0.05) ///
    stub_lead(pre#) ///
    stub_lag(tau#) ///
    together noautolegend ///
	graph_opt( ///
	ylabel(-0.6(0.3)0.6, labs(medium) grid format(%5.2f)) ///
	ytitle("Percentage change in costs share", size(medium) height(5)) ///
	xlabel(-10(1)15, angle(90)) yline(0, lpattern(solid)) ///
	xline(-0.5, lstyle(grid) lpattern(dash) lcolor(red)) ///
	xtitle("Years since policy intervention", size(medium) height(5)) ///
	legend(off) ///
	) ///
    lag_opt1(msize(small) msymbol(O) mfcolor(navy) mlcolor(navy) mlwidth(thin)) lag_ci_opt1(color(navy) lwidth(medthick))
graph export "$doc\PTA_BJS_costs.png", replace