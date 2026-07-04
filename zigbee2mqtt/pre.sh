#!/usr/bin/env /bin/zsh

[ ! -f config/devices.yaml ] &&
	cp config/devices.sample.yaml config/devices.yaml ||
	true

if test -f /etc/os-release; then
	if [[ "$(cat /etc/os-release)" =~ "debian" ]]; then
		command -v socat &>/dev/null || sudo apt install --yes socat
		command -v minicom &>/dev/null || sudo apt install --yes minicom
	elif [[ "$(cat /etc/os-release)" =~ "alpine" ]]; then
		command -v socat &>/dev/null || sudo apk add --yes socat
		command -v minicom &>/dev/null || sudo apk add --yes minicom
	else
		exit 1
	fi
fi

# (sudo socat -dd PTY,link=/dev/ttyUSB0,rawer PTY,link=/tmp/tty_test_usb0,rawer) &
(sudo socat -dd PTY,link=/dev/ttyACM0,rawer PTY,link=/tmp/tty_test_acm0,rawer) &

# sudo minicom -D /tmp/tty_test_usb0 # can test with
# sudo minicom -D /tmp/tty_test_acm0 # can test with
