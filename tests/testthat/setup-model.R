# Load the model's functions before the tests run.
for (file in list.files(test_path("..", "..", "R"), pattern = "[.]R$", full.names = TRUE)) {
  source(file, local = FALSE)
}
