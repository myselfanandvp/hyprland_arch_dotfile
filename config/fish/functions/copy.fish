function copy --description 'cp that handles a single source directory'
    if test (count $argv) -eq 2; and test -d "$argv[1]"
        command cp -r -- (string replace -r '/+$' '' -- $argv[1]) $argv[2]
    else
        command cp $argv
    end
end
