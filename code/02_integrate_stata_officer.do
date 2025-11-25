/***********************************************************************
Author: MWG 
// Created: 2025/11/25 14:22:03
// Last modified:2025/11/25 17:02:43
Purpose: Test the integration of stata with the R officer package
Update log:
Notes:
***********************************************************************/
/*****Section: Start*****/
// PREAMBLE
// Required packages
cls
loc reqs confirmdir rscript
foreach r in `reqs' {
    cap which `r' 
    if _rc!=0 {
        ssc install `r', replace
    }
}

// Note you'll need to add the location of your R executable following the instructions here
// https://github.com/reifjulian/rscript
// I've added this information to my personal profile.do, but you can also add it interactively like so
// global RSCRIPT_PATH "C:/Program Files/R/R-X.Y.Z/bin/Rscript.exe"

// Populate path and file name macros
loc project_dir "/Users//`c(username)'//GitHub/marshallwg/testing_stata_ppt"
// Populate sub-directory macros
loc subs imgs ppt code rscripts
foreach s in `subs' {
    loc `s'_dir "`project_dir'//`s'"
}

loc ext_pptx "`ppt_dir'//test_ppt.pptx" // Path/name of the exiting pptx
loc new_pptx "`ppt_dir'//test_ppt_with_image.pptx" // Path/name of the new pptx to avoid overwriting the source file.
loc rmpptx = 1 // Remove the newly created pptx file?

if `rmpptx'==1 {
    cap confirm file "`new_pptx'"
    if _rc==0 {
        rm "`new_pptx'"
    }
}

// Create a new target file, so we don't overwrite the master version
cp "`ext_pptx'" "`new_pptx'"

/*****Section: End*****/

/*****Section: Start*****/
// EXECUTION
// I'm assuming you've already created the images, and they're stored with some predictable, and parseable naming convention (e.g., fig_NUM.png that can be easily tokenized and passed as an argument to the -rscript- function). 
// My naming convention for testing assumes the destination slide number is embedded in the file name (so, fig_SLIDENUM)

loc cwd "`c(pwd)'"

qui cd "`imgs_dir'"

qui fs *.png

// Now, iterate though each image, extrat the slide number, than call the rscript function
// Officer settings
loc width 2.5
loc height 2.5
loc loc "body"
loc r_requirements "`rscripts_dir'//requirements.r" // Location of the requirements file for R. These need to be loaded in each -rscript- call.

loc fcnt = 0 
foreach f in `r(files)' {
    loc ++fcnt
    macro drop _inum
    
    // Extract the slide ID number. This isn't a very extensible regular expression command, so you'll need to update it, or better yet, using more explicit parsing with Stata's string functions.

    if regexm("`f'", `"^(fig_)([0-9]+)(.+)$"') {
        loc inum `=regexs(2)'
    }

    assert !mi("`inum'")

    // Define the arguments for rscript
	loc arg1 "`new_pptx'" // Updated pptx file with images
	loc arg2 "`inum'" // Slide number
    loc arg3 "`imgs_dir'/`f'" // Image to embed
    loc arg4 "`width'" // Height
    loc arg5 "`height'" // Width
    loc arg6 "`loc'" // location
    loc arg7 "`r_requirements'"

    // For the last slide, let's use the full slide body secttion for the image. This requires calling a different rscript
    loc which_rscript "0_rscript_officer_dims.r"
    if `fcnt' == 3 {
        loc which_rscript "1_rscript_officer_full.r"
    }
	rscript using "`rscripts_dir'//`which_rscript'", ///
		args("`arg1'" "`arg2'" "`arg3'" "`arg4'" "`arg5'" "`arg6'" "`arg7'") force
        
}
