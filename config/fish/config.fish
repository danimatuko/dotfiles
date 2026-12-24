fish_add_path "$HOME/.local/bin"

set -gx EDITOR nvim
set -gx VISUAL nvim

if status is-interactive
    bind \ee edit_command_buffer
    alias oc='opencode'
    if type -q starship
        starship init fish | source
    end
    # if not set -q ZELLIJ
    #     zellij -l welcome
    # end
end
