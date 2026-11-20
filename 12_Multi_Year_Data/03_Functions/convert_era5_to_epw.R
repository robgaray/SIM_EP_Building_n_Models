# -------------------------------------------------------------
# Function: convert_era5_to_epw.R
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Turns the hourly ERA5 series of one point into the hourly data
# rows of an EnergyPlus weather file (EPW) for whole years.
# Time
# An EPW row of hour H of a day is the hour that ends at H:00 in
# local standard time. Its instantaneous values (temperatures,
# pressure, wind, cloud cover) are those of ERA5 at that moment,
# and its radiation and precipitation are the ERA5 amounts of that
# hour, which ERA5 gives at the end of the hour. So each row takes
# the ERA5 values of the moment H:00 local standard time minus the
# time zone, in UTC.
# Fields
# - dry bulb and dew point temperature [C]: t2m and d2m, from K
# - relative humidity [%]: from t2m and d2m, with the Magnus
#   formula over water
# - atmospheric pressure [Pa]: sp
# - extraterrestrial horizontal and direct normal radiation
#   [Wh/m2]: the solar constant, corrected for the distance to the
#   sun, at the middle of the hour
# - horizontal infrared radiation [Wh/m2]: strd, from J/m2
# - global horizontal radiation [Wh/m2]: ssrd, from J/m2
# - direct normal radiation [Wh/m2]: fdir (direct radiation on the
#   horizontal) divided by the cosine of the solar zenith angle at
#   the middle of the hour; 0 when the sun is less than
#   min_sun_elevation above the horizon, and never above the extraterrestrial
#   direct normal radiation
# - diffuse horizontal radiation [Wh/m2]: ssrd minus fdir, never
#   below 0
# - wind direction [deg] and speed [m/s]: from u10 and v10, the
#   direction the wind blows from
# - total and opaque sky cover [tenths]: tcc, from a fraction
# - liquid precipitation depth [mm]: tp, from m
# The other fields of the EPW format are written as missing.
# -------------------------------------------------------------
# Inputs
#   era5       : data frame. The ERA5 series, with the columns
#                valid_time (UTC), t2m, d2m, sp, u10, v10, ssrd,
#                fdir, strd, tcc and tp, in the units of ERA5.
#   time_zone  : numeric [h]. The time zone of the location.
#   latitude   : numeric [deg]. The latitude of the ERA5 cell.
#   longitude  : numeric [deg]. The longitude of the ERA5 cell.
#   first_year : integer [year]. The first year of the file.
#   last_year  : integer [year]. The last year of the file.
#   min_sun_elevation : numeric [deg]. The elevation of the sun
#                below which there is no direct normal radiation.
# -------------------------------------------------------------
# Outputs
#   A data frame with the 35 fields of the EPW data rows, one row
#   per hour of the years, in the order of the EPW format.
# -------------------------------------------------------------
# Code outline
# 1. Match the hours of the file with the ERA5 series
# 2. Solar geometry
# 3. Build the fields
# -------------------------------------------------------------
# Usage instructions
# epw_rows <- convert_era5_to_epw(
#   era5       = era5,
#   time_zone  = 1,
#   latitude   = 43.25,
#   longitude  = -3.00,
#   first_year = 2021,
#   last_year  = 2023,
#   min_sun_elevation = 5
# )
# -------------------------------------------------------------
convert_era5_to_epw <- function(era5,
                                time_zone,
                                latitude,
                                longitude,
                                first_year,
                                last_year,
                                min_sun_elevation
                                ) {

  # -------------------------------------------------------------
  # 1. Match the hours of the file with the ERA5 series
  # The end of each hour, in local standard time, from 01:00 of 1
  # January of the first year to 24:00 of 31 December of the last.
  # -------------------------------------------------------------
  {
    hour_end_local <- seq(
      as.POSIXct(paste0(first_year, "-01-01 01:00:00"), tz = "UTC"),
      as.POSIXct(paste0(last_year + 1, "-01-01 00:00:00"), tz = "UTC"),
      by = "hour")
    hour_end_utc   <- hour_end_local - time_zone * 3600

    era5_time <- as.POSIXct(era5$valid_time, tz = "UTC")
    era5_rows <- match(as.numeric(hour_end_utc), as.numeric(era5_time))

    if (any(is.na(era5_rows))) {
      stop(paste("The ERA5 series lacks", sum(is.na(era5_rows)),
                 "hours of the years", first_year, "to", last_year))
    }

    series <- era5[era5_rows, ]

    needed  <- c("t2m", "d2m", "sp", "u10", "v10", "ssrd", "fdir", "strd",
                 "tcc", "tp")
    missing <- needed[!needed %in% names(series)]

    if (length(missing) > 0) {
      stop(paste("ERA5 variables missing:", paste(missing, collapse = ", ")))
    }

    if (any(is.na(as.matrix(series[needed])))) {
      stop("The ERA5 series has missing values")
    }

    rm(list = c("era5_time", "era5_rows", "needed", "missing"))
  }

  # -------------------------------------------------------------
  # 2. Solar geometry
  # Position of the sun at the middle of each hour (Spencer 1971
  # for the declination, the equation of time and the distance to
  # the sun), in true solar time.
  # -------------------------------------------------------------
  {
    middle_utc <- hour_end_utc - 1800
    day_angle  <- 2 * pi * (as.numeric(format(middle_utc, "%j")) - 1) / 365
    utc_hours  <- as.numeric(format(middle_utc, "%H")) +
                  as.numeric(format(middle_utc, "%M")) / 60

    declination <- 0.006918 - 0.399912 * cos(day_angle) +
                   0.070257 * sin(day_angle) -
                   0.006758 * cos(2 * day_angle) +
                   0.000907 * sin(2 * day_angle) -
                   0.002697 * cos(3 * day_angle) +
                   0.001480 * sin(3 * day_angle)
    time_equation <- 229.18 * (0.000075 + 0.001868 * cos(day_angle) -
                               0.032077 * sin(day_angle) -
                               0.014615 * cos(2 * day_angle) -
                               0.040890 * sin(2 * day_angle))
    distance_factor <- 1.000110 + 0.034221 * cos(day_angle) +
                       0.001280 * sin(day_angle) +
                       0.000719 * cos(2 * day_angle) +
                       0.000077 * sin(2 * day_angle)

    solar_time   <- utc_hours + longitude / 15 + time_equation / 60
    hour_angle   <- (solar_time - 12) * 15 * pi / 180
    latitude_rad <- latitude * pi / 180

    cos_zenith <- sin(latitude_rad) * sin(declination) +
                  cos(latitude_rad) * cos(declination) * cos(hour_angle)

    # The solar constant is 1367 W/m2; over one hour, Wh/m2.
    extraterrestrial_normal     <- 1367 * distance_factor
    extraterrestrial_horizontal <- pmax(0, extraterrestrial_normal * cos_zenith)

    rm(list = c("middle_utc", "day_angle", "utc_hours", "declination",
                "time_equation", "distance_factor", "solar_time",
                "hour_angle", "latitude_rad"))
  }

  # -------------------------------------------------------------
  # 3. Build the fields
  # 3600 turns J/m2 over one hour into Wh/m2, and 273.15 K into C.
  # The sun is taken as below the horizon when it is less than
  # min_sun_elevation above it, so that the direct normal radiation
  # does not grow without bound when the sun is low.
  # -------------------------------------------------------------
  {
    min_cos_zenith <- sin(min_sun_elevation * pi / 180)

    dry_bulb  <- series$t2m - 273.15
    dew_point <- pmin(series$d2m - 273.15, dry_bulb)
    humidity  <- 100 * exp(17.625 * dew_point / (243.04 + dew_point)) /
                 exp(17.625 * dry_bulb / (243.04 + dry_bulb))

    global_horizontal <- pmax(0, series$ssrd / 3600)
    direct_horizontal <- pmin(pmax(0, series$fdir / 3600), global_horizontal)
    direct_normal     <- ifelse(cos_zenith > min_cos_zenith,
                                direct_horizontal / cos_zenith,
                                0)
    direct_normal     <- pmin(direct_normal, extraterrestrial_normal)
    diffuse           <- global_horizontal -
                         ifelse(cos_zenith > min_cos_zenith,
                                direct_normal * cos_zenith,
                                0)

    wind_speed     <- sqrt(series$u10^2 + series$v10^2)
    wind_direction <- (270 - atan2(series$v10, series$u10) * 180 / pi) %% 360
    wind_direction[wind_speed == 0] <- 0
    sky_cover      <- round(pmin(pmax(series$tcc, 0), 1) * 10)

    epw_rows <- data.frame(
      year                        = as.integer(format(hour_end_local - 1, "%Y")),
      month                       = as.integer(format(hour_end_local - 1, "%m")),
      day                         = as.integer(format(hour_end_local - 1, "%d")),
      hour                        = as.integer(format(hour_end_local - 1, "%H")) + 1L,
      minute                      = 60L,
      data_source                 = "?9?9?9?9E0?9?9?9?9?9?9?9?9?9?9?9?9?9?9*9*9?9*9*9",
      dry_bulb                    = round(dry_bulb, 1),
      dew_point                   = round(dew_point, 1),
      relative_humidity           = round(pmin(pmax(humidity, 0), 100)),
      pressure                    = round(series$sp),
      extraterrestrial_horizontal = round(extraterrestrial_horizontal),
      extraterrestrial_normal     = round(extraterrestrial_normal),
      horizontal_infrared         = round(pmax(0, series$strd / 3600)),
      global_horizontal           = round(global_horizontal),
      direct_normal               = round(direct_normal),
      diffuse_horizontal          = round(pmax(0, diffuse)),
      global_illuminance          = 999999L,
      direct_illuminance          = 999999L,
      diffuse_illuminance         = 999999L,
      zenith_luminance            = 9999L,
      wind_direction              = round(wind_direction),
      wind_speed                  = round(wind_speed, 1),
      total_sky_cover             = sky_cover,
      opaque_sky_cover            = sky_cover,
      visibility                  = 9999L,
      ceiling_height              = 99999L,
      present_weather_observation = 9L,
      present_weather_codes       = 999999999L,
      precipitable_water          = 999L,
      aerosol_optical_depth       = 0.999,
      snow_depth                  = 999L,
      days_since_last_snowfall    = 99L,
      albedo                      = 999L,
      liquid_precipitation_depth  = round(pmax(0, series$tp * 1000), 1),
      liquid_precipitation_rate   = 1L,
      stringsAsFactors = FALSE
    )

    rm(list = c("series", "hour_end_local", "hour_end_utc", "cos_zenith",
                "extraterrestrial_normal", "extraterrestrial_horizontal",
                "dry_bulb", "dew_point", "humidity", "global_horizontal",
                "direct_horizontal", "direct_normal", "diffuse",
                "wind_speed", "wind_direction", "sky_cover",
                "min_cos_zenith"))
  }

  return(epw_rows)
}
