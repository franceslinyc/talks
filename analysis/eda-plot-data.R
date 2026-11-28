library(tidyverse)
library(devtools)
devtools::load_all("/Users/franceslin/GitHub/code_mtd_v17_b4/mtd")
setwd("/Users/franceslin/GitHub/talks/images")

# windspeed simulated data #1

J <- 5
expDecay <- function(x, la) exp(-la * x)
true_weight <- expDecay(1:J, 1)
true_weight <- true_weight / sum(true_weight)
param <- list(rho = c(0.7, 0.5, 0.3, 0.1, 0.1), shape = 7, rate = 1)
init_data <- c(5, 12, 7, 8, 10)
init_data <- init_data - 10 + 7
ndata <- 2000

seed_vec <- c(7)

for (i in 1:length(seed_vec)) {
  set.seed(seed_vec[i])

  sim_data <- rMTD(
    J,
    true_weight,
    "gamma",
    param,
    ndata,
    trun = TRUE,
    init_data = init_data
  )

  plot_title <- bquote(
    alpha == .(param$shape) * "," ~ beta == .(param$rate)
  )
  plot_df <- data.frame(t = seq_along(sim_data$y), y = sim_data$y)

  p_ts <- ggplot(plot_df, aes(t, y)) +
    geom_line() +
    labs(title = plot_title, x = "time", y = "value") +
    theme_bw()

  p_hist <- ggplot(plot_df, aes(y)) +
    geom_histogram(bins = 30) +
    labs(title = plot_title, x = "y", y = "Count") +
    theme_bw()

  tag <- paste0("shape", param$shape, "_beta", param$rate, "_r", i)

  ggsave(
    paste0("wind_ts_", tag, ".png"),
    p_ts,
    width = 6.5,
    height = 3.5,
    dpi = 300
  )
  ggsave(
    paste0("wind_hist_", tag, ".png"),
    p_hist,
    width = 6.5,
    height = 3.5,
    dpi = 300
  )
}

# # rainfall simulated data #1

# J <- 25
# init_data <- c(
#   0.2,
#   0.2,
#   1.2,
#   1.8,
#   0.7,
#   0.4,
#   0.2,
#   0.3,
#   0.2,
#   0.2,
#   0.2,
#   0.08,
#   0.08,
#   0.02,
#   0.07,
#   0.2,
#   0.05,
#   0.04,
#   0.06,
#   0.01,
#   0.05,
#   2.8,
#   1.1,
#   0.06,
#   0.5
# )
# ndata <- 8725
# seed_vec <- c(7)

# epsilon_values <- c(0.09)
# Pi_values <- c(0.35)

# num_to_str <- function(x) {
#   str_replace_all(sprintf("%.1f", x), "\\.", "")
# }

# param_grid <- expand.grid(epsilon = epsilon_values, Pi = Pi_values)

# for (i in 1:length(seed_vec)) {
#   set.seed(seed_vec[i])

#   for (j in 1:nrow(param_grid)) {
#     param <- list(
#       rho = c(
#         0.99,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.01,
#         0.5,
#         0.01,
#         0.01
#       ),
#       mu = 1.47,
#       beta = 3.43,
#       epsilon = param_grid$epsilon[j],
#       Pi = param_grid$Pi[j]
#     )

#     true_weight <- param$rho / sum(param$rho)

#     sim_data <- rMTD(
#       J,
#       true_weight,
#       "zigamma",
#       param,
#       ndata,
#       trun = TRUE,
#       init_data = init_data
#     )

#     # Optional: plot time series and histogram
#     plot_title <- bquote(
#       mu == .(param$mu) * "," ~ beta == .(param$beta) * "," ~ P == .(param$Pi)
#     )
#     plot_df <- data.frame(t = seq_along(sim_data$y), y = sim_data$y)

#     print(
#       ggplot(plot_df, aes(t, y)) +
#         geom_line() +
#         labs(title = plot_title, x = "time", y = "value") +
#         theme_bw()
#     )

