import Quickshell
import QtQuick
import "Left"
import "Center"
import "Right"
import qs.Services
PanelWindow {
    id:bar

    property bool isnotif: false
    property bool isactive: false
    anchors {
        top: true
        left: true
        right: true
    }
    property int barheight: 40
    property int bartopMargin: 5
    exclusiveZone: barheight
    implicitHeight: 800
    color: "transparent"
    Rectangle {
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        color: Theme.p.base
        implicitHeight: barheight
    }
    mask: Region {
        item: center
        Region {
            item: right
            intersection: Region.Union
        }
    }
    Center{
        anchors.topMargin: bartopMargin
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        id: center
    }
    Right {
        id: right
        anchors.topMargin: bartopMargin
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.rightMargin: bartopMargin
    }
}