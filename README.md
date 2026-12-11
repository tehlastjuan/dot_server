# dot_server

Config files to get you up and running fast on a new FreeBSD or Linux
environment.

Tweak them to fit your purpose, any feedback is welcome.

### Usage

```bash
# set user permissions
$ umask 077

# clone repository
$ git clone 'https://github.com/tehlastjuan/dot_server.git --branch=main ~/.config'

# run .dotfiles script
$ bash ~/.config/install.sh

# source .dotfiles
$ . .bashrc

# run fetch utilities script (fzf, lf, zoxide, bat)
$ bash ~/.config/install_utils.sh

# OPTIONAL run debian update script
$ sudo -E ~/.config/install_debian.sh -h
```

### Files

```bash
## heavy configs:

# one-file config
./vim/vimrc

# bash shell files
./bash/bashrc
./bash/bash_logout
./bash/profile

# completion: git, go and a complete_alias ripoff
./bash/completion.d/complete_alias
./bash/completion.d/git-completion.sh
./bash/completion.d/git-prompt.sh
./bash/completion.d/go-bash-completion.sh

# shell utils - colors, readline, fzf env
./bash/dircolors
./bash/fzfrc
./bash/inputrc

## light/medium configs:
./lf/clean
./lf/icons
./lf/lfrc
./lf/preview

## minimal configs:
./bat/config
./btop/btop.conf
./wget/wgetrc

## scripts:
./install.sh
./install_debian.sh
./install_utils.sh

## stuff:
./LICENSE
./README.md
```

#### `install.sh`

Sets up symlinks to shell files at `$HOME` directory, backups any old files.

```bash
$HOME/.config/bash/bashrc      -> $HOME/.bashrc
$HOME/.config/bash/bash_logout -> $HOME/.bash_logout
$HOME/.config/bash/profile     -> $HOME/.profile
$HOME/.config/vim/vimrc        -> $HOME/.vimrc
```

#### `install_utils.sh`

Fetches binaries for FreeBSD and Linux arm64 - amd64 platforms (when
available).  
Puts them in `~/.local/bin`.

`bat -------->`
[https://github.com/sharkdp/bat/releases](https://github.com/sharkdp/bat/releases)  
`fzf -------->`
[https://github.com/junegunn/fzf/releases](https://github.com/junegunn/fzf/releases)  
`lf --------->`
[https://github.com/gokcehan/lf/releases](https://github.com/gokcehan/lf/releases)  
`zoxide ----->`
[https://github.com/ajeetdsouza/zoxide/releases](https://github.com/ajeetdsouza/zoxide/releases)

#### `install_debian.sh`

```bash
# usage
$ bash install_debian.sh -h
usage: install_debian.sh [OPTS]
options:
  -i, install
    options:
      core
      docker
      resolved
      timesync
      unattended
  -s, setup
    options:
      ssh
      nftables
      fail2ban
      kernel-hardening
  -u, update
    options:
      locale
      timezone
      system
```

**NOTE:** needs to be run as root.

Forever WIP  
Updates Debian sources (could be adapted to other distros).

```bash
# core packages:
declare -a CORE_PKG=(
  ca-certificates
  curl
  wget
  gnupg
  lsb-release
  sudo
  git
  vim
  jq
  lsof
  zip
  unzip
  ssh
  openssh-client
  openssh-server
  xdg-user-dirs
  btop
  tree
)

# utils packages
declare -a UTILS_PKG=(
  apt-listchanges
  coreutils
  xz-utils
  file
  gawk
  perl
  netcat-traditional
  nethogs
  nmap
  ncdu
  rsync
  logrotate
  rsyslog
  skopeo
  sqlite3
)
```

Hardening: `sysctl` kernel flags, `sshd` config, nftables, fail2ban

```bash
# check out the actual script.
```

Removes old packages and installs the `docker` package suite.

```bash
declare -a DOCKER_PKG_REMOVE=(
  docker
  docker-engine
  docker.io
  docker-ce
  docker-ce-cli
  containerd
  containerd.io
  docker-buildx-plugin
  docker-compose-plugin
  docker-compose
  docker-doc
  podman-docker
  runc
)

declare -a DOCKER_PKG=(
  docker-ce
  docker-ce-cli
  containerd.io
  docker-buildx-plugin
  docker-compose-plugin
)
```

---

#### A note on safety

_IMPORTANT!_  
Read through **any** script downloaded from the internet before running them.  
If you don't understand what they are doing, better to not run them.

---

#### Big thanks to

[Rafi](https://github.com/rafi/.config.git) -
[MariaSolOs](https://github.com/MariaSolOs/dotfiles.git)

for their inspiration and knowledge.

