{ config, pkgs, lib, ... }:

##############################################################################
## ESCRITORIO (Wayland: Hyprland + Niri, audio, batería, GUI apps).
## Se importa solo en máquinas con pantalla (p.ej. el portátil hades).
##############################################################################
let
  # Mismo cursor en el login y en la sesión (hyprland.lua pide este tema).
  cursorTheme = "Bibata-Modern-Ice";
  cursorSize = 24;

  # El admin, declarado en common.nix. Aquí solo se le añaden los grupos de
  # escritorio y sus directorios. Para otra gente en la misma máquina:
  # lib/mkUser.nix, que no toca nada de esto.
  usuario = "wizord";

  # Límite semanal (horas, semana de lunes a domingo) por proyecto de Watson.
  # Lo usan watson-recordatorio y watson-limite, más abajo.
  watsonLimites = {
    sail = 20;
  };

  # Los límites como array asociativo de bash: [sail]=20 …
  watsonLimitesSh = ''
    declare -A limites=(${lib.concatStringsSep " "
      (lib.mapAttrsToList (p: h: "[${lib.escapeShellArg p}]=${toString h}") watsonLimites)})
  '';
in
{
  ##########################################################################
  ## Directorios de usuario que los dotfiles dan por hechos
  ## (hyprshot guarda capturas ahí; selector-wallpaper lee de ~/Images).
  ## Mismo patrón que media.nix con ~/multimedia.
  ##########################################################################
  systemd.tmpfiles.rules = [
    "d /home/${usuario}/Images             0755 ${usuario} users -"
    "d /home/${usuario}/Images/Screenshots 0755 ${usuario} users -"
  ];

  ##########################################################################
  ## Fondos de pantalla en /etc/wallpapers
  ## hyprlock no pasa por shell, así que no puede expandir ~ y tenía la ruta
  ## /home/wizord escrita a mano (muerta para cualquier otro usuario). Desde
  ## una ruta del sistema valen para todos los usuarios del equipo, y también
  ## para quien no tenga el repo clonado en su home.
  ## Se leen del directorio: al añadir un jpg a assets/ aparece solo.
  ##########################################################################
  environment.etc = lib.mapAttrs'
    (nombre: _: lib.nameValuePair "wallpapers/${nombre}" {
      source = ../assets + "/${nombre}";
    })
    (lib.filterAttrs (_: tipo: tipo == "regular") (builtins.readDir ../assets));

  ##########################################################################
  ## Boot (cosas gráficas de arranque)
  ##########################################################################
  # Evita un /dev/dri/card0 fantasma de simpledrm (arregla gpu-screen-recorder)
  boot.blacklistedKernelModules = [ "simpledrm" ];

  # Plymouth (splash screen de arranque/apagado)
  boot.plymouth = {
    enable = true;
    theme = "bgrt";  # Tema minimalista con logo del fabricante
  };

  ##########################################################################
  ## Hardware
  ##########################################################################
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  ##########################################################################
  ## Power Management (Batería)
  ##########################################################################
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";

      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 0;

      START_CHARGE_THRESH_BAT0 = 75;  # Empieza a cargar al 75%
      STOP_CHARGE_THRESH_BAT0 = 80;   # Para de cargar al 80% (alarga vida batería)
    };
  };

  ##########################################################################
  ## Desktop base services
  ##########################################################################
  services = {
    dbus.enable = true;
    seatd.enable = true;

    gvfs.enable = true;      # Thunar / automount
    udisks2.enable = true;
    devmon.enable = true;
  };

  ##########################################################################
  ## Audio (PipeWire)
  ##########################################################################
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  ##########################################################################
  ## Display / Wayland
  ##########################################################################
  services.xserver.enable = true;  # Necesario para xkb layout y carga de drivers de vídeo
  services.xserver.xkb.layout = "es";

  # Soporte gráfico (Vulkan + 32-bit para Steam/Wine, válido en Intel/AMD/NVIDIA)
  # La base hardware.graphics.enable la ponen también los módulos de GPU.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      vulkan-loader
      vulkan-tools
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      vulkan-loader
    ];
  };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "pixie";

    # Sin CursorTheme el greeter se queda sin cursor visible, y el selector de
    # sesión del tema pixie es un MouseArea (no recibe foco de teclado), así que
    # sin ratón no hay forma de cambiar de sesión.
    settings.Theme = {
      CursorTheme = cursorTheme;
      CursorSize = toString cursorSize;
    };

    # kwin en lugar del weston por defecto: con weston el greeter no pintaba
    # cursor (ni con [shell] cursor-theme ni con XCURSOR_*), y el tema pixie
    # tiene el selector de sesión como MouseArea, así que sin cursor no se
    # puede elegir sesión ni usuario.
    wayland.compositor = "kwin";

    extraPackages = with pkgs; [
      kdePackages.qt5compat
      kdePackages.qtdeclarative
      kdePackages.qtsvg
    ];
  };

  # El greeter es una app Qt y carga el cursor vía XCURSOR_*; el servicio no
  # hereda esas variables de la sesión de usuario, hay que dárselas aquí.
  systemd.services.display-manager.environment = {
    XCURSOR_THEME = cursorTheme;
    XCURSOR_SIZE = toString cursorSize;
    XCURSOR_PATH = "/run/current-system/sw/share/icons";
  };

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  # Sesión fijada a propósito. Desde Hyprland 0.55 (NixOS 26.05) el paquete trae
  # DOS ficheros de sesión: hyprland.desktop y hyprland-uwsm.desktop. El segundo
  # ordena antes alfabéticamente ('-' < '.') y SDDM lo elegía, pero sin
  # `programs.uwsm.enable` sus unidades systemd de usuario no existen
  # (wayland-session-bindpid@.service) → la sesión muere y no hay escritorio.
  services.displayManager.defaultSession = "hyprland";

  programs.niri.enable = true;

  ##########################################################################
  ## Polkit (Autenticación gráfica)
  ##########################################################################
  security.polkit.enable = true;
  security.pam.services.sddm.enableGnomeKeyring = true;
  services.gnome.gnome-keyring.enable = true;
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  ##########################################################################
  ## Recordatorio de Watson (cada hora, notificación vía swaync)
  ## Si hay algo en marcha dice qué y cuánto llevas; si no, avisa de que no
  ## estás midiendo. De 7:00 a 00:00 (incluidas) para no dar la lata de madrugada.
  ## Probar a mano: systemctl --user start watson-recordatorio
  ##
  ## Límite semanal (watsonLimites, arriba): si el proyecto en marcha tiene
  ## límite, el recordatorio añade "semana 12h/20h". Y watson-limite mira cada
  ## 5 min (a cualquier hora): al pasar el límite salta un aviso VISIBLE la 1ª
  ## vez de la semana; a partir de ahí se re-emite SILENCIOSO (timeout 1ms, sin
  ## toast) con el mismo ID → SIGUE en el panel (Super+N) y, si lo borras,
  ## REAPARECE sin volver a saltar. Recorre TODOS los proyectos de la lista.
  ## Probar a mano: systemctl --user start watson-limite
  ##   (el ID vive en ~/.local/state/watson-limite/<proyecto>-<semana>.id;
  ##    bórralo para que vuelva a saltar VISIBLE esta semana)
  ##
  ## A propósito para TODOS los usuarios (systemd.user, sin ConditionUser):
  ## la cuenta de trabajo david también mide con su propio Watson.
  ## Sin Wants=graphical-session.target: con Hyprland sin uwsm ese target no
  ## se activa. Si swaync aún no está, el aviso se reintenta en la siguiente
  ## pasada.
  ##########################################################################
  systemd.user.services.watson-recordatorio = {
    description = "Recordatorio horario de Watson";
    after = [ "graphical-session.target" ];
    serviceConfig.Type = "oneshot";
    script = ''
      ${watsonLimitesSh}
      if ${pkgs.watson}/bin/watson status -p | grep -q "No project started"; then
        ${pkgs.libnotify}/bin/notify-send -a Watson "⏱ Watson" "No estás midiendo nada"
      else
        proyecto=$(${pkgs.watson}/bin/watson status -p)
        tags=$(${pkgs.watson}/bin/watson status -t)
        tiempo=$(${pkgs.watson}/bin/watson status -e)
        semana=""
        if [[ -n "''${limites[$proyecto]:-}" ]]; then
          segundos=$(${pkgs.watson}/bin/watson report -w -c -p "$proyecto" -j | ${pkgs.jq}/bin/jq '.time | floor')
          semana=" · semana $(( segundos / 3600 ))h/''${limites[$proyecto]}h"
        fi
        ${pkgs.libnotify}/bin/notify-send -a Watson "⏱ Watson" "$proyecto $tags — $tiempo$semana"
      fi
    '';
  };
  systemd.user.timers.watson-recordatorio = {
    wantedBy = [ "timers.target" ];
    # 07..23 no llega a medianoche: las 00:00 van aparte.
    timerConfig.OnCalendar = [ "*-*-* 07..23:00:00" "*-*-* 00:00:00" ];
  };

  systemd.user.services.watson-limite = {
    description = "Aviso de límite semanal de Watson";
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "oneshot";
      StateDirectory = "watson-limite";   # ~/.local/state/watson-limite
    };
    script = ''
      ${watsonLimitesSh}
      semana=$(date +%G-W%V)

      # Recorre TODOS los proyectos con límite (no solo el que está en marcha),
      # así cada uno que se pase tiene su propio aviso independiente en el panel.
      for proyecto in "''${!limites[@]}"; do
        limite=''${limites[$proyecto]}
        segundos=$(${pkgs.watson}/bin/watson report -w -c -p "$proyecto" -j | ${pkgs.jq}/bin/jq '.time | floor')
        [[ $segundos -ge $(( limite * 3600 )) ]] || continue

        # 1ª vez de la semana (no hay idfile): toast VISIBLE. Siguientes: se
        # re-emite SILENCIOSO (-t 1 => sin toast) con el MISMO ID → sigue en el
        # panel (Super+N) y REAPARECE si lo borras, pero sin volver a saltar.
        idfile="$STATE_DIRECTORY/$proyecto-$semana.id"
        horas=$(( segundos / 3600 )); mins=$(( (segundos % 3600) / 60 ))
        cuerpo="$proyecto: ''${horas}h ''${mins}m de ''${limite}h esta semana"
        #
        # Si swaync no está (arranque, reinicio de swaync…) notify-send falla:
        # se salta el proyecto SIN tocar el idfile y se reintenta en 5 min. Así
        # nunca queda un ID vacío que impida el primer aviso visible.
        if [ -s "$idfile" ]; then
          rid=$(cat "$idfile")
          nuevo=$(${pkgs.libnotify}/bin/notify-send -p -r "$rid" -t 1 -u low \
            -a Watson "⏱ Límite semanal" "$cuerpo") || continue
        else
          nuevo=$(${pkgs.libnotify}/bin/notify-send -p -u normal \
            -a Watson "⏱ Límite semanal" "$cuerpo") || continue
        fi
        if [[ -n "$nuevo" ]]; then echo "$nuevo" > "$idfile"; fi
      done
    '';
  };
  systemd.user.timers.watson-limite = {
    wantedBy = [ "timers.target" ];
    timerConfig.OnCalendar = "*:0/5";
  };

  ##########################################################################
  ## XDG Portals (Wayland friendly)
  ##########################################################################
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-hyprland
    ];
    config.common.default = [
      "hyprland"
      "gtk"
    ];
  };

  ##########################################################################
  ## Environment variables (Wayland sanity)
  ##########################################################################
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    OZONE_PLATFORM = "wayland";
    QT_QPA_PLATFORM = "wayland;xcb";
    CLUTTER_BACKEND = "wayland";
    MOZ_ENABLE_WAYLAND = "1";
  };

  ##########################################################################
  ## Users (grupos extra de escritorio; se suman a los de common.nix)
  ##########################################################################
  users.users.${usuario}.extraGroups = [
    "input"
    "video"
    "seat"
  ];

  ##########################################################################
  ## GTK/Qt Theme (Catppuccin Mocha)
  ##########################################################################
  environment.variables = {
    GTK_THEME = "catppuccin-mocha-blue-standard+default";
  };

  qt = {
    enable = true;
    platformTheme = "gnome";
    style = "adwaita-dark";
  };

  ##########################################################################
  ## Udev
  ##########################################################################
  services.udev.packages = [ pkgs.calibre ];

  ##########################################################################
  ## Steam
  ##########################################################################
  programs.steam.enable = true;

  ##########################################################################
  ## Rust (auto-fix rustup si está roto)
  ##########################################################################
  # runuser del store (no /run/wrappers/bin/su) para que al cambiar de versión
  # no se mezcle el su viejo con los módulos PAM nuevos.
  system.activationScripts.rustup-check = ''
    if ! ${pkgs.util-linux}/bin/runuser -u ${usuario} -- ${pkgs.rustup}/bin/rustup show active-toolchain &>/dev/null; then
      echo "Rustup sin default configurado, configurando nightly..."
      ${pkgs.util-linux}/bin/runuser -u ${usuario} -- ${pkgs.rustup}/bin/rustup default nightly || true
    fi
  '';

  ##########################################################################
  ## System Packages (escritorio + apps + dev)
  ##########################################################################
  environment.systemPackages = with pkgs; [
    ## Terminal / File managers
    kitty
    yazi

    ## Wayland / Desktop
    waybar
    rofi
    fuzzel
    wlogout
    hyprshot
    hyprlock
    hypridle
    awww
    nwg-look
    brightnessctl
    playerctl
    xdg-desktop-portal-hyprland

    ## Screenshots
    grim
    slurp

    ## Polkit
    polkit_gnome

    ## Power Management
    powertop     # Diagnóstico de consumo
    acpi         # Info de batería

    ## Clipboard
    wl-clipboard
    cliphist
    wl-clip-persist
    nwg-clipman

    ## Audio / Media
    pipewire
    wireplumber
    pulseaudio
    pavucontrol
    cmus
    mpv
    vlc
    streamripper

    ## Notifications
    libnotify
    swaynotificationcenter

    ## OSD (On-Screen Display)
    swayosd

    ## Bluetooth
    bluez
    bluez-tools
    blueman

    ## Network / VPN
    networkmanager
    networkmanagerapplet

    ## Gaming / Wine
    winetricks

    ## Apps
    qalculate-gtk  # Calculadora para scratchpad
    calibre
    thunar
    thunar-volman
    udiskie
    radiotray-ng

    ## Temas (Catppuccin Mocha)
    catppuccin-gtk
    catppuccin-cursors.mochaBlue
    bibata-cursors               # Bibata-Modern-Ice, el que pide hyprland.lua
    tela-icon-theme
    colloid-icon-theme
    numix-icon-theme

    ## SDDM Theme
    (stdenv.mkDerivation {
      pname = "sddm-theme-pixie";
      version = "1.0.0";
      src = fetchFromGitHub {
        owner = "xCaptaiN09";
        repo = "pixie-sddm";
        rev = "730072544f3785c43eb05674c334a7d0fb07681b";
        sha256 = "sha256-1PDWX8bJfc0HYMW9MsxWwDXDoYy5aaehUWr7FW3yR9U=";
      };
      installPhase = ''
        mkdir -p $out/share/sddm/themes/pixie
        cp -r . $out/share/sddm/themes/pixie
        cp ${../assets/plant.jpg} $out/share/sddm/themes/pixie/assets/background.jpg

        # Avatar del usuario. Se sustituye el del tema en vez de usar
        # FacesDir/wizord.face.icon porque pixie exige que la ruta acabe en
        # extensión de imagen (/\.(jpg|png|...)$/) y ".face.icon" no la pasa.
        cp ${../assets/drosera.jpg} $out/share/sddm/themes/pixie/assets/avatar.jpg
      '';
    })

    ## Dev
    gcc
    pkg-config
    openssl
    cacert
    rustup
    rust-analyzer
    protobuf
    python3
    hatch
    maturin
    unstable.vscode-fhs
    meld
    dbeaver-bin
    zathura
    glogg
    klavaro

    ## Productivity
    watson
    keepassxc                     # gestor de contraseñas local (.kdbx)

    ## Desde unstable para tener siempre la última versión
    # unstable.brave              # retirado de nixpkgs (seguridad sin mantenedores)
    unstable.firefox
    unstable.librewolf
    unstable.proton-vpn
    unstable.sail
  ];
}
