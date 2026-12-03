function backup --argument-names filename --description 'Copy a file or directory to NAME.bak'
    if test -z "$filename"
        echo "usage: backup <file>" >&2
        return 1
    end
    set -l target (string replace -r '/+$' '' -- $filename)
    command cp -ri -- $target $target.bak
end
