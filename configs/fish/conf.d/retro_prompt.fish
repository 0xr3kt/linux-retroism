# Linux Retroism: plain bash-style prompt and quiet colours.
# Only active in terminals started with RETRO_TERM set (the rice's kitty.conf does that).
if status is-interactive; and set -q RETRO_TERM
    function fish_prompt
        printf '[%s@%s %s]$ ' $USER (prompt_hostname) (prompt_pwd --dir-length=0 | path basename | string replace -r '^$' '/' | string replace -r "^"(path basename $HOME)'$' '~')
    end
    function fish_right_prompt; end
    function fish_mode_prompt; end

    # three-colour look: everything in the text colour, hints in the accent
    for v in command param quote end operator escape redirection cwd user host error comment
        set -g fish_color_$v normal
    end
    set -g fish_color_autosuggestion brblack
    set -g fish_color_search_match --reverse
    set -g fish_color_selection --reverse
    set -g fish_pager_color_prefix normal --underline
    set -g fish_pager_color_description brblack
    set -g fish_pager_color_progress --reverse
end
