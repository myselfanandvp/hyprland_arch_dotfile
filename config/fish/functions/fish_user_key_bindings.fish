function fish_user_key_bindings
    for mode in default insert
        bind -M $mode ! __history_previous_command
        bind -M $mode '$' __history_previous_command_arguments
    end
    # In vi mode, "default" is normal mode: restore it
    if test "$fish_key_bindings" = fish_vi_key_bindings
        bind -M default --erase ! '$'
    end
end
