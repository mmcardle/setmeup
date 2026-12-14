#!/usr/bin/env bats

setup() {
    load test_helper
    require_setup
}

# --- File existence ---

@test "managed dotfile exists: .config/setmeup/bashrc" {
    assert_file_exists "$HOME/.config/setmeup/bashrc"
}

@test "managed dotfile exists: .config/setmeup/zshrc" {
    assert_file_exists "$HOME/.config/setmeup/zshrc"
}

@test "managed dotfile exists: .aliases" {
    assert_file_exists "$HOME/.aliases"
}

@test "managed dotfile exists: .config/git/config" {
    assert_file_exists "$HOME/.config/git/config"
}

@test "managed dotfile exists: .config/mise/config.toml" {
    assert_file_exists "$HOME/.config/mise/config.toml"
}

@test "managed dotfile exists: .tmux.conf" {
    assert_file_exists "$HOME/.tmux.conf"
}

@test "tmux.conf enables mouse mode" {
    assert_file_contains "$HOME/.tmux.conf" "setw -g mouse on"
}

@test "tmux.conf sets prefix to C-a" {
    assert_file_contains "$HOME/.tmux.conf" "set -g prefix C-a"
}

@test "tmux.conf uses vi mode keys" {
    assert_file_contains "$HOME/.tmux.conf" "setw -g mode-keys vi"
}

@test "tmux.conf uses a truecolor-capable default terminal" {
    # screen-256color carries no RGB capability, so truecolor backgrounds
    # (e.g. highlight fills) get mangled under modern terminals like Ghostty.
    assert_file_contains "$HOME/.tmux.conf" 'set -g default-terminal "tmux-256color"'
}

@test "tmux.conf enables RGB truecolor passthrough for the outer terminal" {
    assert_file_contains "$HOME/.tmux.conf" "terminal-overrides"
    assert_file_contains "$HOME/.tmux.conf" ":RGB"
}

@test "tmux.conf no longer uses legacy screen-256color (regression)" {
    run grep -F 'screen-256color' "$HOME/.tmux.conf"
    [ "$status" -ne 0 ]
}

@test "tmux.conf loads tpm" {
    assert_file_contains "$HOME/.tmux.conf" "run '~/.tmux/plugins/tpm/tpm'"
}

@test "tmux.conf includes vim-tmux-navigator plugin" {
    assert_file_contains "$HOME/.tmux.conf" "christoomey/vim-tmux-navigator"
}

@test "tmux.conf includes tmux-sensible plugin" {
    assert_file_contains "$HOME/.tmux.conf" "tmux-plugins/tmux-sensible"
}

@test "tmux.conf includes tmux-yank plugin" {
    assert_file_contains "$HOME/.tmux.conf" "tmux-plugins/tmux-yank"
}

@test "tmux.conf includes tmux-pain-control plugin" {
    assert_file_contains "$HOME/.tmux.conf" "tmux-plugins/tmux-pain-control"
}

@test "tmux.conf includes tmux-fzf plugin" {
    assert_file_contains "$HOME/.tmux.conf" "sainnhe/tmux-fzf"
}

# omerxx/tmux-sessionx was deleted from GitHub (the whole account returns 404),
# so chezmoi can no longer download it. Sesh (Ctrl-a s) is the session switcher.
@test "tmux.conf does not reference the deleted tmux-sessionx plugin" {
    run grep -q "tmux-sessionx" "$HOME/.tmux.conf"
    [ "$status" -ne 0 ]
}

@test "chezmoi externals do not reference the deleted tmux-sessionx plugin" {
    run grep -rq "tmux-sessionx" "$(chezmoi source-path)/.chezmoiexternal.toml"
    [ "$status" -ne 0 ]
}

# --- Sesh popup launcher ---

@test "managed dotfile exists: .config/setmeup/sesh-popup.sh" {
    assert_file_exists "$HOME/.config/setmeup/sesh-popup.sh"
}

@test "managed dotfile exists: .config/sesh/sesh.toml" {
    assert_file_exists "$HOME/.config/sesh/sesh.toml"
}

@test "managed sesh config includes shared preview command" {
    assert_file_contains "$HOME/.config/sesh/sesh.toml" 'preview_command = "eza --all --git --icons --color=always {}"'
}

@test "managed sesh config includes shared session names" {
    assert_file_contains "$HOME/.config/sesh/sesh.toml" 'name = "zsh config"'
    assert_file_contains "$HOME/.config/sesh/sesh.toml" 'name = "tmux config"'
    assert_file_contains "$HOME/.config/sesh/sesh.toml" 'name = "sesh config"'
    assert_file_contains "$HOME/.config/sesh/sesh.toml" 'name = "tmuxinator config"'
}

@test "managed sesh config opens tmuxinator config" {
    assert_file_contains "$HOME/.config/sesh/sesh.toml" 'path = "~/.config/tmuxinator/"'
    assert_file_contains "$HOME/.config/sesh/sesh.toml" 'startup_command = "nvim default.yml"'
    assert_file_contains "$HOME/.config/sesh/sesh.toml" 'preview_command = "bat --color=always ~/.config/tmuxinator/default.yml"'
}

@test "sesh-popup.sh is executable" {
    [ -x "$HOME/.config/setmeup/sesh-popup.sh" ]
}

@test "sesh-popup.sh prepends mise shims to PATH" {
    assert_file_contains "$HOME/.config/setmeup/sesh-popup.sh" '.local/share/mise/shims'
}

@test "sesh-popup.sh invokes sesh connect" {
    assert_file_contains "$HOME/.config/setmeup/sesh-popup.sh" "sesh connect"
}

