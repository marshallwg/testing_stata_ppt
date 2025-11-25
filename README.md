# Integrating Stata and R (officer) to Update PowerPoint Slides

This repository contains a demonstration of how to use **Stata** to orchestrate **R** (via the `rscript` ado) to insert images into an existing PowerPoint file using the **`officer`** R package.

The main script is:

- `code/02_integrate_stata_officer.do`

This script does the following:

- Takes an existing `.pptx` file, which is the source file that includes all of the text and formatting without any images.
- Creates a safe working copy so the original .pptx is not overwritten.
- Iterates through the image files stored in `imgs/`.
- Extracts a slide number from each image’s filename. This presumes that the images that are intended to embedded in the .pptx file contains some information about their placement in the slide deck. 
- Calls an R script to place that image into the designated slide using the R package `officer`.

---

## 1. Prerequisites

### Software/OS

- **Stata 15+**
- **R** with **Rscript** installed
- R packages (as loaded in `rscripts/requirements.r`):
  - `officer`
  - A few other packages that are automatically installed and loaded using `pacman`. 
- Only tested on MacOS, but this should work in a Windows environment. 

### External Stata packages

- **`rscript`** ([GitHub](https://github.com/reifjulian/rscript))

The script automatically installs missing SSC packages:

```
loc reqs rscript
foreach r in `reqs' {
    cap which `r'
    if _rc!=0 {
        ssc install `r', replace
    }
}
```

---

## 2. Directory Structure

The testing script assumes a structure like below, which you'll need to adapt to your project structure.

```
project_root/
  code/        # Stata and R scripts
  imgs/        # Images to insert into slides
  ppt/         # Input and output PowerPoint files
  rscripts/    # R scripts called by Stata
```

Modify the project root in the `.do` file if your directory layout differs:

```
loc project_dir "/Users//`c(username)'//GitHub/marshallwg/testing_stata_ppt"
```

---

## 3. PowerPoint Input/Output Logic

The script works from a base PPTX:

- `ext_pptx` — the source “master” file  
- `new_pptx` — the working copy that will be modified, which is a clone of `ext_pptx`.  

It ensures a clean output file by removing and recreating `new_pptx` on each run of the .do file:

```
cp "`ext_pptx'" "`new_pptx'"
```

All edits happen only to the working copy.

---

## 4. Image Naming Convention and Slide Mapping

The script expects PNG files in `imgs/` to follow the pattern:

```
fig_3_plot.png
fig_12_example.png
```

A regular expression extracts the slide number:

```
if regexm("`f'", "^(fig_)([0-9]+)(.+)$") {
    loc inum = regexs(2)
}
```

This number (`inum`) is passed to R and determines which slide receives the image.

If you use a different naming convention, adjust the regex accordingly.

---

## 5. Parameters Passed to R

Prior to calling R, the script sets layout arguments:

```
loc width 2.5
loc height 2.5
loc loc "body"
loc r_requirements "`rscripts_dir'/requirements.r"
```

These are passed to the R script as command-line arguments and interpreted by `officer` to size and position the image.

---

## 6. Selecting the R Script

Two R scripts are included:

- `0_rscript_officer_dims.r` — inserts the image into a specific region of a slide  
- `1_rscript_officer_full.r` — inserts the image as a full-slide graphic  

The `.do` file chooses which script to call based on the loop counter. This is arbitrary for testing; you'll need to adapt this code for your specific use.

```
if `fcnt' == 3 {
    loc which_rscript "1_rscript_officer_full.r"
}
```

You can expand this logic to use different layouts based on slide numbers or filename patterns.

---

## 7. How Stata Interacts with R via `rscript`

`rscript` is a Stata wrapper that runs **Rscript** as an external process.

### 7.1 Setting the Rscript path

You must specify where `Rscript` lives. For example:

macOS / Linux:

```
global RSCRIPT_PATH "/usr/local/bin/Rscript"
```

Windows:

```
global RSCRIPT_PATH "C:/Program Files/R/R-X.Y.Z/bin/Rscript.exe"
```

This is ideally placed in your `profile.do` so these settings populated each time Stata is initalized.

### 7.2 What Stata executes

Within the loop, Stata runs:

```
rscript using "path/to/rscript.r", ///
    args("arg1" "arg2" "arg3" "arg4" "arg5" "arg6" "arg7") force
```

Which translates to something like this in the shell:

```
Rscript 0_rscript_officer_dims.r \
  "/path/to/output.pptx" \
  "3" \
  "/path/to/imgs/fig_3_plot.png" \
  "2.5" \
  "2.5" \
  "body" \
  "/path/to/rscripts/requirements.r"
```

### 7.3 How R receives the arguments

Inside each R script:

```
args <- commandArgs(trailingOnly = TRUE)

pptx_path    <- args[1]
slide_number <- as.integer(args[2])
img_path     <- args[3]
width        <- as.numeric(args[4])
height       <- as.numeric(args[5])
location     <- args[6]
requirements <- args[7]
```

The R script then:

1. `source(requirements)`
2. Loads `officer`
3. Opens the PPTX
4. Navigates to the requested slide
5. Inserts the image
6. Saves the updated PPTX

To Stata, this is a simple system call to R. Stata is not manipulating the the .pptx file, rather all PowerPoint editing happens in R using the `officer` package.