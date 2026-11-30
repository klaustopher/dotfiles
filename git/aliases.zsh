# The rest of my fun git aliases
alias gl='git pull --prune'
alias gr='git pull --rebase'
alias gclean="git pull --rebase && git fetch -p && for branch in \$(git branch -vv | grep ': gone]' | awk '{print \$1}'); do git branch -d \$branch; done"
alias gp='git push --follow-tags'
alias gc='git commit --verbose'
alias gco='git checkout'
alias gb='git branch'
alias gst='git status -sb'
alias gsw='git switch'
alias grm="git status | grep deleted | awk '{\$1=\$2=\"\"; print \$0}' | \
           perl -pe 's/^[ \t]*//' | sed 's/ /\\\\ /g' | xargs git rm"