#     print(
#       ggplot(plot_df, aes(y)) +
#         geom_histogram(bins = 30) +
#         labs(title = plot_title, x = "y", y = "Count") +
#         theme_bw()
#     )

#     # # Convert epsilon and Pi to 2-digit strings
#     # eps_str <- num_to_str(param$epsilon)
#     # Pi_str <- num_to_str(param$Pi)

#     # # Save results
#     # file_name <- paste0("sim_data_eps", eps_str, "_P", Pi_str, "_r", i, ".rds")
#     # saveRDS(sim_data, file = file_name)
#   }
# }

# rainfall simulated data #2

J <- 25
init_data <- c(
  0.08,
  0.08,
  0.02,
  0.1,
  0.2,
  0.1,
  0.1,
  1.1,
  6.9,
  0.2,
  0.4,
  0.2,
  0.075,
  0.057,
  0.046,
  0.06,
  0.01,
  0.05,
  0.4,
  0.3,
  0.06,
  0.04,
  0.065,
  0.084,
  0.023
)
ndata <- 5400
seed_vec <- c(7)

epsilon_values <- c(0.09)
Pi_values <- c(0.73)

num_to_str <- function(x) {
  str_replace_all(sprintf("%.1f", x), "\\.", "")
}

param_grid <- expand.grid(epsilon = epsilon_values, Pi = Pi_values)

for (i in 1:length(seed_vec)) {
  set.seed(seed_vec[i])

  for (j in 1:nrow(param_grid)) {
    param <- list(
      rho = c(
        0.99,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.01,
        0.5,
        0.01,
        0.01
      ),
      mu = 1.08,
      beta = 3.56,
      epsilon = param_grid$epsilon[j],
      Pi = param_grid$Pi[j]
    )

    true_weight <- param$rho / sum(param$rho)

    sim_data <- rMTD(
      J,
      true_weight,
      "zigamma",
      param,
      ndata,
      trun = TRUE,
      init_data = init_data
    )

    # Optional: plot time series and histogram
    plot_title <- bquote(
      mu == .(param$mu) * "," ~ beta == .(param$beta) * "," ~ P == .(param$Pi)
    )
    plot_df <- data.frame(t = seq_along(sim_data$y), y = sim_data$y)

    # print(
    #   ggplot(plot_df, aes(t, y)) +
    #     geom_line() +
    #     labs(title = plot_title, x = "time", y = "value") +
    #     theme_bw()
    # )

    # print(
    #   ggplot(plot_df, aes(y)) +
    #     geom_histogram(bins = 30) +
    #     labs(title = plot_title, x = "y", y = "Count") +
    #     theme_bw()
    # )

    p_ts <- ggplot(plot_df, aes(t, y)) +
      geom_line() +
      labs(title = plot_title, x = "time", y = "value") +
      theme_bw()

    p_hist <- ggplot(plot_df, aes(y)) +
      geom_histogram(bins = 30) +
      labs(title = plot_title, x = "y", y = "Count") +
      theme_bw()

    num_to_str <- function(x) str_replace_all(sprintf("%.2f", x), "\\.", "")
    tag <- paste0(
      "eps",
      num_to_str(param$epsilon),
      "_P",
      num_to_str(param$Pi),
      "_r",
      i
    )

    ggsave(
      paste0("rain_ts_", tag, ".png"),
      p_ts,
      width = 6.5,
      height = 3.5,
      dpi = 300
    )
    ggsave(
      paste0("rain_hist_", tag, ".png"),
      p_hist,
      width = 6.5,
      height = 3.5,
      dpi = 300
    )

    # # Convert epsilon and Pi to 2-digit strings
    # eps_str <- num_to_str(param$epsilon)
    # Pi_str <- num_to_str(param$Pi)

    # # Save results
    # file_name <- paste0("sim_data_eps", eps_str, "_P", Pi_str, "_r", i, ".rds")
    # saveRDS(sim_data, file = file_name)
  }
}
