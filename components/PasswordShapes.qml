import QtQuick

// Incremental ListModel-backed cycling M3 Expressive password shapes.
// Only newly typed or deleted characters animate — existing shapes never flash.
Item {
    id: indicator
    clip: true

    required property int textLength
    required property bool showCaret
    required property color fillColor
    required property color caretColor

    property int nextUid: 1

    function clear() {
        shapeModel.clear()
    }

    onTextLengthChanged: {
        var active = 0
        var i
        for (i = 0; i < shapeModel.count; i++) {
            if (!shapeModel.get(i).removing)
                active++
        }
        while (active < textLength) {
            shapeModel.append({
                kind: active % 6,
                removing: false,
                uid: nextUid++
            })
            active++
        }
        while (active > textLength) {
            for (i = shapeModel.count - 1; i >= 0; i--) {
                if (!shapeModel.get(i).removing) {
                    shapeModel.setProperty(i, "removing", true)
                    active--
                    break
                }
            }
        }
    }

    ListModel {
        id: shapeModel
    }

    Row {
        id: shapesRow
        anchors.verticalCenter: parent.verticalCenter
        x: Math.min(0, parent.width - width)
        spacing: 8

        Behavior on x {
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }

        Repeater {
            model: shapeModel

            Item {
                id: shapeItem
                property int itemUid: model.uid
                property bool isRemoving: model.removing
                width: 16
                height: 16
                anchors.verticalCenter: parent.verticalCenter
                scale: 0.28
                rotation: (index % 2 === 0 ? -18 : 18)
                opacity: 0

                Component.onCompleted: popIn.start()
                onIsRemovingChanged: {
                    if (isRemoving) {
                        popIn.stop()
                        popOut.start()
                    }
                }

                ParallelAnimation {
                    id: popIn
                    NumberAnimation { target: shapeItem; property: "opacity"; to: 1; duration: 140; easing.type: Easing.OutCubic }
                    NumberAnimation { target: shapeItem; property: "scale"; to: 1.0; duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
                    NumberAnimation { target: shapeItem; property: "rotation"; to: 0; duration: 240; easing.type: Easing.OutCubic }
                }

                ParallelAnimation {
                    id: popOut
                    NumberAnimation { target: shapeItem; property: "opacity"; to: 0; duration: 150; easing.type: Easing.InCubic }
                    NumberAnimation { target: shapeItem; property: "scale"; to: 0.28; duration: 170; easing.type: Easing.InCubic }
                    NumberAnimation { target: shapeItem; property: "rotation"; to: (index % 2 === 0 ? -18 : 18); duration: 170; easing.type: Easing.InCubic }
                    onFinished: {
                        for (var i = 0; i < shapeModel.count; i++) {
                            if (shapeModel.get(i).uid === shapeItem.itemUid) {
                                shapeModel.remove(i)
                                break
                            }
                        }
                    }
                }

                Canvas {
                    anchors.fill: parent
                    property int shapeKind: model.kind
                    property color c: indicator.fillColor
                    onCChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        ctx.fillStyle = c
                        var cx = width / 2, cy = height / 2
                        var r = Math.min(width, height) * 0.44
                        var i, a, rad, px, py

                        ctx.beginPath()
                        if (shapeKind === 0) {
                            for (i = 0; i <= 48; i++) {
                                a = (i / 48) * Math.PI * 2
                                rad = r * (0.86 + 0.14 * Math.cos(8 * a))
                                px = cx + rad * Math.cos(a)
                                py = cy + rad * Math.sin(a)
                                if (i === 0) ctx.moveTo(px, py)
                                else ctx.lineTo(px, py)
                            }
                        } else if (shapeKind === 1) {
                            for (i = 0; i <= 40; i++) {
                                a = (i / 40) * Math.PI * 2
                                rad = r * (0.76 + 0.24 * Math.pow(Math.abs(Math.cos(2 * a)), 1.6))
                                px = cx + rad * Math.cos(a)
                                py = cy + rad * Math.sin(a)
                                if (i === 0) ctx.moveTo(px, py)
                                else ctx.lineTo(px, py)
                            }
                        } else if (shapeKind === 2) {
                            for (i = 0; i <= 42; i++) {
                                a = (i / 42) * Math.PI * 2 - Math.PI / 2
                                rad = r * (0.80 + 0.20 * Math.cos(3 * (a + Math.PI / 2)))
                                px = cx + rad * Math.cos(a)
                                py = cy + rad * Math.sin(a)
                                if (i === 0) ctx.moveTo(px, py)
                                else ctx.lineTo(px, py)
                            }
                        } else if (shapeKind === 3) {
                            for (i = 0; i <= 48; i++) {
                                a = (i / 48) * Math.PI * 2
                                rad = r * (0.74 + 0.25 * Math.cos(4 * a))
                                px = cx + rad * Math.cos(a)
                                py = cy + rad * Math.sin(a)
                                if (i === 0) ctx.moveTo(px, py)
                                else ctx.lineTo(px, py)
                            }
                        } else if (shapeKind === 4) {
                            for (i = 0; i <= 40; i++) {
                                a = (i / 40) * Math.PI * 2
                                var ca = Math.cos(a), sa = Math.sin(a)
                                px = cx + (ca >= 0 ? 1 : -1) * Math.pow(Math.abs(ca), 0.62) * r * 0.94
                                py = cy + (sa >= 0 ? 1 : -1) * Math.pow(Math.abs(sa), 0.62) * r * 0.94
                                if (i === 0) ctx.moveTo(px, py)
                                else ctx.lineTo(px, py)
                            }
                        } else {
                            ctx.arc(cx, cy, r * 0.86, 0, Math.PI * 2)
                        }
                        ctx.closePath()
                        ctx.fill()
                    }
                }
            }
        }

        Rectangle {
            id: caret
            width: 2
            height: 18
            radius: 1
            anchors.verticalCenter: parent.verticalCenter
            color: indicator.caretColor
            visible: indicator.showCaret

            SequentialAnimation on opacity {
                running: caret.visible
                loops: Animation.Infinite
                NumberAnimation { from: 1; to: 1; duration: 480 }
                NumberAnimation { from: 0; to: 0; duration: 480 }
            }
        }
    }
}
