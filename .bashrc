#
# ~/.bashrc — Mac-sharp minimal shell
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# User binaries
[[ ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"

# ── Environment & pager ───────────────────────────────────────────────────────
export EDITOR='nvim'
export VISUAL='nvim'
export PAGER='less'
export LESS='-RFX'
export BAT_THEME='ansi'
if command -v bat >/dev/null 2>&1; then
    export MANPAGER="sh -c 'col -bx | bat -l man -p'"
    export MANROFFOPT='-c'
else
    export MANROFFOPT='-c'
    export LESS_TERMCAP_mb=$'\e[1;32m'
    export LESS_TERMCAP_md=$'\e[1;36m'
    export LESS_TERMCAP_me=$'\e[0m'
    export LESS_TERMCAP_so=$'\e[01;48;5;236;37m'
    export LESS_TERMCAP_se=$'\e[0m'
    export LESS_TERMCAP_us=$'\e[4;32m'
    export LESS_TERMCAP_ue=$'\e[0m'
fi

# ── History & navigation ──────────────────────────────────────────────────────
HISTSIZE=50000
HISTFILESIZE=100000
HISTTIMEFORMAT='%F %T  '
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend checkwinsize autocd cdspell dirspell globstar 2>/dev/null

# ── Readline ergonomics (zsh / macOS feel in bash) ────────────────────────────
bind 'set completion-ignore-case on'
bind 'set completion-map-case on'
bind 'set mark-symlinked-directories on'
bind 'set show-all-if-ambiguous on'
bind 'set colored-stats on'
bind 'set visible-stats on'
bind 'set colored-completion-prefix on'
bind 'set bell-style none'
bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'

# ── Aliases (auto-colored with Ghostty's dankcolors OKLCH palette) ────────────
alias ls='ls --color=auto --group-directories-first'
alias ll='ls -alFh --color=auto --group-directories-first'
alias la='ls -AF --color=auto --group-directories-first'
alias l='ls -CF --color=auto --group-directories-first'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ff='fastfetch'
alias cls='clear'
alias reload='exec bash'
alias dgpu='DRI_PRIME=1'
alias gs='git status -sb'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate -n 20'
alias v='nvim'

# ── Command duration timer (Bash 5+ EPOCHREALTIME via PS0, zero overhead) ─────
__cmd_start=''
__cmd_dur=''
PS0='${__cmd_start:0:$((__cmd_start_ms=10#${EPOCHREALTIME/./}/1000, 0))}'

__format_duration() {
    local ms=$1
    if (( ms >= 60000 )); then
        local m=$((ms / 60000))
        local s=$(((ms % 60000) / 1000))
        printf '%dm%ds' "$m" "$s"
    elif (( ms >= 2000 )); then
        local s=$((ms / 1000))
        local d=$(((ms % 1000) / 100))
        printf '%d.%ds' "$s" "$d"
    fi
}

# ── Smart shortened path (~/a/b/current) ──────────────────────────────────────
__short_path() {
    local p=${PWD/#$HOME/\~}
    local IFS='/'
    local parts=($p)
    local n=${#parts[@]}
    if (( n <= 3 )); then
        printf '%s' "$p"
        return
    fi
    local out='' i
    for (( i = 0; i < n - 1; i++ )); do
        if [[ ${parts[i]} == '~' || -z ${parts[i]} ]]; then
            out+="${parts[i]}"
        else
            out+="${parts[i]:0:1}"
        fi
        out+='/'
    done
    out+="${parts[n-1]}"
    printf '%s' "$out"
}

# ── Fast git status (branch, staged +, unstaged *, untracked ?, ahead/behind) ─
__prompt_git() {
    local out line branch='' ahead=0 behind=0
    local staged=0 dirty=0 untracked=0
    out=$(git status --porcelain=v2 --branch 2>/dev/null) || return

    while IFS= read -r line; do
        case $line in
            '# branch.head '*)
                branch=${line#\# branch.head }
                [[ $branch == '(detached)' ]] && branch=$(git rev-parse --short HEAD 2>/dev/null)
                ;;
            '# branch.ab '*)
                local ab=${line#\# branch.ab }
                ahead=${ab%% *}
                ahead=${ahead#+}
                behind=${ab##* }
                behind=${behind#-}
                ;;
            '1 '*|'2 '*)
                local xy=${line:2:2}
                [[ ${xy:0:1} != '.' ]] && staged=1
                [[ ${xy:1:1} != '.' ]] && dirty=1
                ;;
            'u '*) dirty=1 ;;
            '? '*) untracked=1 ;;
        esac
    done <<< "$out"

    [[ -z $branch ]] && return
    local flags=''
    (( dirty ))     && flags+='\[\e[0;33m\]*'
    (( staged ))    && flags+='\[\e[0;32m\]+'
    (( untracked )) && flags+='\[\e[38;5;8m\]?'
    (( ahead > 0 )) && flags+='\[\e[0;36m\]↑'"$ahead"
    (( behind > 0 )) && flags+='\[\e[0;35m\]↓'"$behind"
    [[ -n $flags ]] && flags=" ${flags}"
    printf '  \[\e[0;32m\]%s\[\e[0m\]%s\[\e[0m\]' "$branch" "$flags"
}

# ── Subtle runtime context (only when relevant) ───────────────────────────────
__prompt_ctx() {
    local ctx=''
    if [[ -n ${VIRTUAL_ENV:-} ]]; then
        ctx+=" py ${VIRTUAL_ENV##*/}"
    elif [[ -f pyproject.toml || -f requirements.txt ]]; then
        ctx+=' py'
    fi
    [[ -f package.json ]] && ctx+=' node'
    [[ -f Cargo.toml ]]   && ctx+=' rs'
    [[ -f go.mod ]]       && ctx+=' go'
    [[ -n $ctx ]] && printf '  \[\e[38;5;8m\]%s\[\e[0m\]' "${ctx# }"
}

# ── Live T2 GPU env sync (tracks top-bar iGPU/dGPU toggle automatically) ─────
__sync_t2_gpu_env() {
    local f="$HOME/.config/environment.d/90-t2-gpu.conf"
    if [[ -r "$f" ]]; then
        set -a
        # shellcheck disable=SC1090
        source "$f"
        set +a
    elif [[ -n "${DRI_PRIME:-}" && "${DRI_PRIME:-}" == "pci-0000_03_00_0" ]]; then
        unset DRI_PRIME MESA_VK_DEVICE_SELECT VK_ICD_FILENAMES
    fi
}

# ── Prompt builder ────────────────────────────────────────────────────────────
__build_prompt() {
    local exit_code=$?
    __sync_t2_gpu_env
    local c_dim='\[\e[38;5;8m\]'
    local c_dir='\[\e[1;34m\]'
    local c_err='\[\e[1;31m\]'
    local c_yel='\[\e[0;33m\]'
    local c_rst='\[\e[0m\]'

    # Measure command duration if a command actually ran since last prompt
    local dur_str=''
    if [[ -n ${__cmd_start_ms:-} ]]; then
        local now_ms=$((10#${EPOCHREALTIME/./} / 1000))
        local elapsed=$((now_ms - __cmd_start_ms))
        dur_str=$(__format_duration "$elapsed")
        unset __cmd_start_ms
    fi

    # Dynamic terminal title
    local sp
    sp=$(__short_path)
    printf '\e]0;%s\a' "$sp"

    # Optional trailing badges
    local tail=''
    local njobs
    njobs=$(jobs -rp | wc -l)
    (( njobs > 0 )) && tail+="  ${c_yel}• ${njobs}${c_rst}"
    [[ -n $dur_str ]] && tail+="  ${c_dim}· ${dur_str}${c_rst}"
    (( exit_code != 0 )) && tail+="  ${c_err}× ${exit_code}${c_rst}"

    local git_seg ctx_seg arrow
    git_seg=$(__prompt_git)
    ctx_seg=$(__prompt_ctx)

    if (( exit_code != 0 )); then
        arrow='\[\e[1;31m\]›\[\e[0m\]'
    elif (( EUID == 0 )); then
        arrow='\[\e[1;33m\]#\[\e[0m\]'
    else
        arrow='\[\e[1;36m\]›\[\e[0m\]'
    fi

    PS1="\n${c_dim}╭─${c_rst} ${c_dir}${sp}${c_rst}${git_seg}${ctx_seg}${tail}\n${c_dim}╰─${c_rst}${arrow} "
}

PROMPT_COMMAND=__build_prompt

# ── Luma modern CLI + OKLCH wallpaper sync (cached shell init for <35ms boot) ─
__init_cache_dir="$HOME/.cache/dms"
mkdir -p "$__init_cache_dir"

__source_cached_init() {
    local name="$1" bin_path="$2" gen_cmd="$3"
    local cache="$__init_cache_dir/init-${name}.bash"
    if [[ ! -r "$cache" || "$bin_path" -nt "$cache" ]]; then
        eval "$gen_cmd" > "$cache.tmp" 2>/dev/null && mv -f "$cache.tmp" "$cache"
    fi
    # shellcheck disable=SC1090
    [[ -r "$cache" ]] && source "$cache"
}

[ -f "$__init_cache_dir/fzf-theme.sh" ] && source "$__init_cache_dir/fzf-theme.sh"
if command -v fd >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
fi
if __bin=$(command -v fzf 2>/dev/null); then
    if command -v bat >/dev/null 2>&1; then
        export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range :300 {} 2>/dev/null' --bind 'ctrl-/:change-preview-window(down|hidden|)'"
    fi
    if command -v eza >/dev/null 2>&1; then
        export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always --icons=auto --level=2 {} 2>/dev/null'"
    fi
    export FZF_CTRL_R_OPTS="--sort --exact"
    __source_cached_init "fzf" "$__bin" '"$__bin" --bash'
fi
if __bin=$(command -v zoxide 2>/dev/null); then
    __source_cached_init "zoxide" "$__bin" '"$__bin" init bash'
fi
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons=auto --group-directories-first'
    alias ll='eza -la --icons=auto --group-directories-first --git --time-style=relative'
    alias la='eza -a --icons=auto --group-directories-first'
    alias l='eza -l --icons=auto --group-directories-first --git'
    alias tree='eza --tree --icons=auto --level=2'
    alias lt='eza --tree --icons=auto --level=3 --git-ignore'
fi
if command -v bat >/dev/null 2>&1; then
    alias cat='bat --style=plain --paging=never'
    alias less='bat --paging=always'
fi
if command -v lazygit >/dev/null 2>&1; then
    alias lg='lazygit'
fi
if command -v yazi >/dev/null 2>&1; then
    alias fm='yazi'
    y() {
        local tmp cwd
        tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
        yazi "$@" --cwd-file="$tmp"
        if IFS= read -r -d '' cwd < "$tmp" && [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
            builtin cd -- "$cwd" || true
        fi
        rm -f -- "$tmp"
    }
fi
if command -v btop >/dev/null 2>&1; then
    alias top='btop'
fi

mkcd() {
    mkdir -p -- "$1" && builtin cd -- "$1"
}

if __bin=$(command -v starship 2>/dev/null); then
    PROMPT_COMMAND='__sync_t2_gpu_env'
    __source_cached_init "starship" "$__bin" '"$__bin" init bash --print-full-init'
fi
unset __bin __init_cache_dir
