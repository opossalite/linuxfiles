require("yamb"):setup {
    jump_notify = true,
    cli = "fzf",
    keys = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789",
}

require("session"):setup {
  sync_yanked = true,
}
