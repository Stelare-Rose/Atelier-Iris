alias l="eza -l --icons=always"
alias ls="eza -g --icons=always"
alias lt="eza -T --icons=always"
zoxide init fish --cmd cd | source
if status is-interactive
  starship init fish | source
  if not set -q ASCIINEMA_REC
    fastfetch
  end
end
