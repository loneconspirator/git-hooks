# User Level Git Hooks

This is a collection of git hooks that you can set as your hooks directory. Most of the hooks just look for and try to call repo level hooks, but some check to see if there may have been dependancy changes, and if so, run the appropriate installer.

## To Use:

Set git to use this directory as the hooks directory globally (per user)

```bash
git config --global core.hooksPath /path/to/git-hooks
```

Then as you pull in changes, it will check and try to run package installers.

N.B. This will not run the installers when the dependancy changes are local, you are expected to install the libraries you add.