@test "sesh-popup.sh uses built-in fzf --tmux popup (not external fzf-tmux)" {
    assert_file_contains "$HOME/.config/setmeup/sesh-popup.sh" "fzf --tmux 80%,70%"
    if grep -q "fzf-tmux" "$HOME/.config/setmeup/sesh-popup.sh"; then
        echo "sesh-popup.sh references fzf-tmux; mise's fzf does not ship that script" >&2
        return 1
    fi
}

@test "sesh-popup.sh configures sesh preview" {
    # Preview window position is unchanged; the bind moved from `sesh preview {}`
    # to `sesh preview {2}` after the claude-waiting annotator added a
    # tab-delimited bare-name field at index 2.
    assert_file_contains "$HOME/.config/setmeup/sesh-popup.sh" "right:55%"
    assert_file_contains "$HOME/.config/setmeup/sesh-popup.sh" "sesh preview {2}"
}

@test "tmux.conf binds s to sesh-popup.sh" {
    assert_file_contains "$HOME/.tmux.conf" "bind-key \"s\" run-shell '~/.config/setmeup/sesh-popup.sh'"
}

@test "tmux.conf binds o to a popup shell that closes on exit" {
    # -E ("close popup when command exits") makes the popup self-dismiss
    # when the user types `exit` or Ctrl-D in the shell.
    assert_file_contains "$HOME/.tmux.conf" "bind-key \"o\" display-popup -E"
}

@test "tmux.conf no longer binds t to sesh" {
    run grep -E '^bind-key "t".*sesh' "$HOME/.tmux.conf"
    [ "$status" -ne 0 ]
}

@test "tmux.conf binds g to a zsh popup" {
    assert_file_contains "$HOME/.tmux.conf" "bind-key \"g\" display-popup -E -w 80% -h 80% \"zsh\""
}

@test "tmux.conf restores full scrollback and copy-mode (crash mitigation reverted — see TMUX_BUG.md)" {
    # The macOS arm64 copy-mode crash (tmux/tmux#5267) is an unfixed upstream
    # tmux-server bug, present byte-for-byte in every release (2.8..master) and
    # independent of the terminal emulator. The mitigation that disabled
    # copy-mode cost mouse scroll + copy-paste, so it was reverted on purpose:
    # this repo ships the full-featured (crash-prone) config again. These
    # assertions pin that reverted state so the mitigation can't sneak back in
    # un-noticed.
    assert_file_contains "$HOME/.tmux.conf" "set -g history-limit 1000000"
    # copy-mode is reachable again via the explicit Escape bind.
    run grep -E '^bind[[:space:]]+Escape[[:space:]]+copy-mode' "$HOME/.tmux.conf"
    [ "$status" -eq 0 ]
    # The copy-mode-disabling mitigation block must be gone.
    run grep -F 'Disable copy-mode entry' "$HOME/.tmux.conf"
    [ "$status" -ne 0 ]
    run grep -E '^bind -n WheelUpPane' "$HOME/.tmux.conf"
    [ "$status" -ne 0 ]
    # The capped history-limit is gone too.
    run grep -F 'history-limit 50000' "$HOME/.tmux.conf"
    [ "$status" -ne 0 ]
    # The prefix-S capture-pane scrollback workaround is removed.
    run grep -F 'tmux-scrollback' "$HOME/.tmux.conf"
    [ "$status" -ne 0 ]
}

@test "tpm is installed via chezmoi externals" {
    assert_dir_exists "$HOME/.tmux/plugins/tpm"
}

# --- Vim / Neovim ---

@test "managed dotfile exists: .vimrc" {
    assert_file_exists "$HOME/.vimrc"
}

@test "vimrc enables syntax highlighting" {
    assert_file_contains "$HOME/.vimrc" "syntax on"
}

@test "vimrc enables filetype plugin indent" {
    assert_file_contains "$HOME/.vimrc" "filetype plugin indent on"
}

# --- Nerd Font ---

@test "nerd font directory exists" {
    assert_dir_exists "$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
}

@test "nerd font ttf files are installed" {
    local count
    count=$(find "$HOME/.local/share/fonts/JetBrainsMonoNerdFont" -name "*.ttf" 2>/dev/null | wc -l)
    [ "$count" -gt 0 ]
}

@test "fontconfig finds JetBrainsMono nerd font" {
    run fc-list : family
    [[ "$output" == *"JetBrainsMono"* ]]
}

@test "system package installed: fontconfig" {
    assert_command_exists fc-cache
}

@test "tmux-tokyo-night theme plugin is installed" {
    assert_dir_exists "$HOME/.tmux/plugins/tmux-tokyo-night"
}

@test "tmux-resurrect plugin is installed" {
    assert_dir_exists "$HOME/.tmux/plugins/tmux-resurrect"
}

@test "tmux-yank plugin is installed" {
    assert_dir_exists "$HOME/.tmux/plugins/tmux-yank"
}


# --- Source injection ---

@test "bashrc sources setmeup config" {
    assert_file_contains "$HOME/.bashrc" '.config/setmeup/bashrc'
}

@test "zshrc sources setmeup config" {
    assert_file_contains "$HOME/.zshrc" '.config/setmeup/zshrc'
}

@test "source injection is idempotent" {
    # Count source lines — should be exactly 1 each
    local bash_count
    bash_count=$(grep -c '.config/setmeup/bashrc' "$HOME/.bashrc")
    [ "$bash_count" -eq 1 ]

    local zsh_count
    zsh_count=$(grep -c '.config/setmeup/zshrc' "$HOME/.zshrc")
    [ "$zsh_count" -eq 1 ]
}

# --- Templated values ---

@test "git config contains templated name" {
    assert_file_contains "$HOME/.config/git/config" "Test User"
}

@test "git config contains templated email" {
    assert_file_contains "$HOME/.config/git/config" "test@example.com"
}

# --- Aliases ---

@test "aliases file contains gs alias" {
    assert_file_contains "$HOME/.aliases" "alias gs="
}

