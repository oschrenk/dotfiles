function splashctl --description 'Start, stop or free the splash model server on the MaxBook'
    set -l label org.nix-community.home.splash
    switch "$argv[1]"
        case release
            curl -fsS -X POST https://olivers-maxbook.tail1b5360.ts.net/v1/memory/release
        case up down
            if test (hostname -s) != Olivers-MaxBook
                ssh olivers-maxbook splashctl $argv[1]
                return
            end
            if test $argv[1] = up
                launchctl bootstrap gui/(id -u) ~/Library/LaunchAgents/$label.plist
            else
                launchctl bootout gui/(id -u)/$label
            end
        case '*'
            echo 'usage: splashctl up|down|release' >&2
            return 1
    end
end
