1. gkm always loads global so `load_project -p global` loads the global twice

2. GKM could use a fetch var method so I can say 'MY_VAR=$(gkm fetch -p neovim VAR_NAME)'
    This could also be `load_project_var -p project VAR_NAME` instead of being in `gkm`
    What ever is the best fit.
