import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell.Services.SystemTray as St
import "Services"

Row {
    anchors.top: parent.top
    spacing: 10
    Item {
        implicitHeight: 30
        implicitWidth: tray.width
        Tray {
            id: tray
                anchors.verticalCenter: parent.verticalCenter
        }
    }
    
    Power {}
}