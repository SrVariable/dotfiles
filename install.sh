#!/usr/bin/env bash
backup_dir="$HOME/Desktop/backup"
config_files=$(find . -maxdepth 1 -type d ! \( -name ".git" -o -name "." -o -name ".vim" -o -name "assets" \) -printf "%P ")
home_files=$(find . -maxdepth 1 \( -type f -o -type d \) \( -name "redshift.conf" -o -name ".vim*" -o -name ".profile" -o -name ".bashrc" -o -name ".bash_aliases" -o -name ".zshrc" -o -name ".zsh_aliases" \) -printf "%P ")

create_backup() {
	local i=0
	read -ra temp_config <<< "$config_files"
	read -ra temp_home <<< "$home_files"
	backup_config_files=()
	backup_home_files=()

	for file in "${temp_config[@]}"; do
		backup_config_files+=("$HOME/.config/$file")
	done
	for file in "${temp_home[@]}"; do
		backup_home_files+=("$HOME/$file")
	done
	while [[ -d $backup_dir/$i ]]; do
		((++i))
	done
	mkdir -p $backup_dir/$i/.config
	printf "Creating backup in %s...\n" "$backup_dir/$i"

	cp -r ${backup_config_files[@]} $backup_dir/$i/.config > /dev/null 2>&1
	cp -r ${backup_home_files[@]} $backup_dir/$i > /dev/null 2>&1
	printf "Created successfully!\n"
}

install_dotfiles() {
	printf "Installing dotfiles...\n"
	mkdir -p "$HOME/.config/"
	mkdir -p "$HOME/Pictures/Screenshots/"
	cp "$PWD/assets/bg-chopper.png" $HOME/Pictures
	cp -r $config_files "$HOME/.config"
	cp -r $home_files "$HOME"
	printf "Installed successfully!\n"
}

install_requirements() {
	printf "Updating packages and system...\n"
	(sudo apt update -y && sudo apt upgrade -y) &> /dev/null
	printf "Installing prerequisites...\n"
	sudo apt install -y curl dunst feh i3 i3blocks maim picom playerctl xclip xdotool rofi redshift caffeine fd-find ripgrep fzf unzip &> /dev/null

	# Install zoxide (https://github.com/ajeetdsouza/zoxide#installation)
	command -v zoxide &> /dev/null
	if [ $? -ne 0 ]; then
		printf "Installing Zoxide...\n"
		(curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh) &> /dev/null
	else
		printf "Zoxide is already installed, skipping...\n"
	fi

	local opt_dir="$HOME/opt"
	mkdir -p "$opt_dir"
	local local_bin="$HOME/.local/bin"
	mkdir -p "$local_bin"

	# Install Zen Browser
	command -v zen &> /dev/null
	if [ $? -ne 0 ]; then
		printf "Installing Zen...\n"
		cd "$opt_dir"
		wget -q https://github.com/zen-browser/desktop/releases/latest/download/zen.linux-x86_64.tar.xz
		tar -xvf zen.linux-x86_64.tar.xz > /dev/null
		rm zen.linux-x86_64.tar.xz
		cd - > /dev/null
		ln -sf "$opt_dir/zen/zen" "$local_bin"
	else
		printf "Zen is already installed, skipping...\n"
	fi

	# Install IosevkaTerm Nerd Font
	local font_dir="$HOME/.local/share/fonts/IosevkaTerm"
	ls "$font_dir" &> /dev/null
	if [ $? -ne 0 ]; then
		printf "Installing IosevkaTerm Nerd Font\n"
		mkdir -p "$font_dir"
		cd "$font_dir"
		wget -q https://github.com/ryanoasis/nerd-fonts/releases/latest/download/IosevkaTerm.zip

		# Extract only the important fonts
		unzip -o IosevkaTerm.zip \
			IosevkaTermNerdFontMono-Regular.ttf \
			IosevkaTermNerdFontMono-Bold.ttf \
			IosevkaTermNerdFontMono-Italic.ttf \
			IosevkaTermNerdFontMono-BoldItalic.ttf > /dev/null
		rm IosevkaTerm.zip
		fc-cache -f "$HOME/.local/share/fonts" > /dev/null
		cd - > /dev/null
	else
		printf "IosevkaTerm Nerd Font is already installed, skipping...\n"
	fi

	# Install Tmux (https://github.com/tmux/tmux/wiki/Installing)
	command -v tmux &> /dev/null
	if [ $? -ne 0 ]; then
		printf "Installing Tmux prerequisites...\n"
		sudo apt install -y libevent-dev ncurses-dev build-essential bison pkg-config &> /dev/null
		cd "$opt_dir"
		printf "Installing Tmux...\n"
		wget -q https://github.com/tmux/tmux/releases/latest/download/tmux-3.8.tar.gz
		tar -zxf tmux-*.tar.gz > /dev/null
		rm tmux-*.tar.gz
		cd tmux-*/
		./configure > /dev/null
		(make && sudo make install) &> /dev/null
		cd - > /dev/null
	else
		printf "Tmux is already installed, skipping..\n"
	fi

	# Install Alacritty (https://github.com/alacritty/alacritty/blob/master/INSTALL.md)
	command -v alacritty &> /dev/null
	if [ $? -ne 0 ]; then
		printf "Installing Alacritty prerequisites...\n"
		sudo apt install -y rustup &> /dev/null
		# Rust isn't quiet even when saying so
		rustup -q override set stable &> /dev/null
		rustup -q update stable &> /dev/null
		sudo apt install -y cmake g++ pkg-config libfontconfig1-dev libxcb-xfixes0-dev libxkbcommon-dev python3 &> /dev/null
		printf "Installing Alacritty...\n"
		git clone -q https://github.com/alacritty/alacritty.git "$opt_dir/alacritty"
		cd "$opt_dir/alacritty"
		cargo build -q --release --no-default-features --features=x11 > /dev/null
		ln -sf "$PWD/target/release/alacritty" "$local_bin/alacritty"
		cd - > /dev/null
	else
		printf "Alacritty is already installed, skipping..\n"
	fi

	# Install nvim (https://github.com/neovim/neovim/releases/latest)
	command -v nvim &> /dev/null
	if [ $? -ne 0 ]; then
		printf "Installing Nvim...\n"
		cd "$opt_dir"
		wget -q https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
		tar xzvf nvim-linux-x86_64.tar.gz > /dev/null
		rm -rf nvim-linux-x86_64.tar.gz
		ln -sf "$PWD/nvim-linux-x86_64/bin/nvim" "$local_bin/nvim"
		cd - > /dev/null
	else
		printf "Nvim is already installed, skipping..\n"
	fi
	
	printf "Installation finished\n"
}

