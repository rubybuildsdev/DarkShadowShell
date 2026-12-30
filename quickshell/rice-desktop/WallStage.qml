import QtQuick

// V9.1.9, the wallpaper picker's stage: the wallpaper you look at, as it would be on your desktop. `want` is the picture to
// show; the next one is read while the old one stays, and comes in only when it is there (never a blurry one first).
Item {
    id: st
    property string want: ""
    property real dir: 1
    property real zoom: 1
    property real shade: 1
    property real dpr: 1
    readonly property real mode: ["ripple", "portal", "drops", "clock", "atom"].indexOf(Walls.trans) >= 0 ? 1
        : ["fade", "none"].indexOf(Walls.trans) >= 0 ? 2 : 0
    // which of the two pictures is the old one, and how far the new one has come in
    property bool flip: false
    property real k: 0
    readonly property Image from: flip ? two : one
    readonly property Image to: flip ? one : two
    readonly property bool ready: first
    property bool first: false
    onWantChanged: look()
    function look() {
        if (run.running || want === "") return
        if (!first) { from.file = want; return }
        if (from.file === want) { to.file = ""; return }
        if (to.file === want) { if (to.status === Image.Ready) go(); return }
        to.file = want
    }
    function told(im) {
        if (im.status !== Image.Ready) return
        if (!first) { if (im === from) { if (im.file === want) first = true; else look() } return }
        if (im === to && im.file === want) go()
    }
    property real way: 1
    function go() { if (run.running) return; way = dir; run.restart() }
    SequentialAnimation {
        id: run
        NumberAnimation { target: st; property: "k"; from: 0; to: 1; duration: Look.ms(620); easing.type: Easing.InOutCubic }
        ScriptAction { script: { st.flip = !st.flip; st.k = 0; st.to.file = "" } }
        // where you went meanwhile
        onFinished: Qt.callLater(st.look)
    }
    // the pictures go when the picker is closed
    function drop() { run.stop(); k = 0; first = false; one.file = ""; two.file = "" }
    function cut(im) {
        const a = im.implicitWidth / Math.max(1, im.implicitHeight), c = width / Math.max(1, height)
        return im.status !== Image.Ready ? Qt.point(1, 1) : a > c ? Qt.point(c / a, 1) : Qt.point(1, a / c)
    }
    component Pic: Image {
        property string file: ""            // (a url says its spaces in another way than it was given)
        source: file
        visible: false; asynchronous: true; cache: false
        // as big as the screen needs it, whatever the shape of the picture
        sourceSize.width: Math.round(st.width * st.dpr); sourceSize.height: Math.round(st.height * st.dpr)
        fillMode: Image.PreserveAspectCrop
        onStatusChanged: { const me = this; Qt.callLater(function() { st.told(me) }) }
    }
    Pic { id: one }
    Pic { id: two }
    ShaderEffect {
        anchors.fill: parent
        visible: st.first
        blending: st.opacity < 1
        property var a: st.from
        property var b: st.to
        readonly property bool both: run.running && st.to.status === Image.Ready
        property real t: both ? st.k : 0
        property real dir: st.way
        property real zoom: st.zoom
        property real shade: st.shade
        property point sa: st.cut(st.from)
        property point sb: st.cut(st.to)
        property real mode: st.mode
        property real aspect: st.width / Math.max(1, st.height)
        fragmentShader: Qt.resolvedUrl("wallstage.frag.qsb")
    }
}
