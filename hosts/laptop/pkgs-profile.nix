{ pkgs, inputs, ...}:
let 
    system = pkgs.stdenv.hostPlatform.system;
in
{
    bluetooth = with pkgs; [
        overskride
        bluez
    ];

    audio = with pkgs; [
        pavucontrol
        crosspipe
        alsa-utils
    ];

    shell = with pkgs; [
        zsh
        zsh-fzf-tab
        zsh-autosuggestions
        zsh-syntax-highlighting
        eza
        fzf
        zoxide
        starship
        brightnessctl
        killall
        htop
        libnotify
    ];

    workflow = with pkgs; [
        git
        lazygit
        dotbot
    ];

    browsers = with pkgs; [
        firefox
        ungoogled-chromium
        librewolf
    ];

    desktop = with pkgs; [
        gnome-control-center
        xournalpp
        obsidian
        signal-desktop
        (symlinkJoin {
          name = "libreoffice-themed";
          paths = [ libreoffice ];
          nativeBuildInputs = [ makeWrapper ];
          postBuild = ''
            for bin in $out/bin/*; do
              wrapProgram "$bin" \
                --set GTK_USE_PORTAL "1"
            done
          '';
        })
	      kitty
	      foot
        parabolic
        errands
        authenticator
        rnote
        typesetter
        keepassxc
        vesktop
        (pkgs.symlinkJoin {
            name = "tagger-wrapped";
            paths = [ pkgs.tagger ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = ''
                wrapProgram $out/bin/NickvisionTagger.GNOME \
                  --prefix XDG_DATA_DIRS : "${pkgs.gtk4}/share/gsettings-schemas/${pkgs.gtk4.name}" \
                  --prefix XDG_DATA_DIRS : "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
            '';
         })
        (prismlauncher.override {
            additionalPrograms = [ ffmpeg ];
            additionalLibs = [ glfw3-minecraft ];
            jdks = [
                jdk25 
                jdk21
                jdk17
            ];
         })
        inputs.freesmLauncher.packages.${system}.freesmlauncher
        inputs.icon-browser.packages.${system}.default
        nautilus
        gapless
        rufin
    ];

    email = with pkgs; [
        protonmail-bridge
        convey
        thunderbird
        inputs.hylki.packages.${system}.default
    ];

    qtPackages = with pkgs.kdePackages; [
        qt6ct
        dolphin
    ];

    misc = with pkgs; [
        matugen
        cachix
        powertop
        glib
        libsecret
        libinput
        gsettings-desktop-schemas
    ];

    network = with pkgs; [
        tailscale
        trayscale
    ];

    themes = with pkgs; [
        gnome-themes-extra
        adw-gtk3
        colloid-gtk-theme
        fluent-gtk-theme
        orchis-theme
    ];

    icons = with pkgs; [
        papirus-icon-theme
        adwaita-icon-theme
        fluent-icon-theme
        morewaita-icon-theme
        inputs.pebble-icon-theme.packages.${system}.all
    ];

    cursor = with pkgs; [
        bibata-cursors
    ];

    wayland = with pkgs; [
        wl-clipboard
        xwayland-satellite
    ];
}