restore_from_backup() {
	local i=0
	available_backups=()

	while [[ -d $backup_dir/$i ]]; do
		available_backups+=("$backup_dir/$i")
		printf "%d. %s\n" "$i" "${available_backups[i]}"
		((++i))
	done
	if [[ $i == 0 ]]; then
		printf "No backups found...\n"
		exit 1
	fi
	read -p "Select one backup: " option
	if [[ ! "$option" =~ ^[0-9]+$ ]] || [[ ! -d ${available_backups[$option]} ]]; then
		printf "Invalid backup.\n"
		exit 1
	fi
	printf "Restoring from %s...\n" "${available_backups[$option]}"
	cp -r ${available_backups[$option]}/. $HOME 
	printf "Restored successfully!\n"
}

formatted_message() {
	local option=$1
	local max_length_option=27
	local option_length=${#option}
	local spaces_to_fill_option=$((max_length_option - option_length))
	local formatted_option=$(printf "%s%*s" "$option" "$spaces_to_fill_option")

	printf "%s\n" "$formatted_option$2"
}

case $1 in
	"" | "-b" | "--backup")
		create_backup
		install_dotfiles
		install_requirements
		;;
	"-i" | "--install")
		install_dotfiles
		;;
	"-R" | "--requirements")
		install_requirements
		;;
	"-r" | "--restore")
		restore_from_backup
		;;
	"-h" | "--help")
		printf "Usage: %s [flag]\n" "$0"
		formatted_message "Flag" "Description"
		formatted_message "-b, --backup" "Install dotfiles with backup"
		formatted_message "-i, --install" "Install dotfiles without backup"
		formatted_message "-h, --help" "Show commands"
		formatted_message "-r, --restore" "Restore dotfiles from backup"
		formatted_message "-R, --requirements" "Install requirements"
		;;
	*)
		printf "Invalid flag. Try to use %s --help\n" "$0"
		exit 1
		;;
esac