@test "aliases file contains gd1 alias for single-column git diff" {
    assert_file_contains "$HOME/.aliases" "alias gd1='git -c delta.side-by-side=false diff'"
}

@test "aliases file contains gd2 alias for side-by-side git diff" {
    assert_file_contains "$HOME/.aliases" "alias gd2='git -c delta.side-by-side=true diff'"
}

@test "aliases file contains dc alias" {
    assert_file_contains "$HOME/.aliases" "alias dc="
}

@test "aliases file contains ll alias" {
    assert_file_contains "$HOME/.aliases" "alias ll="
}

# eza's --icons flag takes an optional always/auto/never value, so a bare
# --icons swallows the next argument: `ls somedir` becomes
# `eza --icons somedir` and fails. The value must be pinned with `=`.
@test "eza aliases pin --icons=auto so path arguments are not eaten" {
    assert_file_contains "$HOME/.aliases" 'alias ls="eza --icons=auto"'
    assert_file_contains "$HOME/.aliases" 'alias ll="eza -l --icons=auto"'
    assert_file_contains "$HOME/.aliases" 'alias la="eza -la --icons=auto"'
}

# --- Shell config sources aliases ---

@test "setmeup bashrc sources aliases" {
    assert_file_contains "$HOME/.config/setmeup/bashrc" ". ~/.aliases"
}

@test "setmeup zshrc sources aliases" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" "source ~/.aliases"
}

# --- Mise activation ---

@test "setmeup bashrc activates mise" {
    assert_file_contains "$HOME/.config/setmeup/bashrc" "mise activate bash"
}

@test "setmeup zshrc activates mise" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" "mise activate zsh"
}

# --- Aliases must be sourced AFTER mise activates so that
#     command -v checks in ~/.aliases see mise shims on PATH ---

@test "setmeup bashrc sources aliases after mise activation" {
    local file="$HOME/.config/setmeup/bashrc"
    local mise_line aliases_line
    mise_line=$(grep -n "mise activate bash" "$file" | head -1 | cut -d: -f1)
    aliases_line=$(grep -n '\. ~/\.aliases' "$file" | head -1 | cut -d: -f1)
    [ -n "$mise_line" ] || { echo "mise activation not found in $file" >&2; return 1; }
    [ -n "$aliases_line" ] || { echo "aliases source not found in $file" >&2; return 1; }
    if (( aliases_line < mise_line )); then
        echo "expected aliases source (line $aliases_line) to come AFTER mise activate (line $mise_line) in $file" >&2
        return 1
    fi
}

@test "setmeup zshrc sources aliases after mise activation" {
    local file="$HOME/.config/setmeup/zshrc"
    local mise_line aliases_line
    mise_line=$(grep -n "mise activate zsh" "$file" | head -1 | cut -d: -f1)
    aliases_line=$(grep -n "source ~/\.aliases" "$file" | head -1 | cut -d: -f1)
    [ -n "$mise_line" ] || { echo "mise activation not found in $file" >&2; return 1; }
    [ -n "$aliases_line" ] || { echo "aliases source not found in $file" >&2; return 1; }
    if (( aliases_line < mise_line )); then
        echo "expected aliases source (line $aliases_line) to come AFTER mise activate (line $mise_line) in $file" >&2
        return 1
    fi
}

# --- fzf Ctrl-R history integration ---

@test "setmeup zshrc guards fzf integration on fzf presence" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" '(( $+commands[fzf] ))'
}

@test "setmeup zshrc sources fzf zsh integration" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" "fzf --zsh"
}

@test "setmeup zshrc restores Ctrl-T default (fzf scoped to Ctrl-R only)" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" "transpose-chars"
}

@test "setmeup zshrc restores Alt-C default (fzf scoped to Ctrl-R only)" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" "capitalize-word"
}

@test "setmeup zshrc sources fzf integration after mise activation" {
    local file="$HOME/.config/setmeup/zshrc"
    local mise_line fzf_line
    mise_line=$(grep -n "mise activate zsh" "$file" | head -1 | cut -d: -f1)
    fzf_line=$(grep -n "fzf --zsh" "$file" | head -1 | cut -d: -f1)
    [ -n "$mise_line" ] || { echo "mise activation not found in $file" >&2; return 1; }
    [ -n "$fzf_line" ] || { echo "fzf integration not found in $file" >&2; return 1; }
    if (( fzf_line < mise_line )); then
        echo "expected fzf integration (line $fzf_line) to come AFTER mise activate (line $mise_line) in $file" >&2
        return 1
    fi
}

# --- SSH config ---

@test "setmeup bashrc configures SSH agent socket" {
    assert_file_contains "$HOME/.config/setmeup/bashrc" 'SSH_AUTH_SOCK="$HOME/.ssh/ssh_auth_sock"'
}

@test "setmeup zshrc configures SSH agent socket" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" 'SSH_AUTH_SOCK="$HOME/.ssh/ssh_auth_sock"'
}

@test "setmeup bashrc starts ssh-agent on stale socket" {
    assert_file_contains "$HOME/.config/setmeup/bashrc" 'ssh-agent -a "$SSH_AUTH_SOCK"'
}

@test "setmeup zshrc starts ssh-agent on stale socket" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" 'ssh-agent -a "$SSH_AUTH_SOCK"'
}

# --- Oh-my-zsh ---

@test "setmeup zshrc sets powerlevel10k theme" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" 'ZSH_THEME="powerlevel10k/powerlevel10k"'
}

@test "setmeup zshrc sources oh-my-zsh" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" 'source "$ZSH/oh-my-zsh.sh"'
}

@test "oh-my-zsh is installed" {
    assert_dir_exists "$HOME/.oh-my-zsh"
}

@test "powerlevel10k theme is installed" {
    assert_dir_exists "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
}

# --- Zsh chpwd hooks (auto-venv) ---

@test "setmeup zshrc autoloads add-zsh-hook" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" "autoload -Uz add-zsh-hook"
}

