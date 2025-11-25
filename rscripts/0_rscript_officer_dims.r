# Rscript function for custom image size embedding. This is sub-optimal, and shoudl probably be consolidated into a single .script, but hey, we're testing!

args <- commandArgs(trailingOnly = "TRUE")
if (length(args)) {
  arg1 <- args[1] # Full path to the .pptx file
  arg2 <- args[2] # Slide number
  arg3 <- args[3] # Path to the image to embed
  arg4 <- args[4] # Width (in)
  arg5 <- args[5] # Heigth (in)
  arg6 <- args[6] # Location: body
  arg7 <- args[7] # Path to the requirements packages
} else {
  arg1 <- "" # Full path to the .pptx file
  arg2 <- "" # Slide number
  arg3 <- "" # Path to the image to embed
  arg4 <- "" # Width (in)
  arg5 <- "" # Height (in)
  arg6 <- "" # Location: body
  arg7 <- "" # Path to the requirements packages
}

# Load the requirements
suppressMessages(source(arg7))

# Read the pptx file
my_pres <- read_pptx(arg1)

# Print argument values
cat("Arguments received:\n")
cat("arg1 (pptx file):", arg1, "\n")
cat("arg2 (slide number):", arg2, "\n")
cat("arg3 (image path):", arg3, "\n")
cat("arg4 (width):", arg4, "\n")
cat("arg5 (height):", arg5, "\n")
cat("arg6 (location):", arg6, "\n")
cat("arg7 (requirements):", arg7, "\n\n")

my_pres <- my_pres %>%
  on_slide(index = as.numeric(arg2)) %>%
  ph_with(
    x = ., external_img(arg3, width = as.numeric(arg4), height = as.numeric(arg5)),
    location = ph_location_type(type = arg6), use_loc_size = FALSE
  )

# Now, write out the updated .pptx to a separate file
print(my_pres, target = arg1)
