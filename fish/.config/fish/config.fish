alias firefox 'firefox --new-tab'
set -x BROWSER 'firefox'
set -x FILES 'yazi'
set -x EDITOR 'kak'
set -x SEARCH 'ddgr'

set -x XDG_CONFIG_HOME "$HOME/.config/"
set -x XDG_CACHE_HOME "$HOME/.cache/"
	set -x GRIPHOME "$XDG_CACHE_HOME/grip/"
set -x XDG_DATA_HOME "$HOME/.local/share/"
	set -x PASSWORD_STORE_DIR "$XDG_DATA_HOME/pass/"
	set -x CARGO_HOME "$XDG_DATA_HOME/cargo/"
	set -x GNUPGHOME "$XDG_DATA_HOME/gnupg/"
		mkdir -p $GNUPGHOME
set -x XDG_STATE_HOME "$HOME/.local/state"
	set -x LESSHISTFILE ""

set -x GTK_THEME 'Adwaita:dark'
set -x XCURSOR_THEME 'Adwaita'
set -x QT_QPA_PLATFORM 'xcb'

set -x GPG_TTY (tty)


if status is-login
	gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
	gsettings set org.gnome.desktop.interface cursor-theme 'Adwaita'
	set -x XDG_CURRENT_DESKTOP 'sway'
	sleep 1 && sway

	#eval (ssh-agent -c)
	#ssh-add ~/.local/share/pass/**/ssh
end

if status is-interactive
	alias l 'ls -1AhFLX --group-directories-first'
	abbr -a mkdir 'mkdir -p'
	abbr -a q 'bg; disown; exit'
	abbr -a o 'open'
	abbr -a e "$EDITOR"
	abbr -a s --set-cursor "$SEARCH" # set $SEARCH to "$BROWSER 'https://lite.duckduckgo.com/lite?q=%'" if you don't have a search program
	alias work "swaymsg 'output * bg #1c1b22 solid_color'"

	alias ssh 'ssh -F ~/.local/share/pass/ssh'
 	abbr -a svln --set-cursor "doas ln -s /etc/sv/% /var/service/"
	abbr -a xr 'doas xbps-remove -Rf'
	abbr -a giet 'git clone'
	abbr -a pcp --set-cursor 'pass % -c'
	abbr -a ~radio "mpv 'https://azuracast.tilderadio.org/radio/8000/320k.ogg'"
	alias relog 'pkill -u (whoami)'
	alias hibernate 'echo disk | doas tee /sys/power/state'

	function cwd -d "Change the directory that new shells will begin in"
		cd $argv
		set -U CUSTOM_WD $argv
	end

	function waf
		curl -s "https://api.wolframalpha.com/v1/simple?appid=$WAAPPID&foreground=black&background=white&i="(string escape --style=url "$argv") | img2sixel
	end
	function wa -d "Get an immediate answer from WolframAlpha, given \$WAAPPID"
		# https://github.com/dmi3/bin/blob/master/wa
		set answer (curl -s "https://api.wolframalpha.com/v1/result?appid=$WAAPPID&i="(string escape --style=url "$argv"))
		if test "$answer" = '"No short answer available"'
			waf "$argv"
		else
			echo $answer
		end
	end

	function ytv -w 'yt-dlp' -d "Play a video from the command line using mpv"
		yt-dlp -N 4 --default-search="ytsearch" --no-simulate -O pre_process:"playing %(id)s" -o - -- "$argv" | mpv --really-quiet --speed=2 - & bg $last_pid &> /dev/null
	end
	alias ytvc 'ytv (wl-paste)'
	function ytm -w 'yt-dlp' -d "Play a song from the command line using mpv"
		yt-dlp --prefer-free-formats --default-search="ytsearch" "$argv" --no-simulate -O "$(tput dim)playing %(id)s$(tput sgr0) %(title)s" -xo - | mpv --really-quiet -
	end
	function yts -w 'yt-dlp' -d "Search the first fifteen YouTube videos for query"
		yt-dlp -O "$(tput dim)%(id)s %(upload_date)s$(tput sgr0) %(channel)s - %(title)s" ytsearch15:"$argv"
	end

	# Dotfile removal
	alias wget 'wget --hsts-file="/tmp/wget-history"'
	rm -fr ~/.pki ~/.gnome2 ~/.links ~/.surf ~/.grip

	if test -d $CUSTOM_WD
		cd $CUSTOM_WD
	else
		set -e CUSTOM_WD
	end
end