@test "changing directory does not list its contents" {
    local hooks="$BATS_TEST_TMPDIR/hooks.zsh"
    local target="$BATS_TEST_TMPDIR/directory with spaces"
    mkdir -p "$target"
    touch "$target/should-not-be-listed"
    # Exercise the directory hooks without starting SSH agents or update checks.
    sed -n '/^autoload -Uz add-zsh-hook/,/^add-zsh-hook chpwd _setmeup_chpwd_venv/p' \
        "$HOME/.config/setmeup/zshrc" > "$hooks"
    run zsh -f -c 'source "$1"; cd "$2"; [[ "$PWD" == "$2" ]]' zsh "$hooks" "$target"
    [ "$status" -eq 0 ]
    [ -z "$output" ]
}

@test "setmeup zshrc registers chpwd auto-venv hook" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" "add-zsh-hook chpwd _setmeup_chpwd_venv"
}

@test "setmeup zshrc auto-venv checks .venv and venv" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" ".venv venv"
}

@test "setmeup zshrc auto-venv deactivates on leaving tree" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" "deactivate"
}

@test "setmeup zshrc auto-venv guards against active VIRTUAL_ENV" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" '[[ -z "$VIRTUAL_ENV" ]]'
}

# --- Zsh plugins ---

@test "zsh-autosuggestions plugin is installed" {
    assert_dir_exists "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
}

@test "zsh-syntax-highlighting plugin is installed" {
    assert_dir_exists "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
}

@test "setmeup zshrc enables zsh-autosuggestions plugin" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" "zsh-autosuggestions"
}

@test "setmeup zshrc enables zsh-syntax-highlighting plugin" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" "zsh-syntax-highlighting"
}

# --- System packages (CLI tools) ---

@test "system package installed: htop" {
    assert_command_exists htop
}

@test "system package installed: tree" {
    assert_command_exists tree
}

@test "system package installed: ncdu" {
    assert_command_exists ncdu
}

@test "system package installed: tmux" {
    assert_command_exists tmux
}

@test "system package installed: tmuxinator" {
    assert_command_exists tmuxinator
}

@test "system package installed: neovim" {
    assert_command_exists nvim
}

@test "system package installed: httpie" {
    assert_command_exists http
}

@test "system package installed: socat" {
    assert_command_exists socat
}

# --- Modern tool aliases ---

@test "aliases file conditionally aliases cat to bat" {
    assert_file_contains "$HOME/.aliases" 'alias cat="bat'
}

@test "aliases file conditionally aliases ls to eza" {
    assert_file_contains "$HOME/.aliases" 'alias ls="eza'
}

@test "aliases file conditionally aliases ll to eza" {
    assert_file_contains "$HOME/.aliases" 'alias ll="eza -l'
}

@test "aliases file conditionally aliases la to eza" {
    assert_file_contains "$HOME/.aliases" 'alias la="eza -la'
}

@test "aliases file conditionally aliases grep to rg" {
    assert_file_contains "$HOME/.aliases" 'alias grep="rg'
}

@test "aliases file aliases s to the sesh popup launcher" {
    assert_file_contains "$HOME/.aliases" "alias s='~/.config/setmeup/sesh-popup.sh'"
}

@test "aliases file conditionally aliases mux to tmuxinator" {
    assert_file_contains "$HOME/.aliases" "alias mux='tmuxinator'"
}

# --- Tmuxinator default template (worktrunk-aware) ---

@test "managed dotfile exists: .config/tmuxinator/default.yml" {
    assert_file_exists "$HOME/.config/tmuxinator/default.yml"
}

@test "tmuxinator default template names sessions from base and ticket with sanitised dots" {
    # Tmux treats `.` as target syntax separator, so repo names like
    # `FIL-V5.2.16-RC1` and bases like `release.2026` must be
    # rewritten before becoming a session name.
    assert_file_contains "$HOME/.config/tmuxinator/default.yml" "name: <%= ((@args[2].to_s.empty? && 'staging') || @args[2]).gsub('.', '_') %>-<%= @args[1].gsub('.', '_') %>"
}

@test "tmuxinator default template roots panes in the source repo" {
    # Root must exist when tmuxinator cds into it; the worktree may not
    # exist yet, so we point at the source repo and cd to the worktree via pre_window.
    assert_file_contains "$HOME/.config/tmuxinator/default.yml" 'root: ~/devel/<%= @args[0] %>'
}

@test "tmuxinator default template does not hardcode worktree path (regression)" {
    # Regression: the ~/devel/<ticket> assumption broke when worktrunk's
    # default path template places worktrees at <repo>.<ticket> instead.
    local tmpl="$HOME/.config/tmuxinator/default.yml"
    run grep -F 'cd ~/devel/<%= @args[1] %>' "$tmpl"
    [ "$status" -ne 0 ]
}

@test "tmuxinator default template derives worktree path from wt list" {
    assert_file_contains "$HOME/.config/tmuxinator/default.yml" 'wt list --format json'
    assert_file_contains "$HOME/.config/tmuxinator/default.yml" 'select(.branch'
}

@test "tmuxinator pre_window resolves to the worktree that wt actually created" {
    # Mirror new-ticket.sh: put mise shims on PATH so wt/jq resolve
    # the same way they would at runtime.
    export PATH="$HOME/.local/share/mise/shims:$PATH"

    local repo="$BATS_TEST_TMPDIR/repo"
    mkdir -p "$repo"
    git -C "$repo" init -q -b main
    git -C "$repo" config user.email "test@example.com"
    git -C "$repo" config user.name "Test"
    git -C "$repo" commit --allow-empty -qm init

    local ticket="weird-ticket"
    ( cd "$repo" && wt -y switch --create "$ticket" -x true >/dev/null 2>&1 )

    local actual
    actual="$(git -C "$repo" worktree list --porcelain | awk -v b="refs/heads/$ticket" '
        /^worktree / { p = $2 }
        $1 == "branch" && $2 == b { print p; exit }
    ')"
    [ -n "$actual" ]
    [ -d "$actual" ]

    local tmpl="$HOME/.config/tmuxinator/default.yml"
    local expr
    expr="$(sed -n 's/^pre_window: //p' "$tmpl" | sed "s|<%= @args\[1\] %>|$ticket|g")"
    [ -n "$expr" ]

    local derived
    derived="$(cd "$repo" && eval "$expr" && pwd)"
    [ "$derived" = "$actual" ]
}

