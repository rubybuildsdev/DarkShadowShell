pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// V9.5.0: what rice-walls keeps about your wallpapers that the desktop needs (~/.config/rice/wallpapers.json): what moves over
// the wallpaper (Sky.qml) and the screens that have a wallpaper of their own.
Singleton {
    id: ws
    readonly property var kinds: ["stars", "rain", "storm", "snow", "petals", "fireflies", "fireworks"]
    property string over: ""                  // "" = nothing: nothing is loaded then
    property real amount: 0.6
    property var own: ({})
    property string trans: "ripple"
    // over everything: not in gaming mode, not in Minimal mode (like the falling snow of Christmas)
    // (the first ten minutes of the year: Moments.qml)
    readonly property string sky: Look.flat ? "" : Moments.show ? "" : Moments.party ? "fireworks" : over
    readonly property real much: Moments.party ? 0.75 : amount
    function of(name) { const p = own[name]; return typeof p === "string" && /\.(png|jpe?g|webp|gif|bmp)$/i.test(p) ? p : "" }
    FileView {
        path: Quickshell.env("HOME") + "/.config/rice/wallpapers.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: {
            let j = {}
            try { j = JSON.parse(text()) || {} } catch (e) { return }
            const o = j.over || {}
            ws.over = ws.kinds.indexOf(o.style) >= 0 ? o.style : ""
            ws.amount = Math.max(0, Math.min(100, isNaN(Number(o.amount)) ? 60 : Number(o.amount))) / 100
            ws.own = j.screens || {}
            ws.trans = (j.transition || {}).style || "ripple"
        }
        onLoadFailed: { ws.over = ""; ws.own = {} }
    }
}
