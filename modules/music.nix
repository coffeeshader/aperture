{ config, ... }:
{
  flake.nixosModules.desktop = config.flake.nixosModules.music;

  flake.nixosModules.music =
    { ... }:
    {
      services.pipewire.extraConfig.client."10-mpd-resample"."stream.rules" = [
        {
          matches = [ { "application.name" = "Music Player Daemon"; } ];
          actions.update-props."resample.quality" = 8;
        }
      ];
    };

  flake.homeModules.music =
    { config, lib, ... }:
    let
      inherit (config.catppuccin) flavor;

      themeName = "catppuccin-${flavor}";

      p = config.theme.paletteOled |> lib.mapAttrs (_: hex: "#${hex}");

      band = "#${config.theme.palette.mantle}";

      theme = ''
        #![enable(implicit_some)]
        #![enable(unwrap_newtypes)]
        #![enable(unwrap_variant_newtypes)]
        (
            default_album_art_path: None,
            draw_borders: false,
            symbols: (song: "󰝚", dir: "󰀥", playlist: "󰲸", marker: "\u{e0b0}"),
            layout: Split(
                direction: Vertical,
                panes: [
                    (size: "1", background_color: "${band}", pane: Pane(Header)),
                    (
                        size: "1",
                        background_color: "${band}",
                        pane: Split(
                            direction: Horizontal,
                            panes: [
                                (size: "5", pane: Pane(Property(
                                    content: [(kind: Property(Status(Elapsed)), style: (fg: "${p.lavender}"))],
                                    align: Left,
                                ))),
                                (size: "3", pane: Pane(Property(
                                    content: [(kind: Text(" / "), style: (fg: "${p.overlay0}"))],
                                    align: Left,
                                ))),
                                (size: "5", pane: Pane(Property(
                                    content: [(kind: Property(Status(Duration)), style: (fg: "${p.lavender}"))],
                                    align: Left,
                                ))),
                                (size: "13", pane: Pane(Property(
                                    content: [(kind: Group([
                                        (kind: Text(" ("), style: (fg: "${p.overlay0}")),
                                        (kind: Property(Status(Bitrate)), style: (fg: "${p.overlay0}")),
                                        (kind: Text(" kbps)"), style: (fg: "${p.overlay0}"))
                                    ]))],
                                    align: Left,
                                ))),
                                (size: "100%", pane: Pane(Property(
                                    content: [
                                        (kind: Property(Status(RepeatV2(
                                            on_label: "󰑖", off_label: "󰑗",
                                            on_style: (fg: "${p.green}", modifiers: "Bold"),
                                            off_style: (fg: "${p.surface2}", modifiers: "Bold")
                                        )))),
                                        (kind: Text(" | "), style: (fg: "${p.overlay0}")),
                                        (kind: Property(Status(RandomV2(
                                            on_label: "󰒝", off_label: "󰒞",
                                            on_style: (fg: "${p.pink}", modifiers: "Bold"),
                                            off_style: (fg: "${p.surface2}", modifiers: "Bold")
                                        )))),
                                        (kind: Text(" | "), style: (fg: "${p.overlay0}")),
                                        (kind: Property(Status(ConsumeV2(
                                            on_label: "󰮯", off_label: "󰮯", oneshot_label: "󰮯 󰇊",
                                            on_style: (fg: "${p.yellow}", modifiers: "Bold"),
                                            off_style: (fg: "${p.surface2}", modifiers: "Bold"),
                                            oneshot_style: (fg: "${p.blue}", modifiers: "Bold")
                                        )))),
                                        (kind: Text(" | "), style: (fg: "${p.overlay0}")),
                                        (kind: Property(Status(SingleV2(
                                            on_label: "󰎤", off_label: "󰎦", oneshot_label: "󰇊",
                                            on_style: (fg: "${p.lavender}", modifiers: "Bold"),
                                            off_style: (fg: "${p.surface2}", modifiers: "Bold"),
                                            oneshot_style: (fg: "${p.yellow}", modifiers: "Bold")
                                        )))),
                                        (kind: Text(" "))
                                    ],
                                    align: Right,
                                ))),
                            ],
                        ),
                    ),
                    (pane: Pane(TabContent),  size: "100%"),
                    (pane: Pane(ProgressBar), size: "1"),
                ],
            ),
            progress_bar: (
                symbols: ["━", "━", "⭘", " ", " "],
                track_style:   (bg: "${band}"),
                elapsed_style: (fg: "${p.mauve}", bg: "${band}"),
                thumb_style:   (fg: "${p.mauve}", bg: "${band}"),
            ),
            scrollbar: (
                symbols: ["│", "█", "▲", "▼"],
                track_style: (),
                ends_style: (),
                thumb_style: (fg: "${p.lavender}"),
            ),
            browser_column_widths: [20, 38, 42],
            text_color: "${p.text}",
            background_color: "${p.base}",
            modal_background_color: None,
            modal_backdrop: false,
            borders_style: (fg: "${p.overlay0}"),
            highlighted_item_style: (fg: "${p.mauve}", modifiers: "Bold"),
            current_item_style: (fg: "black", bg: "${p.lavender}", modifiers: "Bold"),
            highlight_border_style: (fg: "${p.lavender}"),
            song_table_format: [
                (
                    prop: (kind: Property(Artist), style: (fg: "${p.lavender}"), default: (kind: Text("Unknown"))),
                    width: "50%",
                    alignment: Right,
                ),
                (
                    prop: (kind: Text("-"), style: (fg: "${p.lavender}")),
                    width: "1",
                ),
                (
                    prop: (kind: Property(Title), style: (fg: "${p.sky}"), default: (kind: Text("Unknown"))),
                    width: "50%",
                ),
            ],
            header: (
                rows: [
                    (
                        left: [
                            (kind: Text("["), style: (fg: "${p.lavender}", modifiers: "Bold")),
                            (kind: Property(Status(State)), style: (fg: "${p.lavender}", modifiers: "Bold")),
                            (kind: Text("]"), style: (fg: "${p.lavender}", modifiers: "Bold"))
                        ],
                        center: [
                            (kind: Property(Song(Artist)), style: (fg: "${p.yellow}", modifiers: "Bold"),
                                default: (kind: Text("Unknown"), style: (fg: "${p.yellow}", modifiers: "Bold"))
                            ),
                            (kind: Text(" - ")),
                            (kind: Property(Song(Title)), style: (fg: "${p.sky}", modifiers: "Bold"),
                                default: (kind: Text("No Song"), style: (fg: "${p.sky}", modifiers: "Bold"))
                            )
                        ],
                        right: [
                            (kind: Text("Vol: "), style: (fg: "${p.lavender}", modifiers: "Bold")),
                            (kind: Property(Status(Volume)), style: (fg: "${p.lavender}", modifiers: "Bold")),
                            (kind: Text("% "), style: (fg: "${p.lavender}", modifiers: "Bold"))
                        ]
                    )
                ],
            ),
            level_styles: (
                info:  (fg: "${p.mauve}",    bg: "${p.base}"),
                warn:  (fg: "${p.yellow}",   bg: "${p.base}"),
                error: (fg: "${p.red}",      bg: "${p.base}"),
                debug: (fg: "${p.green}",    bg: "${p.base}"),
                trace: (fg: "${p.lavender}", bg: "${p.base}"),
            ),
        )
      '';
    in
    {
      services.mpd = {
        enable = true;
        musicDirectory = "${config.home.homeDirectory}/Music";
        playlistDirectory = "${config.home.homeDirectory}/Music";
        extraConfig = ''
          replaygain "auto"

          audio_output {
            type "pipewire"
            name "PipeWire"
          }
        '';
      };

      services.mpd-mpris.enable = true;

      programs.rmpc = {
        enable = true;
        config = ''
          #![enable(implicit_some)]
          #![enable(unwrap_newtypes)]
          #![enable(unwrap_variant_newtypes)]
          (
            theme: Some("${themeName}"),
            tabs: [
                (
                    name: "Queue",
                    pane: Split(
                        direction: Horizontal,
                        panes: [(size: "60%", pane: Pane(Queue)), (size: "40%", pane: Pane(AlbumArt))],
                    ),
                ),
                (name: "Directories",   pane: Pane(Directories)),
                (name: "Artists",       pane: Pane(Artists)),
                (name: "Album Artists", pane: Pane(AlbumArtists)),
                (name: "Albums",        pane: Pane(Albums)),
                (name: "Playlists",     pane: Pane(Playlists)),
                (name: "Search",        pane: Pane(Search)),
            ],
            keybinds: (
                clear: true,
                global: {
                    "q":       Quit,
                    "?":       ShowHelp,
                    ":":       CommandMode,
                    "oI":      ShowCurrentSongInfo,
                    "oo":      ShowOutputs,
                    "op":      ShowDecoders,
                    "od":      ShowDownloads,
                    "oP":      Partition(),
                    "zr":      ToggleRepeat,
                    "zx":      ToggleRandom,
                    "zc":      ToggleConsume,
                    "zs":      ToggleSingle,
                    "p":       TogglePause,
                    "S":       Stop,
                    ">":       NextTrack,
                    "<":       PreviousTrack,
                    "e":       SeekForward,
                    "b":       SeekBack,
                    ".":       VolumeUp,
                    ",":       VolumeDown,
                    "<Tab>":   NextTab,
                    "gt":      NextTab,
                    "<S-Tab>": PreviousTab,
                    "gT":      PreviousTab,
                    "1":       SwitchToTab("Queue"),
                    "2":       SwitchToTab("Directories"),
                    "3":       SwitchToTab("Artists"),
                    "4":       SwitchToTab("Album Artists"),
                    "5":       SwitchToTab("Albums"),
                    "6":       SwitchToTab("Playlists"),
                    "7":       SwitchToTab("Search"),
                    "u":       Update,
                    "U":       Rescan,
                    "R":       AddRandom,
                },
                navigation: {
                    "<C-c>":      Close,
                    "<Esc>":      Close,
                    "<CR>":       Confirm,
                    "k":          Up,
                    "<Up>":       Up,
                    "j":          Down,
                    "<Down>":     Down,
                    "h":          Left,
                    "<Left>":     Left,
                    "l":          Right,
                    "<Right>":    Right,
                    "<C-w>k":     PaneUp,
                    "<C-Up>":     PaneUp,
                    "<C-w>j":     PaneDown,
                    "<C-Down>":   PaneDown,
                    "<C-w>h":     PaneLeft,
                    "<C-Left>":   PaneLeft,
                    "<C-w>l":     PaneRight,
                    "<C-Right>":  PaneRight,
                    "K":          MoveUp,
                    "J":          MoveDown,
                    "<C-u>":      UpHalf,
                    "<C-d>":      DownHalf,
                    "<C-b>":      PageUp,
                    "<PageUp>":   PageUp,
                    "<C-f>":      PageDown,
                    "<PageDown>": PageDown,
                    "gg":         Top,
                    "G":          Bottom,
                    "x":          Select,
                    "<Space>":    Select,
                    "<C-Space>":  InvertSelection,
                    "v":          EnterSearch,
                    "/":          EnterSearch,
                    "n":          NextResult,
                    "N":          PreviousResult,
                    "a":          Add,
                    "A":          AddAll,
                    "D":          Delete,
                    "c":          Rename,
                    "i":          FocusInput,
                    "oi":         ShowInfo,
                    "<C-z>":      ContextMenu(),
                    "<C-s>s":     Save(kind: Modal(all: false, duplicates_strategy: Ask)),
                    "<C-s>a":     Save(kind: Modal(all: true, duplicates_strategy: Ask)),
                    "r":          Rate(),
                },
                queue: {
                    "d":    Delete,
                    "s":    Delete,
                    "D":    DeleteAll,
                    "<CR>": Play,
                    "C":    JumpToCurrent,
                    "X":    Shuffle,
                },
            ),
          )
        '';
      };

      xdg.configFile."rmpc/themes/${themeName}.ron".text = theme;

      xdg.desktopEntries.rmpc = {
        name = "rmpc";
        exec = "ghostty -e rmpc";
        terminal = false;
      };
    };
}
