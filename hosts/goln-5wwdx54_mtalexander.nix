{ pkgs, misc, lib, config, ... }: {

  imports = [
    ../identities/ks.nix # set the default identities and secrets
    ../programs/ks-dev-tools.nix
    ../programs/kitty.nix
    ../programs/parallel_kitty.nix
    ../programs/flameshot.nix
    ../programs/distrobox.nix
    ../programs/vscode.nix
    ../programs/zed-editor.nix
    ../programs/github-copilot-cli.nix
    ../programs/herdr.nix
    ../programs/containers-common.nix # needs enabling of config to make it do anything
    #../programs/emacs.nix
    ../programs/obsidian.nix
  ];

  # declare it explicitly so we can access the config.custom.files section to set options as well.
  # Make this recursive so we can use ${config.home.username} in the home.homeDirectory, and ${config.home.homeDirectory} 
  # for constructing absolute paths to files.
  config = {
    # Host-specific username and home location
    home.username = "mtalexander";
    home.homeDirectory = "/home/${config.home.username}";

    # The host already runs an agent. Only load ~/.ssh keys into it.
    #custom.ssh-agent.auto-load-keys = true;

    # see below in the custom.git_keys for the git SSH key setup

    # the locations of the SSH private keys to use for decrypting age secrets.
    age.identityPaths = [
      "${config.home.homeDirectory}/.ssh/fleek_agecrypt"
    ];

    #####################################
    # NVIDIA GPU Support
    #####################################
    # If the system GPU is an NVIDIA GPU, the NVIDIA driver libraries have
    # to be installed in the Nix config as well that exactly match the version
    # installed on the host. This MUST be kept up to date manually.
    # See https://nix-community.github.io/home-manager/index.xhtml#sec-usage-gpu-non-nixos
    # 
    # The version of NVIDIA driver can quickly be checked by doing 'cat /proc/driver/nvidia/version'
    #
    # Run this to quickly calculate the sha256 to use below, and prepopulate the package in the nix-store:
    # NVIDIA_VER="550.163.01"; nix store prefetch-file https://download.nvidia.com/XFree86/Linux-x86_64/${NVIDIA_VER}/NVIDIA-Linux-x86_64-${NVIDIA_VER}.run
    #
    targets.genericLinux.gpu.nvidia = {
      enable = true;
      version = "620.73.04";
      sha256 = "sha256-tfLi1dqENbMlOTBAFbib9+si/grsjNaQW3puip+bjxs=";
    };
    
    #####################################
    # Extra host-unique non-configurable packages
    #####################################

    home.packages = [
      pkgs.rename

      pkgs.meld

      # For sharing mouse/keyboard between machines. Requires external manual configuration between the
      # individual machines running it.
      # The Deskflow flatpak doesn't work on Ubuntu 24.04 Wayland due to the libie being too old.
      # This nix install works when run with sudo though, i.e. 'sudo $(which deskflow)'.
      pkgs.deskflow
      
      # Include the RPM tools for working with RPM packages
      pkgs.rpm
      # Tools used frequently from the host
      pkgs.shellcheck
      pkgs.shellspec
      pkgs.uv
      
      # The gitlab CLI Tool
      # Not a Home Manager package yet, so we can't auto-configure with identities.
      pkgs.glab
    ];

    #####################################
    # Custom defined config settings
    #####################################
    custom = {
      kitty.editor = "zeditor";
      # the location of this cloned repo. Also set in env var FLEEK_CONFIG_DIR
      configdir = "${config.home.homeDirectory}/.local/share/fleek";

      # the identity/*.nix file uses these to set the global git signing.key (to the work value), and
      # populate the git-identity config keys.  Personal is optional but work is mandatory for identity/ks.nix.
      git_keys = {
        work = "${config.home.homeDirectory}/.ssh/gitlab_ed25519";
        personal = "${config.home.homeDirectory}/.ssh/github_personal_ed25519";
      };

      # Age key classes available on this host for chezmoi secret decryption from chezmoi/.chezmoisecrets/*/*.age
      chezmoi = {
        config.age_keys = {
          work = {
            secret_file = "${config.home.homeDirectory}/.age/fleek_chezmoi_work";
            # recipient set in identity file
          };
        };
        
        # the rest of the settings are in the identities files, we just have to set this and include pkgs.glab
        templates.glab.data.enable = true;
      };
      
      # This says to use shared-mime-info 2.4 from stable nixpkgs instead of the >=2.5 one from unstable nixpkgs.
      # The host and nix must either both be <2.5 or >=2.5. The 2.5 mime database from Freedesktop reversed some MIME type
      # definition dependencies and it causes circular dependency loops if you mix them. Qt is especially sensitive to this
      # and didn't get a fix for it until Qt 6.5. That makes Kubuntu 24.04 (which is Qt5) hang then crash the entire DE
      # constantly when this occurs. We're not on 24.04 anymore, but we still have things that use Qt<6.5.
      shared-mime-info.useStable = true;

      # skills under ~/.agents/skills/work, encrypted to fleek_chezmoi_work
      agents = {
        work = true;
        common = true;
      };
      
      github-copilot-cli = {
        # maximum number of concurrent chats.
        maxParallel = 8;
        # The Plannotator browser-based tool for reviewing Plans, and enable the /plannotator-review command for reviewing and commenting on changes.
        plannotator.enable = true;
      };

      herdr = {
        # Enable the custom herdr-bridge plugin for better support of remote sessions. Required by both client and server side.
        # Includes a shell alias for 'herdr' to use a client wrapper that detects remote sessions and uses the plugin for
        # coordinating opening Plannotator and GUI editor sessions on the viewing machine instead of the server.
        bridge.enable = true;

        plannotator = {
          # Enable the Plannotator plugin that uses the in-browser plugin for annotation of anything.
          enable = true;
        };
      };

      # have to enable podman and skopeo here since our definition has to inject a distribution policy
      # to make them work. 
      containers-common.config = {
        podman = true;
        skopeo = true;
        dist_config = {
          seccomp = true;
          cgroup_manager = "systemd";
        };
        user_config = {
          policy = true;
          storage_driver = "overlay";
        };
      };

      atuin.ai = true;
      
      # Zed editor feature toggles
      zed = {
        gitlab_mcp = {
            enable = true;
            # url is set by the identities/*.nix file and inherited here
        };
        copilot = true;
      };

      distrobox = {
        hooks = {
          enable = true;
          host_certs = true;
          docker_sock = true;
        };
        config.engine = "docker";
      };

      # uncomment if emacs.nix is uncommented
      # emacs.sssd_workaround = true;
    };

    #####################################
    # One-off Program Settings
    #####################################
  };
}

# vim: ts=2:sw=2:expandtab
