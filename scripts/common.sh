#!/bin/bash

curl -f https://zed.dev/install.sh | sh

# install rust
rustup toolchain install stable && source $HOME/.bashrc

# setup sysctl optimizations (pop os zram /proc/sys/vm settings and steam deck & pop os /proc/sys/vm/max-map-count value)
# source just so I can use the variables in the file for the next conditional
#source /etc/os-release

# PopOS has these settings so only run if the distro isn't PopOS
#if [ "$ID" != "pop" ]; then
  # zram setup which is just pop's converteed to systemd zram generator (https://github.com/pop-os/default-settings/blob/08748e69527547b16b32d58c171a9be2f2f8f640/etc/default/pop-zram)
  #sudo cp $HOME/dotfiles/etc/systemd/zram-generator.conf /etc/systemd/
  #sudo systemctl restart systemd-zram-setup@zram0.service
  #pop zram's 1% of total memory being free script via a system (refer to https://github.com/pop-os/default-settings/blob/08748e69527547b16b32d58c171a9be2f2f8f640/usr/bin/pop-zram-config#L62)
  # done this way since on immutable systems a /usr is locked so can't really put a systemwide systemd script there that you have the service file execute, so i guess the entire if statment goes into the service itself plus systemctl parameters can't be dynamic anyway so we doing it this way
  #sudo cp $HOME/dotfiles/etc/systemd/system/minfree.service /etc/systemd/system/
  #sudo systemctl enable --now minfree.service

  # since almost all the sysctl values i use are default in pop since that is my reference point for optimizations and security (due to how pop also uses ubuntu security values) don't include any of these on pop installs and any that would apply to pop should go in scripts/popos.sh
  #sudo cp $HOME/dotfiles/etc/sysctl.d/* /etc/sysctl.d/
  #sudo sysctl --system
#fi

# set up DeepFilterNet
sudo mkdir /usr/lib64/ladspa
wget https://github.com/Rikorose/DeepFilterNet/releases/download/v0.5.6/libdeep_filter_ladspa-0.5.6-x86_64-unknown-linux-gnu.so
sudo cp libdeep_filter_ladspa-0.5.6-x86_64-unknown-linux-gnu.so /usr/lib64/ladspa/libdeep_filter_ladspa.so
rm libdeep_filter_ladspa-0.5.6-x86_64-unknown-linux-gnu.so

# setup firefox and brave
sudo cp -r $HOME/dotfiles/etc/brave /etc/
#cp -r $HOME/dotfiles/files/home/.config/BraveSoftware /$HOME/.config/
sudo cp -r $HOME/dotfiles/etc/firefox /etc/
#cp $HOME/dotfiles/home/.mozilla/firefox/default-release/user.js $HOME/.mozilla/firefox/*.default-release

# setup git with credentials entered above
git config --global user.email "$GIT_EMAIL"
git config --global user.name "$GIT_USERNAME"

# install and set up ibm plex sans and mono fonts as default
source $HOME/dotfiles/scripts/setup_ibm_plex_fonts.sh
#source $HOME/dotfiles/cosmic_utilities/cosmic_cursor_setup/setup_cosmic_cursor.sh
# copy things from dotfiles .config to $HOME/.config
# cp $HOME/dotfiles/BackedUpFiles/.config/starship.toml $HOME/.config/

# move services
cp -r $HOME/dotfiles/home/.config/systemd $HOME/.config/systemd
cp -r $HOME/dotfiles/home/.local/bin $HOME/.local/
systemctl --user daemon-reload

# Move configs
cp -r $HOME/dotfiles/home/.config/environment.d/ $HOME/.config/
cp -r $HOME/dotfiles/home/.config/fontconfig $HOME/.config/
cp -r $HOME/dotfiles/home/.config/fish $HOME/.config/
cp -r $HOME/dotfiles/home/.config/cosmic $HOME/.config/
cp -r $HOME/dotfiles/home/.config/MangoHud $HOME/.config/
cp -r $HOME/dotfiles/home/.config/pipewire $HOME/.config/
cp -r $HOME/dotfiles/home/.local/share/easyeffects $HOME/.local/share/
mkdir -p $HOME/.var/app/dev.edfloreshz.CosmicTweaks/data/dev.edfloreshz.CosmicTweaks/layouts/
cp -r $HOME/dotfiles/home/.var/app/dev.edfloreshz.CosmicTweaks/data/dev.edfloreshz.CosmicTweaks/layouts/ $HOME/.var/app/dev.edfloreshz.CosmicTweaks/data/dev.edfloreshz.CosmicTweaks/

#echo 'export COSMIC_DATA_CONTROL_ENABLED=1' | sudo tee /etc/profile.d/data_control_cosmic.sh > /dev/null

# add user to required groups
# remove whenever i stop getting razer mice
sudo gpasswd -a $USER plugdev

# set up services
# pop has sys76 scheduler and the gaming distros have ananicy so probably not needed here
#sudo systemctl enable --now ananicy-cpp

if command -v protonplus &> /dev/null || flatpak list --app | grep -iq "ProtonPlus"; then
  systemctl --user enable --now proton_plus_update.timer
fi

# add wifi stable ssid mac addr randomization and disable wifi powersave
sudo cp $HOME/dotfiles/etc/NetworkManager/conf.d/* /etc/NetworkManager/conf.d/
sudo systemctl restart NetworkManager

# change default shell to fish
#while true; do
#  sudo chsh -s $(which fish) $(whoami)
#  if [ $? -eq 0 ]; then
#    echo "Default shell changed to fish"
#    break
#  else
#    echo "Failed to change default shell. Please try again."
#  fi
#done
sudo chsh -s $(which fish) $(whoami) && echo "Shell changed successfully!"

echo "Setup script has finished running"
echo "Restart your computer now for changes to take effect"
