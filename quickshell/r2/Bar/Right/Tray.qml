import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell.Services.SystemTray as St
import qs.Services


Row {
    id: root

        property var panelWindow: bar

        spacing: 2

        Repeater {
            model: St.SystemTray.items

            delegate: Item {
                id: entry

                required property var modelData

                implicitWidth: 25
                implicitHeight: 25
                
                Rectangle{
                    anchors.fill: parent
                    color: Theme.p.surface0
                    radius: 6

                    Image {
                        anchors.centerIn: parent
                        height: 20
                        width: 20
                        source: entry.modelData.icon
                        sourceSize: Qt.size(24, 24)
                        fillMode: Image.PreserveAspectFit
                    }
                    
                }
                

                MouseArea {
                    anchors.fill: parent

                    acceptedButtons: Qt.LeftButton |
                                    Qt.MiddleButton |
                                    Qt.RightButton

                    onClicked: mouse => {
                        const item = entry.modelData

                        if (mouse.button === Qt.LeftButton) {
                            if (item.onlyMenu) {
                                openMenu()
                            } else {
                                item.activate()
                            }
                        }

                        if (mouse.button === Qt.MiddleButton) {
                            item.secondaryActivate()
                        }

                        if (mouse.button === Qt.RightButton) {
                            openMenu()
                        }
                    }

                    function openMenu() {
                        const item = entry.modelData

                        if (!item.hasMenu || !root.panelWindow)
                            return

                        const pos = entry.mapToItem(
                            root.panelWindow.contentItem,
                            0,
                            entry.height
                        )

                        item.display(
                            root.panelWindow,
                            pos.x,
                            pos.y
                        )
                    }
                }
            }
        }
    }