@test "tmuxinator default template creates the worktree from the base branch on first start" {
    assert_file_contains "$HOME/.config/tmuxinator/default.yml" 'on_project_first_start:'
    assert_file_contains "$HOME/.config/tmuxinator/default.yml" 'wt switch --create <%= @args[1] %> --base origin/<%= (@args[2].to_s.empty? && '\''staging'\'') || @args[2] %>'
}

@test "tmuxinator default template fetches the base from origin before creating the worktree" {
    # Without this fetch, `wt switch --create --base origin/<base>` would
    # use whatever origin/<base> happened to be at the last fetch — which
    # is why we'd otherwise start a ticket from a stale snapshot.
    assert_file_contains "$HOME/.config/tmuxinator/default.yml" 'git fetch origin <%= (@args[2].to_s.empty? && '\''staging'\'') || @args[2] %> && wt switch --create'
}

@test "tmuxinator default template switches (no --create) on restart" {
    assert_file_contains "$HOME/.config/tmuxinator/default.yml" 'on_project_restart:'
}

@test "tmuxinator default bootstrap pane prepares secrets and runs bootstrap-dev" {
    assert_file_contains "$HOME/.config/tmuxinator/default.yml" 'touch secrets.env && make bootstrap-dev'
}

# --- New-ticket launcher ---

@test "managed dotfile exists: .config/setmeup/new-ticket.sh" {
    assert_file_exists "$HOME/.config/setmeup/new-ticket.sh"
}

@test "new-ticket.sh is executable" {
    [ -x "$HOME/.config/setmeup/new-ticket.sh" ]
}

@test "new-ticket.sh starts tmuxinator default" {
    assert_file_contains "$HOME/.config/setmeup/new-ticket.sh" 'tmuxinator start default'
}

@test "new-ticket.sh passes ticket and base to tmuxinator" {
    assert_file_contains "$HOME/.config/setmeup/new-ticket.sh" 'base="${2:-staging}"'
    assert_file_contains "$HOME/.config/setmeup/new-ticket.sh" 'tmuxinator start default "$repo" "$ticket" "$base"'
}

@test "new-ticket.sh prompts for missing ticket and base" {
    assert_file_contains "$HOME/.config/setmeup/new-ticket.sh" 'read -r -p "ticket> " ticket'
    assert_file_contains "$HOME/.config/setmeup/new-ticket.sh" 'read -r -p "base [staging]> " base'
}

@test "new-ticket.sh uses fzf directly inside the popup" {
    local script="$HOME/.config/setmeup/new-ticket.sh"
    run grep -F 'fzf --tmux' "$script"
    [ "$status" -ne 0 ]
    assert_file_contains "$script" 'list_devel_repos | fzf \'
}

@test "new-ticket.sh popup mode prompts and defaults base to staging" {
    local script="$HOME/.config/setmeup/new-ticket.sh"
    local fake_home="$BATS_TEST_TMPDIR/fake-home"
    local capture="$BATS_TEST_TMPDIR/tmuxinator-args"
    mkdir -p "$fake_home/devel/app/.git" "$fake_home/.local/share/mise/shims"

    cat > "$fake_home/.local/share/mise/shims/fzf" <<'FAKE_FZF'
#!/usr/bin/env bash
sed -n '1p'
FAKE_FZF
    chmod +x "$fake_home/.local/share/mise/shims/fzf"

    cat > "$fake_home/.local/share/mise/shims/tmuxinator" <<'FAKE_TMUXINATOR'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$NEW_TICKET_CAPTURE"
FAKE_TMUXINATOR
    chmod +x "$fake_home/.local/share/mise/shims/tmuxinator"

    run bash -c 'printf "FIL-123\n\n" | HOME="$1" NEW_TICKET_CAPTURE="$2" "$3"' bash "$fake_home" "$capture" "$script"
    [ "$status" -eq 0 ]
    [ "$(tr '\n' ' ' < "$capture")" = "start default app FIL-123 staging " ]
}

@test "tmux.conf binds n to new-ticket in a popup" {
    assert_file_contains "$HOME/.tmux.conf" 'bind-key "n" display-popup'
    assert_file_contains "$HOME/.tmux.conf" '~/.config/setmeup/new-ticket.sh'
    run grep -F 'command-prompt -p "ticket:,base:"' "$HOME/.tmux.conf"
    [ "$status" -ne 0 ]
}

# --- Checkout-ticket launcher ---

@test "managed dotfile exists: .config/setmeup/checkout-ticket.sh" {
    assert_file_exists "$HOME/.config/setmeup/checkout-ticket.sh"
}

@test "checkout-ticket.sh is executable" {
    [ -x "$HOME/.config/setmeup/checkout-ticket.sh" ]
}

@test "checkout-ticket.sh starts tmuxinator checkout" {
    assert_file_contains "$HOME/.config/setmeup/checkout-ticket.sh" 'tmuxinator start checkout'
}

@test "checkout-ticket.sh passes branch and repo to tmuxinator" {
    assert_file_contains "$HOME/.config/setmeup/checkout-ticket.sh" 'tmuxinator start checkout "$repo" "$branch"'
}

