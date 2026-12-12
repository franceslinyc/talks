library(ggplot2)
setwd("/Users/franceslin/GitHub/talks/images")

steps <- c("Initialize", "Prepare", "Configure", "Train", "Validate", "Predict")
notes <- list(
  MTD = c(
    "R/C++: mtd\n package",
    "Load, preprocess,\nsplit",
    "# lags, model spec \n(gamma, zigamma), \nweights (CDP)",
    "Bayesian MCMC\non HPC",
    "MCMC convergence \ndiagnostics",
    "95% predictive\nintervals\n(+ point forecasts)"
  ),
  LSTM = c(
    "Python: PyTorch\n wrapper",
    "Load, preprocess,\nsplit",
    "# lags, archit (LSTM, \nRNN, GRU, \ntransformer),\noptimizer + loss",
    "Backpropagation \nthrough time \n+ Adam",
    "Train/validation\nloss curves",
    "Point forecasts"
  )
)
df <- do.call(
  rbind,
  lapply(names(notes), function(m) {
    data.frame(
      model = m,
      step = steps,
      x = 1:6,
      y = ifelse(m == "MTD", 2, 0),
      note = notes[[m]]
    )
  })
)
hdr <- data.frame(x = 1:6, y = 3.1, step = steps)
ggplot(df, aes(x, y)) +
  geom_tile(
    aes(fill = model),
    width = 0.92,
    height = 1.5,
    alpha = 0.18,
    color = "grey40"
  ) +
  geom_text(aes(label = note), size = 4.2, lineheight = 0.95) +
  geom_text(data = hdr, aes(label = step), fontface = "bold", size = 5) +
  geom_segment(
    data = data.frame(x = 1:5 + 0.33, xend = 1:5 + 0.67, y = 3.1),
    aes(x = x, xend = xend, y = y, yend = y),
    arrow = arrow(length = unit(0.12, "inches"), type = "closed"),
    color = "grey40"
  ) +
  annotate(
    "text",
    x = 0.35,
    y = c(2, 0),
    label = c("MTD", "LSTM"),
    fontface = "bold",
    size = 6,
    hjust = 1
  ) +
  scale_fill_manual(values = c(MTD = "#2c62b8", LSTM = "#d9300e")) +
  coord_cartesian(xlim = c(-0.2, 6.5), ylim = c(-0.8, 3.5), clip = "off") +
  theme_void() +
  theme(legend.position = "none")
ggsave(
  "ml_pipelines.png",
  width = 13,
  height = 4.5,
  dpi = 200,
  bg = "white"
)
