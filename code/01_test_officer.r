setwd("/Users/garlandm/GitHub/marshallwg/testing_stata_ppt")
source("./code/00_initialize.r")

# Remove the file if it exists
if (file.exists(here(path_pptx, nm_new_pptx))) {
  file.remove(here(path_pptx, nm_new_pptx))
}

# Now, let's create some skeletal code that passes images to each slide of the deck.
# Note that you can tweak the aesthetics uniquely for each slide.
# load the pptx file as an object
my_pres <- read_pptx(here(path_pptx, nm_pptx))

my_pres <- my_pres %>%
  on_slide(index = 2) %>%
  ph_with(
    x = ., external_img("./imgs/fig_cte_1.png", width = 2.78, height = 2.12),
    location = ph_location_type(type = "body"), use_loc_size = FALSE
  )

# Now, write out the updated .pptx to a separate file
print(my_pres, target = "./ppt/test_ppt_with_image.pptx")

my_pres <- my_pres %>%
  on_slide(index = 3) %>%
  ph_with(
    x = ., external_img("./imgs/fig_cte_1.png", width = 5.78, height = 5.12),
    location = ph_location_type(type = "body"), use_loc_size = FALSE
  )

# Now, write out the updated .pptx to a separate file
print(my_pres, target = "./ppt/test_ppt_with_image.pptx")

my_pres <- my_pres %>%
  on_slide(index = 4) %>%
  ph_with(
    x = ., external_img("./imgs/fig_cte_1.png"),
    location = ph_location_type(type = "body"), use_loc_size = TRUE
  )

# Now, write out the updated .pptx to a separate file
print(my_pres, target = "./ppt/test_ppt_with_image.pptx")
