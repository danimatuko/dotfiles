fish_add_path "$HOME/.local/bin"

set -gx EDITOR nvim
set -gx VISUAL nvim
set -Ux ANYTYPE_API_URL http://127.0.0.1:31009

if status is-interactive
    bind \ee edit_command_buffer
    alias oc='opencode'
    starship init fish | source
    # if not set -q ZELLIJ
    #     zellij -l welcome
    # end
end