@test "checkout-ticket.sh enumerates branches via git for-each-ref" {
    assert_file_contains "$HOME/.config/setmeup/checkout-ticket.sh" 'git -C "$HOME/devel/$repo" for-each-ref'
    assert_file_contains "$HOME/.config/setmeup/checkout-ticket.sh" 'refs/heads'
    assert_file_contains "$HOME/.config/setmeup/checkout-ticket.sh" 'refs/remotes/origin'
}

@test "checkout-ticket.sh fetches origin before listing branches" {
    assert_file_contains "$HOME/.config/setmeup/checkout-ticket.sh" 'git -C "$HOME/devel/$repo" fetch origin'
}

@test "checkout-ticket.sh uses fzf directly inside the popup" {
    local script="$HOME/.config/setmeup/checkout-ticket.sh"
    run grep -F 'fzf --tmux' "$script"
    [ "$status" -ne 0 ]
    assert_file_contains "$script" 'list_devel_repos | fzf \'
}

@test "checkout-ticket.sh popup mode picks repo then branch via fzf" {
    local script="$HOME/.config/setmeup/checkout-ticket.sh"
    local fake_home="$BATS_TEST_TMPDIR/fake-home"
    local capture="$BATS_TEST_TMPDIR/tmuxinator-args"
    mkdir -p "$fake_home/.local/share/mise/shims"

    # Build a real git repo with a couple of local branches so for-each-ref
    # returns something. fzf will pick the first listed branch.
    local repo_dir="$fake_home/devel/app"
    mkdir -p "$repo_dir"
    git -C "$repo_dir" init -q -b main
    git -C "$repo_dir" config user.email "test@example.com"
    git -C "$repo_dir" config user.name "Test"
    git -C "$repo_dir" commit --allow-empty -qm init
    git -C "$repo_dir" branch FIL-existing

    cat > "$fake_home/.local/share/mise/shims/fzf" <<'FAKE_FZF'
#!/usr/bin/env bash
sed -n '1p'
FAKE_FZF
    chmod +x "$fake_home/.local/share/mise/shims/fzf"

    cat > "$fake_home/.local/share/mise/shims/tmuxinator" <<'FAKE_TMUXINATOR'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$CHECKOUT_TICKET_CAPTURE"
FAKE_TMUXINATOR
    chmod +x "$fake_home/.local/share/mise/shims/tmuxinator"

    # No stdin needed — the script picks repo and branch via fzf
    run bash -c 'HOME="$1" CHECKOUT_TICKET_CAPTURE="$2" "$3" </dev/null' bash "$fake_home" "$capture" "$script"
    [ "$status" -eq 0 ]
    # tmuxinator should be invoked: start checkout <repo> <branch>
    local args
    args="$(tr '\n' ' ' < "$capture")"
    [[ "$args" == "start checkout app "*" " ]]
    # Branch must be one of the repo's branches (first alphabetically: FIL-existing or main)
    [[ "$args" == *"FIL-existing"* || "$args" == *"main"* ]]
}

@test "tmux.conf binds m to checkout-ticket in a popup" {
    assert_file_contains "$HOME/.tmux.conf" 'bind-key "m" display-popup'
    assert_file_contains "$HOME/.tmux.conf" '~/.config/setmeup/checkout-ticket.sh'
    # Default prefix-m (select-pane -m) must be unbound first so our binding wins.
    assert_file_contains "$HOME/.tmux.conf" 'unbind-key -T prefix m'
}

# --- Tmuxinator checkout template ---

@test "managed dotfile exists: .config/tmuxinator/checkout.yml" {
    assert_file_exists "$HOME/.config/tmuxinator/checkout.yml"
}

@test "tmuxinator checkout template uses wt switch without --create" {
    # checkout.yml attaches to an existing branch — must not pass --create
    # (which forces creation of a new branch and would conflict).
    local tmpl="$HOME/.config/tmuxinator/checkout.yml"
    assert_file_contains "$tmpl" 'wt switch <%= @args[1] %>'
    run grep -F 'wt switch --create' "$tmpl"
    [ "$status" -ne 0 ]
}

@test "tmuxinator checkout template fetches origin on first start" {
    # Without a fetch, a freshly-pushed remote branch would be invisible to wt.
    assert_file_contains "$HOME/.config/tmuxinator/checkout.yml" 'git fetch origin && wt switch'
}

@test "tmuxinator checkout template fast-forwards the branch to origin on first start" {
    # `wt switch` only materialises the worktree on the local branch ref; if the
    # local branch is behind origin the worktree shows stale content. After the
    # fetch+switch we fast-forward the worktree to origin/<branch> so checkout
    # always lands on the latest pushed changes. --ff-only (tolerated) leaves
    # un-pushed local commits and local-only branches untouched.
    assert_file_contains "$HOME/.config/tmuxinator/checkout.yml" 'merge --ff-only origin/<%= @args[1] %>'
}

@test "tmuxinator checkout template derives worktree path from wt list" {
    assert_file_contains "$HOME/.config/tmuxinator/checkout.yml" 'wt list --format json'
    assert_file_contains "$HOME/.config/tmuxinator/checkout.yml" 'select(.branch'
}

# --- Worktrunk shell integration ---

@test "setmeup zshrc sources worktrunk shell init when wt is present" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" 'command -v wt'
    assert_file_contains "$HOME/.config/setmeup/zshrc" 'wt config shell init zsh'
}

@test "setmeup bashrc sources worktrunk shell init when wt is present" {
    assert_file_contains "$HOME/.config/setmeup/bashrc" 'command -v wt'
    assert_file_contains "$HOME/.config/setmeup/bashrc" 'wt config shell init bash'
}

# --- EDITOR environment variable ---

@test "setmeup bashrc exports EDITOR as vim" {
    assert_file_contains "$HOME/.config/setmeup/bashrc" "export EDITOR='vim'"
}

