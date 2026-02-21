#!/usr/bin/env bash

# ================================
# Rofi Power Menu (Clean Rewrite)
# ================================

# Theme
theme="$HOME/.config/rofi/type-7/simple.rasi"

# Info
host="$(hostname)"
uptime="$(uptime -p | sed 's/up //')"
lastlogin="$(last $USER | head -n1 | tr -s ' ' | cut -d' ' -f5-7)"

# Menu entries
lock="  Lock"
suspend="  Suspend"
logout="󰗽  Logout"
reboot="󰝳  Reboot"
shutdown="  Shutdown"

yes="  Yes"
no="  No"

# ================================
# Rofi helpers
# ================================

rofi_menu() {
	rofi -dmenu \
		-p " $USER@$host" \
		-mesg " Last Login: $lastlogin |  Uptime: $uptime" \
		-theme "$theme"
}

confirm_menu() {
	echo -e "$yes\n$no" | rofi -dmenu \
		-p "Confirmation" \
		-mesg "Are you sure?" \
		-theme "$theme"
}

# ================================
# Actions
# ================================

do_lock() {
	if command -v betterlockscreen >/dev/null; then
		betterlockscreen -l
	elif command -v swaylock >/dev/null; then
		swaylock
	elif command -v i3lock >/dev/null; then
		i3lock
	fi
}

do_suspend() {
	mpc -q pause 2>/dev/null
	amixer set Master mute 2>/dev/null
	systemctl suspend
}

do_logout() {
	case "$DESKTOP_SESSION" in
		openbox) openbox --exit ;;
		bspwm)   bspc quit ;;
		i3)      i3-msg exit ;;
		plasma)  qdbus org.kde.ksmserver /KSMServer logout 0 0 0 ;;
		hyprland) hyprctl dispatch exit ;;
	esac
}

# ================================
# Main menu
# ================================

choice="$(echo -e "$suspend\n$reboot\n$shutdown\n$logout" | rofi_menu)"
[[ -z "$choice" ]] && exit 0

# Lock does NOT need confirmation
if [[ "$choice" == "$lock" ]]; then
	do_lock
	exit 0
fi

# Confirm destructive actions
confirm="$(confirm_menu)"
[[ "$confirm" != "$yes" ]] && exit 0

case "$choice" in
	"$suspend")  do_suspend ;;
	"$reboot")   systemctl reboot ;;
	"$shutdown") systemctl poweroff ;;
	"$logout")   do_logout ;;
esac
