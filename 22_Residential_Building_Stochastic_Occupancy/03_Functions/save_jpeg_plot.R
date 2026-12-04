# -------------------------------------------------------------
# Function: save_jpeg_plot.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Draws one graph into a JPEG file with a white background. The
# folder of the file is created first, and the graphics device is
# always closed, also when the drawing fails.
# -------------------------------------------------------------
# Inputs
#   file   : character. The path of the image.
#   width  : integer [px]. The width of the image.
#   height : integer [px]. The height of the image.
#   draw   : function without arguments, which draws the graph.
# -------------------------------------------------------------
# Outputs
#   Nothing. The image, in file.
# -------------------------------------------------------------
# Code outline
# 1. Open the device, draw and close it
# -------------------------------------------------------------
# Usage instructions
# save_jpeg_plot(
#   file   = file.path(paths$figures_folder, "presence.jpg"),
#   width  = parameters$plots$width,
#   height = parameters$plots$height,
#   draw   = function() plot(1:10)
# )
# -------------------------------------------------------------
save_jpeg_plot <- function(file,
                           width,
                           height,
                           draw
                           ) {

  # -------------------------------------------------------------
  # 1. Open the device, draw and close it
  # -------------------------------------------------------------
  {
    dir.create(dirname(file),
               recursive    = TRUE,
               showWarnings = FALSE)

    jpeg(filename = file,
         width    = width,
         height   = height,
         bg       = "white",
         quality  = 95)

    tryCatch(draw(),
             finally = dev.off())
  }

  return(invisible(NULL))
}