@test "setmeup zshrc exports EDITOR as vim" {
    assert_file_contains "$HOME/.config/setmeup/zshrc" "export EDITOR='vim'"
}

@test "interactive bash has EDITOR=vim" {
    run bash -ic 'echo "EDITOR_IS:$EDITOR"'
    echo "$output" | grep -qx 'EDITOR_IS:vim'
}

@test "interactive zsh has EDITOR=vim" {
    run zsh -ic 'echo "EDITOR_IS:$EDITOR"'
    echo "$output" | grep -qx 'EDITOR_IS:vim'
}

@test "interactive bash has mux alias for tmuxinator" {
    run bash -ic 'alias mux'
    [ "$status" -eq 0 ]
    [[ "$output" == *"tmuxinator"* ]]
}

@test "interactive zsh has mux alias for tmuxinator" {
    run zsh -ic 'alias mux'
    [ "$status" -eq 0 ]
    [[ "$output" == *"tmuxinator"* ]]
}

# --- tmuxinator completion (shipped by package manager) ---

@test "tmuxinator package ships bash completion" {
    # On Debian/Ubuntu the apt package installs a bash-completion file.
    # If this regresses we need to vendor the completion file.
    run bash -c 'dpkg -L tmuxinator 2>/dev/null | grep -E "bash.?completion"'
    [ "$status" -eq 0 ]
    [ -n "$output" ]
}

@test "tmuxinator package ships zsh completion" {
    run bash -c 'dpkg -L tmuxinator 2>/dev/null | grep -E "(zsh|_tmuxinator)"'
    [ "$status" -eq 0 ]
    [ -n "$output" ]
}

# --- retry_until_fail function ---

@test "aliases file defines retry_until_fail function" {
    assert_file_contains "$HOME/.aliases" "retry_until_fail()"
}

@test "retry_until_fail passes when all attempts succeed" {
    source "$HOME/.aliases"
    run retry_until_fail 3 true
    [ "$status" -eq 0 ]
    [[ "$output" == *"All 3 attempts passed"* ]]
}

@test "retry_until_fail fails immediately on first failure" {
    source "$HOME/.aliases"
    run retry_until_fail 3 false
    [ "$status" -eq 1 ]
    [[ "$output" == *"Failed on attempt 1"* ]]
}

@test "retry_until_fail stops at the failing attempt" {
    source "$HOME/.aliases"
    # Script that succeeds once then fails
    local tmpscript
    tmpscript=$(mktemp)
    echo '#!/bin/bash
    if [ ! -f /tmp/retry_until_fail_test_ran ]; then
        touch /tmp/retry_until_fail_test_ran
        exit 0
    fi
    exit 1' > "$tmpscript"
    chmod +x "$tmpscript"
    rm -f /tmp/retry_until_fail_test_ran

    run retry_until_fail 3 "$tmpscript"
    [ "$status" -eq 1 ]
    [[ "$output" == *"Failed on attempt 2"* ]]

    rm -f /tmp/retry_until_fail_test_ran "$tmpscript"
}

# --- Global gitignore ---

@test "managed dotfile exists: .config/git/ignore" {
    assert_file_exists "$HOME/.config/git/ignore"
}

@test "git config sets excludesFile" {
    assert_file_contains "$HOME/.config/git/config" "excludesFile"
}

@test "global gitignore contains .DS_Store" {
    assert_file_contains "$HOME/.config/git/ignore" ".DS_Store"
}

@test "global gitignore contains .env" {
    assert_file_contains "$HOME/.config/git/ignore" ".env"
}

@test "global gitignore contains node_modules" {
    assert_file_contains "$HOME/.config/git/ignore" "node_modules"
}

@test "global gitignore contains IDE files" {
    assert_file_contains "$HOME/.config/git/ignore" ".idea"
}

# --- git-delta ---

@test "git config sets delta as pager" {
    assert_file_contains "$HOME/.config/git/config" "pager = delta"
}

@test "git config sets delta as interactive diffFilter" {
    assert_file_contains "$HOME/.config/git/config" "diffFilter = delta --color-only"
}

@test "git config enables delta navigate" {
    assert_file_contains "$HOME/.config/git/config" "navigate = true"
}

@test "git config enables delta side-by-side" {
    assert_file_contains "$HOME/.config/git/config" "side-by-side = true"
}

@test "git config enables delta line-numbers" {
    assert_file_contains "$HOME/.config/git/config" "line-numbers = true"
}

@test "git config sets zdiff3 merge conflict style" {
    assert_file_contains "$HOME/.config/git/config" "conflictstyle = zdiff3"
}

# --- macOS defaults script ---

# --- Chezmoi scripts fail fast if mise is missing ---

@test "install-mise-tools script fails fast without mise guard" {
    run grep -c "skipping tool install" "$HOME/setmeup/home/.chezmoiscripts/run_after_onchange_003-install-mise-tools.sh.tmpl"
    [ "$output" = "0" ]
}

@test "install-agent-skills script fails fast without mise guard" {
    run grep -c "skipping agent skills install" "$HOME/setmeup/home/.chezmoiscripts/run_after_onchange_004-install-agent-skills.sh.tmpl"
    [ "$output" = "0" ]
}

@test "mise installs Claude Code as a native binary, not the npm package" {
    # mise installs npm packages without running their postinstall scripts,
    # which leaves the npm Claude Code package with a placeholder instead of
    # the real binary. The aqua package downloads the binary directly.
    local config="$HOME/setmeup/home/dot_config/mise/config.toml"
    assert_file_contains "$config" '"aqua:anthropics/claude-code"'
    run grep -F "npm:@anthropic-ai/claude-code" "$config"
    [ "$status" -ne 0 ]
}

