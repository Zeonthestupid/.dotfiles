pragma Singleton

import Quickshell
import QtQuick

Singleton {

    id: root

    property string name: "tokyoNight"
    readonly property var themes: ({
    mocha: {
        base: "#1e1e2e",
        surface0: "#313244",
        surface1: "#45475a",
        surface2: "#585b70",
        overlay0: "#6c7086",
        subtext: "#a6adc8",
        text: "#cdd6f4",
        red: "#f38ba8",
        peach: "#fab387",
        yellow: "#f9e2af",
        green: "#a6e3a1",
        teal: "#94e2d5",
        sky: "#89dceb",
        blue: "#89b4fa",
        lavender: "#b4befe",
        mauve: "#cba6f7"
    },
    gruvbox: {
        base: "#282828",
        surface0: "#3c3836",
        surface1: "#504945",
        surface2: "#665c54",
        overlay0: "#7c6f64",
        subtext: "#a89984",
        text: "#ebdbb2",
        red: "#fb4934",
        peach: "#fe8019",
        yellow: "#fabd2f",
        green: "#b8bb26",
        teal: "#8ec07c",
        sky: "#83a598",
        blue: "#458588",
        lavender: "#d3869b",
        mauve: "#b16286"
    },
    tokyoNight: {
        base: "#1a1b26",
        surface0: "#24283b",
        surface1: "#292e42",
        surface2: "#414868",
        overlay0: "#565f89",
        subtext: "#a9b1d6",
        text: "#c0caf5",
        red: "#f7768e",
        peach: "#ff9e64",
        yellow: "#e0af68",
        green: "#9ece6a",
        teal: "#73daca",
        sky: "#7dcfff",
        blue: "#7aa2f7",
        lavender: "#bb9af7",
        mauve: "#9d7cd8"
    },
    everforest: {
        base: "#2d353b",
        surface0: "#343f44",
        surface1: "#3d484d",
        surface2: "#475258",
        overlay0: "#7a8478",
        subtext: "#9da9a0",
        text: "#d3c6aa",
        red: "#e67e80",
        peach: "#e69875",
        yellow: "#dbbc7f",
        green: "#a7c080",
        teal: "#83c092",
        sky: "#7fbbb3",
        blue: "#7fbbb3",
        lavender: "#d699b6",
        mauve: "#d699b6"
    }


    })

    readonly property var p: themes[name] ?? themes.mocha
    readonly property var font: "CommitMono Nerd Font"
}