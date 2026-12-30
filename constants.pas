unit constants;

{$mode objfpc}{$H+}

interface

uses
  Graphics;

const
  // ============================================================================
  // APPLICATION INFORMATION
  // ============================================================================
  APP_NAME = 'Goverlay';
  APP_AUTHOR = 'Benjamim Gois';

  // ============================================================================
  // DEPENDENCY LIST ENTRIES
  // ============================================================================
  // Entries CheckDependencies puts into its Missing list. The list is shown to
  // the user and searched by the Home tab and the Tweaks tab, so the producer
  // and every consumer must name an entry through the same constant instead of
  // repeating the wording.
  DEP_MANGOHUD              = 'mangohud';
  DEP_MANGOHUD_RUNTIME      = 'MangoHud runtime 25.08';
  DEP_MANGOHUD_NEXT         = 'mangohud-next';
  DEP_MANGOHUD_NEXT_RUNTIME = 'MangoHud Next runtime';
  DEP_VKBASALT          = 'vkbasalt';
  DEP_VKBASALT_RUNTIME  = 'vkBasalt runtime 25.08';
  DEP_VKPOST            = 'vkpost';
  DEP_VKPOST_RUNTIME    = 'vkPost runtime';
  DEP_VKSUMI            = 'vksumi';
  DEP_VKSUMI_RUNTIME    = 'vkSumi runtime';
  DEP_P7ZIP             = 'p7zip';
  DEP_CURL              = 'curl';
  DEP_GIT               = 'git';
  DEP_PROTONTRICKS      = 'protontricks';
  DEP_GAMEMODE          = 'gamemode';
  DEP_LIBQT6PAS         = 'libqt6pas';
  DEP_LIBQT5PAS         = 'libqt5pas';
  DEP_NERDFONTS         = 'nerdfonts';
  DEP_LSFGVK            = 'lsfg-vk';
  DEP_MAKO              = 'mako-render';

  // ============================================================================
  // GITHUB URLS
  // ============================================================================

  // Goverlay Repository
  URL_GOVERLAY_REPO = 'https://github.com/benjamimgois/goverlay';
  URL_GOVERLAY_API_TAGS = 'https://api.github.com/repos/benjamimgois/goverlay/tags?per_page=3';
  URL_GOVERLAY_API_RELEASES = 'https://api.github.com/repos/benjamimgois/goverlay/releases?per_page=5';
  URL_GOVERLAY_RELEASES = 'https://github.com/benjamimgois/goverlay/releases/tag/';

  // MangoHud Repository
  URL_MANGOHUD_REPO = 'https://github.com/flightlessmango/MangoHud';

  // vkBasalt Repository
  URL_VKBASALT_REPO = 'https://github.com/DadSchoorse/vkBasalt';
  URL_VKBASALT_BUILDS_TARBALL = 'https://github.com/benjamimgois/OptiScaler-builds/releases/download/vkbasalt/vkbasalt-runtime.tar.gz';

  // vkPost Repository
  URL_VKPOST_REPO = 'https://github.com/KowabungaOfficial/vkPost';
  URL_VKPOST_RELEASES_API = 'https://api.github.com/repos/KowabungaOfficial/vkPost/releases/latest';

  // MAKO & LSFG-VK Repository
  URL_MAKO_REPO = 'https://github.com/eugeniosegala/MAKO';
  URL_MAKO_API_RELEASES = 'https://api.github.com/repos/eugeniosegala/MAKO/releases';
  URL_LSFGVK_REPO = 'https://git.lsfg-vk.dev/lsfg-vk/lsfg-vk';
  URL_LSFGVK_BUILDS = 'https://builds.lsfg-vk.dev/';
  URL_LSFGVK_TARBALL = 'https://builds.lsfg-vk.dev/lsfg-vk-2.1.0.tar.xz';

  // AFMF Linux
  URL_AFMF_REPO = 'https://github.com/serialexperimentslainnnn/afmf-linux';
  URL_AFMF_API_RELEASES = 'https://api.github.com/repos/serialexperimentslainnnn/afmf-linux/releases/latest';
  URL_AFMF_TARBALL = 'https://github.com/serialexperimentslainnnn/afmf-linux/releases/download/v2.1.0/afmf-linux-2.1.0-x86_64.tar.xz';

  // ReplaySorcery Repository
  URL_REPLAYSORCERY_REPO = 'https://github.com/matanui159/ReplaySorcery';

  // ReShade Shaders Repository
  URL_RESHADE_SHADERS_REPO = 'https://github.com/benjamimgois/reshade-shaders.git';
  URL_RESHADE_SHADERS_CROSIRE = 'https://github.com/crosire/reshade-shaders.git';
  URL_RESHADE_TAGS_API = 'https://api.github.com/repos/crosire/reshade/tags';
  URL_RESHADE_HOME = 'https://reshade.me';
  FALLBACK_RESHADE_VERSION = '6.9.1';

  // HelixSR Repository
  URL_HELIXSR_REPO = 'https://github.com/lonewolf0622/HelixSR';
  FALLBACK_HELIXSR_VERSION = '3.4.1';

  // vkSumi & vkNemu Repositories
  URL_VKSUMI_REPO = 'https://github.com/reakjra/vkSumi';
  URL_VKNEMU_REPO = 'https://github.com/reakjra/vkNemu';

  // DLSS-NR Repositories
  URL_DLSSNR_RDNA3_REPO = 'https://github.com/saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3';
  URL_DLSSNR_RDNA4_REPO = 'https://gitlab.com/mochizuki0323/DLSSNR-AMD';
  FALLBACK_DLSSNR_RDNA3_VERSION = '0.1.2-z1e.1.2';
  FALLBACK_DLSSNR_RDNA3_ARCHIVE = 'DLSS-NR-AMD-Vulcan-Linux-0.1.2-alpha-hotfix-z1e.1.2-RDNA-3.tar.gz';
  FALLBACK_DLSSNR_RDNA3_32_VERSION = '0.0.9-linux-rdna3';
  FALLBACK_DLSSNR_RDNA4_VERSION = '0.1.2-alpha-hotfix';

  // OptiScaler / Decky Framegen / fgmod / DLSS-Enabler
  URL_OPTISCALER_REPO = 'https://github.com/optiscaler/OptiScaler';
  URL_DECKY_FRAMEGEN_GITHUB = 'https://github.com/xXJSONDeruloXx/Decky-Framegen';
  URL_DECKY_FRAMEGEN_API = 'https://api.github.com/repos/xXJSONDeruloXx/Decky-Framegen/releases/latest';
  URL_DECKY_FRAMEGEN_REPO = 'https://github.com/xXJSONDeruloXx/Decky-Framegen/releases/download/';
  URL_FGMOD_REPO = 'https://github.com/FakeMichau/fgmod';
  URL_DLSS_ENABLER_REPO = 'https://github.com/artur-graniszewski/DLSS-Enabler';

  // OptiScaler Builds (Stable Channel)
  URL_OPTISCALER_BUILDS_API = 'https://api.github.com/repos/benjamimgois/OptiScaler-builds/tags';
  URL_OPTISCALER_MANIFEST = 'https://raw.githubusercontent.com/benjamimgois/OptiScaler-builds/nightly-action/versions.json';
  URL_FSR_BUILDS_TARBALL = 'https://github.com/benjamimgois/OptiScaler-builds/releases/download/fsr-builds-311026/fsr-builds.tar.gz';

  // Official OptiScaler Nightly Repository
  URL_OPTISCALER_NIGHTLY_RELEASES = 'https://github.com/optiscaler/OptiScaler-nightly/releases';
  URL_OPTISCALER_NIGHTLY_EXPANDED = 'https://github.com/optiscaler/OptiScaler-nightly/releases/expanded_assets/';

  // FakeNvapi
  URL_FAKENVAPI_GITHUB = 'https://github.com/optiscaler/fakenvapi';
  URL_FAKENVAPI_API = 'https://api.github.com/repos/optiscaler/fakenvapi/releases/latest';
  URL_FAKENVAPI_REPO = 'https://github.com/optiscaler/fakenvapi/releases/download/';

  // NVIDIA DLSS DLLs (official NVIDIA repository)
  URL_NVIDIA_DLSS_BASE = 'https://raw.githubusercontent.com/NVIDIA/DLSS/main/lib/Windows_x86_64/rel/';

  // User-Agents for HTTP requests and downloads:
  // Primary simulation: Firefox on Linux / CachyOS
  HTTP_USER_AGENT_FIREFOX = 'Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0';
  // Fallback 1: Chrome on Linux / CachyOS
  HTTP_USER_AGENT_CHROME  = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';
  // Fallback 2: No User-Agent header (empty string)
  HTTP_USER_AGENT_NONE    = '';

  // Default general User-Agent
  HTTP_USER_AGENT = HTTP_USER_AGENT_FIREFOX;

  // ============================================================================
  // SOCIAL MEDIA URLS
  // ============================================================================
  URL_TWITTER = 'https://twitter.com/benjamimgois';
  URL_LINKEDIN = 'https://www.linkedin.com/in/benjamim-gois-37100155/';
  URL_GITHUB_SPONSORS = 'https://github.com/sponsors/benjamimgois';
  URL_KOFI = 'https://ko-fi.com/benjamimgois';
  URL_PAYPAL = 'https://www.paypal.com/donate/?hosted_button_id=YWQRQV83MCCS6';

  // ============================================================================
  // CONFIGURATION FILE NAMES
  // ============================================================================

  // MangoHud
  MANGOHUD_CONFIG_FILE      = 'MangoHud.conf';
  MANGOHUD_CUSTOM_FILE      = 'custom.conf';
  MANGOHUD_FOLDER_NAME      = 'MangoHud';
  MANGOHUD_NEXT_CONFIG_FILE = 'MangoHud.yml';
  MANGOHUD_NEXT_STATE_FILE  = 'mangohud-next.conf';
  MANGOHUD_NEXT_THEMES_SUBDIR = 'mangohud-next' + DirectorySeparator + 'themes';
  KEY_MANGOHUD_ENGINE       = 'MangoHudEngine';

  // vkBasalt
  VKBASALT_CONFIG_FILE = 'vkBasalt.conf';
  VKBASALT_FOLDER_NAME = 'vkBasalt';

  // Goverlay
  GOVERLAY_FOLDER_NAME = 'goverlay';
  GOVERLAY_BLACKLIST_FILE = 'blacklist.conf';
  GOVERLAY_DISTRO_FILE = 'distro';

  // OptiScaler / bgmod
  FGMOD_FOLDER_NAME = 'bgmod';
  FGMOD_SCRIPT_NAME = 'bgmod';
  OPTISCALER_INI_FILE = 'OptiScaler.ini';
  FAKENVAPI_INI_FILE = 'fakenvapi.ini';
  GOVERLAY_VARS_FILE = 'goverlay.vars';

  // ============================================================================
  // SYSTEM PATHS
  // ============================================================================

  // Font directories
  PATH_SYSTEM_FONTS = '/usr/share/fonts';
  PATH_LOCAL_FONTS = '/usr/local/share/fonts';
  PATH_USER_FONTS = '.local/share/fonts';
  PATH_USER_FONTS_OLD = '.fonts';

  // NixOS paths
  PATH_NIXOS_SYSTEM_FONTS = '/run/current-system/sw/share/fonts';
  PATH_NIXOS_USER_FONTS = '.nix-profile/share/fonts';

  // Flatpak paths
  PATH_FLATPAK_FONTS = '/var/lib/flatpak/exports/share/fonts';
  PATH_FLATPAK_USER_FONTS = '.local/share/flatpak/exports/share/fonts';

  // Icon path
  PATH_GOVERLAY_ICON = '/usr/share/icons/hicolor/128x128/apps/goverlay.png';

  // ============================================================================
  // GPU COLORS (BGR FORMAT)
  // ============================================================================
  COLOR_AMD_RED = $003B00F1;           // AMD Red
  COLOR_NVIDIA_GREEN = $0000B875;      // NVIDIA Green
  COLOR_INTEL_ARC_YELLOW = $00FEC601;  // Intel ARC Yellow

  // MangoHud Load Colors
  COLOR_LOAD_LOW   = clWhite;   // Low load (< 50%): White ($00FFFFFF)
  COLOR_LOAD_MED   = 8366847;   // Medium load (50 - 90%): Orange ($7FABFF)
  COLOR_LOAD_HIGH  = 204;       // High load (> 90%): Red ($000000CC)
  COLOR_GOVERLAY_CYAN = $00F0BE30; // GOverlay signature cyan: RGB(48, 190, 240)

  // ============================================================================
  // RESHADE SHADER FOLDER
  // ============================================================================
  RESHADE_SHADERS_FOLDER = 'reshade-shaders';

  // ============================================================================
  // DESIGN SYSTEM CONSTANTS
  // ============================================================================
  PADDING_SMALL  = 8;
  PADDING_MEDIUM = 12;
  PADDING_LARGE  = 16;
  MARGIN_SMALL   = 4;
  MARGIN_MEDIUM  = 8;
  MARGIN_LARGE   = 12;

  FONT_SIZE_TITLE = 12;
  FONT_SIZE_BODY  = 10;
  FONT_SIZE_SMALL = 9;
  FONT_SIZE_HINT  = 8;

  FONT_NAME_PRIMARY  = 'Ubuntu';
  FONT_NAME_FALLBACK = 'Segoe UI';

  // Radeon theme accent color (BGR)
  clRADEON = TColor($241CED);

implementation

end.
