{ config, pkgs, ...}:
let
    mountOpts = [
        "ro"
        "x-gvfs-hide"
        "resolve-symlinks"
    ];
in
{
    qt = {
        enable = true;
        platformTheme = "qt5ct";
    };

    system.fsPackages = [ pkgs.bindfs ];

    # Fonts
    fileSystems."/usr/share/fonts" = {
        device = "/run/current-system/sw/share/X11/fonts";
        fsType = "fuse.bindfs";
        options = mountOpts;
    };

    # Icons
    fileSystems."/usr/share/icons" = {
        device = "/run/current-system/sw/share/icons";
        fsType = "fuse.bindfs";
        options = mountOpts;
    };

    # Themes
    fileSystems."/usr/share/themes" = {
        device = "/run/current-system/sw/share/themes";
        fsType = "fuse.bindfs";
        options = mountOpts;
    };
}
