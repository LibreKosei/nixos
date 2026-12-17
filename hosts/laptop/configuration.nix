{ pkgs, config, inputs, ...}:
let 
    pkg-groups = import ./pkgs-profile.nix { inherit pkgs inputs; };
in
{
    # Custom Module 
    modules = {
        services = {
            minecraft.enable = true;
        };
    };

    # Built-in Module
    system.stateVersion = "24.11";

    imports = [ 
        ./hardware-configuration.nix 
        ./programs.nix
        ./misc.nix
    ];

    boot = {
        loader = {
            systemd-boot.enable = true;
            efi.canTouchEfiVariables = true;
        };

        blacklistedKernelModules = [ "pcspkr" "snd_pscp" ];
        extraModprobeConfig = ''
            options snd_hda_intel beep_mode=0
        '';
        kernelParams = [ "usbcore.autosuspend=-1" ];
    };

    hardware = {
        opentabletdriver.enable = true;
        uinput.enable = true;
        bluetooth = {
            enable = true;
            powerOnBoot = true;
        };
        graphics = {
            enable = true;
            extraPackages = with pkgs; [
                intel-media-driver
                intel-compute-runtime
                intel-vaapi-driver 
                libva-vdpau-driver
                libvdpau-va-gl
            ];
        };
    };

    networking = {
        hostName = "nixos";
        networkmanager.enable = true;
        ### Tailscale VPN
        firewall = {
            enable = true;
            trustedInterfaces = [ "tailscale0" ];
            allowedUDPPorts = [ 41641 ];
            allowedTCPPorts = [ 22 ];
        };
    };

    services = {
        upower.enable = true;
        gnome = {
            gnome-keyring.enable = true;
            gnome-online-accounts.enable = true;
            evolution-data-server.enable = true;
        };

        flatpak = {
            enable = true;

            packages = [
                "ar.xjuan.Cambalache"
                {
                    appId = "dev.aperte.Todav";
                    bundle = inputs.todav-flatpak.outPath;
                    sha256 = inputs.todav-flatpak.narHash;
                }
                "com.github.tchx84.Flatseal"
                "re.sonny.Workbench"
            ];
        };

        libinput.enable = true;
        
        udisks2.enable = true;

        pipewire = {
            enable = true;
            audio.enable = true;
            pulse.enable = true;
            alsa = {
                enable = true;
                support32Bit = true;
            };
            wireplumber = {
                enable = true;
            };
        };

        logind = {
            settings.Login = {
                HandleLidSwitchDocked = "suspend";
                HandleLidSwitch = "ignore";
            };
        };

        acpid.enable = true;
        thermald.enable = true;

        tlp = {
            enable = true;
            pd.enable = true;
        };

        tailscale.enable = true;

        dbus.packages = [ pkgs.nautilus pkgs.gnome-keyring pkgs.gcr_4 ];

        syncthing = {
            enable = true;
            openDefaultPorts = true;
            user = "kosei";
            group = "users";
            dataDir = "/home/kosei";
            configDir = "/home/kosei/.config/syncthing";
        };
    };

    powerManagement = {
        enable = true;
        powertop.enable = true;
    };

    security = {
        rtkit.enable = true;
        polkit.enable = true;
        pam.services.login.enableGnomeKeyring = true;
    };

    users = {
        users = {
            kosei = {
                isNormalUser = true;
                extraGroups = [ "wheel" "networkmanager" ];
                shell = pkgs.zsh;
                packages = builtins.concatLists (with pkg-groups; [
                    bluetooth
                    audio
                    shell
                    browsers
                    desktop
                    email
                    qtPackages 
                    misc
                    network
                    workflow
                    icons
                    cursor
                    wayland
                    themes
                ]);
            };
        };
    };

    xdg.portal = {
        enable = true;
        extraPortals = with pkgs; [
            xdg-desktop-portal-gnome
        ];
        config.umbriel = {
            default = [ "umbriel" "gnome" "gtk" ];
            "org.freedesktop.impl.portal.FileChooser" = [ "gnome" ];
            "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
        };
    };

    nixpkgs.config.allowUnfree = true;

    environment = {
        systemPackages = builtins.concatLists (with pkg-groups; [
            shell
        ]);
        pathsToLink = [ 
            "/share/zsh"
            "/share/fzf-tab"
            "/share/zsh-suggestions"
            "/share/zsh-syntax-highlighting"
            "/share/fzf"
        ];
        sessionVariables = {
            NIXOS_OZONE_WL = "1";
            QT_QPA_PLATFORM = "wayland;xcb";
            QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
            MOZ_ENABLE_WAYLAND = "1";
            SDL_VIDEODRIVER = "wayland";
            CLUTTER_BACKEND = "wayland";
            XDG_SESSION_TYPE = "wayland";
            XDG_CURRENT_DESKTOP = "Hyprland";
            XDG_DATA_DIRS = let 
                schemas = pkgs.gsettings-desktop-schemas;
            in [ "/var/lib/flatpak/exports/share/" "${schemas}/share/gsettings-schemas/${schemas.name}" ];
            LIBVA_DRIVER_NAME = "iHD";
            GAME_NATIVE_GLFW = "1";
            XCURSOR_THEME = "Bibata-Modern-Amber";
            XCURSOR_SIZE = "24";
            GTK_USE_PORTAL = "1";
        };
        etc = {
            "xdg-desktop-portal/hyprland-portals.conf" = {
                text = ''
                [preferred]
                default=hyprland;gtk
                org.freedesktop.impl.portal.ScreenCast=hyprland
                org.freedesktop.impl.portal.Screenshot=hyprland
                org.freedesktop.impl.portal.RemoteDesktop=hyprland
                '';
            };
        };
    };

    nix = {
        settings = {
            experimental-features = [ "nix-command" "flakes" ];
            substituters = [ 
                "https://hyprland.cachix.org" 
                "https://nix-community.cachix.org"
                "https://umbriel.cachix.org"
                "https://noctalia.cachix.org"
                "https://freesmlauncher.cachix.org"
            ];
            trusted-substituters = [ "https://hyprland.cachix.org" ];
            trusted-public-keys = [ 
                "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" 
                "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
                "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
                "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
                "freesmlauncher.cachix.org-1:hX0BqSt13djXVbhagJ6toEEBA15xxZPWwKGpYksuiQ0="
            ];
            trusted-users = [ "root" "@wheel" ];
        };
    };

    # time 
    time.timeZone = "Asia/Kuala_Lumpur";

    # font
    fonts = {
        packages = with pkgs; [
            fira-code
            fira-code-symbols
            font-awesome
            noto-fonts-color-emoji
            noto-fonts-cjk-sans
            nerd-fonts.jetbrains-mono
            corefonts
            vista-fonts
            ibm-plex
        ];
        fontDir.enable = true;
        fontconfig = {
            defaultFonts.monospace = ["JetBrainsMono Nerd Font"];
        };
    }; 

    # locale
    i18n = {
        defaultLocale = "en_US.UTF-8";
        extraLocales = "all";
        inputMethod = {
            type = "fcitx5";
            enable = true;
            fcitx5.waylandFrontend = true;
            fcitx5.addons = with pkgs; [
                fcitx5-mozc
                fcitx5-gtk
                fcitx5-hangul
            ];
        };
    };
    systemd.user.services.gnome-keyring = {
        description = "GNOME Keyring";
        wantedBy = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        serviceConfig = {
            ExecStart = "/run/wrappers/bin/gnome-keyring-daemon --start --foreground --components=pkcs11,secrets,ssh";
            Restart = "on-abort";
        };
    };
}