@test "mise installs codex, opencode and pi as native binaries, not npm packages" {
    local config="$HOME/setmeup/home/dot_config/mise/config.toml"
    assert_file_contains "$config" '[tools."github:openai/codex"]'
    assert_file_contains "$config" '"aqua:anomalyco/opencode"'
    assert_file_contains "$config" '"github:earendil-works/pi"'
    run grep -E 'npm:(@openai/codex|opencode-ai|@earendil-works/pi-coding-agent)' "$config"
    [ "$status" -ne 0 ]
}

@test "mise installs the full codex package, not the standalone codex binary" {
    # aqua:openai/codex downloads only the `codex` executable. Codex also needs
    # codex-code-mode-host beside it, which only the codex-package-* archives
    # in the GitHub release contain.
    local config="$HOME/setmeup/home/dot_config/mise/config.toml"
    run grep -F '"aqua:openai/codex"' "$config"
    [ "$status" -ne 0 ]

    local target
    for target in aarch64-apple-darwin x86_64-apple-darwin \
        aarch64-unknown-linux-musl x86_64-unknown-linux-musl; do
        assert_file_contains "$config" "codex-package-${target}.tar.gz"
    done
}

@test "mise config does not pin a codex version" {
    local config="$HOME/setmeup/home/dot_config/mise/config.toml"
    run grep -A1 -F '[tools."github:openai/codex"]' "$config"
    [[ "$output" == *'version = "latest"'* ]]
}

@test "install-agent-skills runs Claude Code through mise without repairing the npm package" {
    local script="$HOME/setmeup/home/.chezmoiscripts/run_after_onchange_004-install-agent-skills.sh.tmpl"
    run grep -E "install\.cjs|npm:@anthropic-ai/claude-code|command -v claude" "$script"
    [ "$status" -ne 0 ]
}

# --- Neovim ---

@test "nvim init.lua exists" {
    assert_file_exists "$HOME/.config/nvim/init.lua"
}

@test "nvim init.lua sources vimrc" {
    assert_file_contains "$HOME/.config/nvim/init.lua" ".vimrc"
}

@test "nvim init.lua includes lazy.nvim bootstrap" {
    assert_file_contains "$HOME/.config/nvim/init.lua" "lazy.nvim"
}

@test "nvim init.vim does not exist" {
    if [[ -f "$HOME/.config/nvim/init.vim" ]]; then
        echo "init.vim should not exist alongside init.lua" >&2
        return 1
    fi
}

@test "macos-defaults script exists in chezmoi source" {
    assert_file_exists "$HOME/setmeup/home/.chezmoiscripts/run_onchange_002-macos-defaults.sh.tmpl"
}

@test "macos-defaults script sets Finder to show hidden files" {
    assert_file_contains "$HOME/setmeup/home/.chezmoiscripts/run_onchange_002-macos-defaults.sh.tmpl" "AppleShowAllFiles"
}

@test "macos-defaults script sets fast key repeat" {
    assert_file_contains "$HOME/setmeup/home/.chezmoiscripts/run_onchange_002-macos-defaults.sh.tmpl" "KeyRepeat"
}

@test "macos-defaults script disables auto-correct" {
    assert_file_contains "$HOME/setmeup/home/.chezmoiscripts/run_onchange_002-macos-defaults.sh.tmpl" "NSAutomaticSpellingCorrectionEnabled"
}

@test "macos-defaults script shows all file extensions" {
    assert_file_contains "$HOME/setmeup/home/.chezmoiscripts/run_onchange_002-macos-defaults.sh.tmpl" "AppleShowAllExtensions"
}

@test "macos-defaults script enables tap to click" {
    assert_file_contains "$HOME/setmeup/home/.chezmoiscripts/run_onchange_002-macos-defaults.sh.tmpl" "com.apple.driver.AppleBluetoothMultitouch.trackpad"
}

@test "nvim lsp plugin spec exists" {
    assert_file_exists "$HOME/.config/nvim/lua/plugins/lsp.lua"
}

@test "nvim lsp config includes gopls" {
    assert_file_contains "$HOME/.config/nvim/lua/plugins/lsp.lua" "gopls"
}

@test "nvim lsp config includes pyright" {
    assert_file_contains "$HOME/.config/nvim/lua/plugins/lsp.lua" "pyright"
}

@test "nvim lsp config includes rust_analyzer" {
    assert_file_contains "$HOME/.config/nvim/lua/plugins/lsp.lua" "rust_analyzer"
}

@test "nvim lsp config includes ts_ls" {
    assert_file_contains "$HOME/.config/nvim/lua/plugins/lsp.lua" "ts_ls"
}

@test "nvim treesitter plugin spec exists" {
    assert_file_exists "$HOME/.config/nvim/lua/plugins/treesitter.lua"
}

@test "nvim telescope plugin spec exists" {
    assert_file_exists "$HOME/.config/nvim/lua/plugins/telescope.lua"
}

# --- Scripts run on macOS's stock bash 3.2 ---
#
# macOS ships /bin/bash 3.2, and a fresh machine has no newer bash on PATH, so
# `#!/usr/bin/env bash` resolves to 3.2. Bash 4+ features such as associative
# arrays (`declare -A`) crash there with "declare: -A: invalid option", and
# bash 3.2 cannot split fields on IFS=$'\x01' (it uses that byte internally),
# so every record lands in the first variable.

@test "shipped scripts avoid bash 4+ only features" {
    run grep -rnE "declare -[aA]*[An]|local -[aA]*[An]|typeset -[aA]*[An]|mapfile|readarray|\\$\\{[A-Za-z_]+(,,|\\^\\^)|IFS=\\$'\\\\x01'" \
        "$HOME/setmeup/home" "$HOME/setmeup/bootstrap.sh" "$HOME/setmeup/update.sh"
    if [ "$status" -eq 0 ]; then
        echo "features missing from bash 3.2 found (macOS /bin/bash is 3.2):" >&2
        echo "$output" >&2
        return 1
    fi
}
