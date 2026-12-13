local zoxide = require("zoxide")

zoxide:setup {
  update_db = false
}

os.execute("zoxide query -l >/dev/null 2>&1")
