source(here::here("R", "config.R"))
source(here("R", "utils.R"))

library(httr2)


art <- request("https://api.figshare.com/v2/articles/6187256") |>
  req_perform() |>
  resp_body_json()


options(timeout = 5000)                     # 185 MB, so allow time, but zipped so rather fast
if (!file.exists(RAW_DIR)) { #download only if it doesnt exist
  print("hello")
  download.file(art$files[[1]]$download_url, RAW_DIR, mode = "wb")
  }


stopifnot(unname(tools::md5sum(file.path(RAW_DIR, f$name))) == art$files[[1]]$computed_md5)

unzip(file.path(RAW_DIR, f$name), exdir = file.path(RAW_DIR, "diorisis"))


log_info(sprintf("Diorisis downloaded and saved."))