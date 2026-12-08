pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.taskmanager as TaskManager
import org.kde.kwindowsystem
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    Layout.minimumWidth: Plasmoid.configuration.widgetWidth
    Layout.preferredWidth: Plasmoid.configuration.widgetWidth
    Layout.maximumWidth: Plasmoid.configuration.widgetWidth
    Layout.fillHeight: true

    // true only when *this widget* started the peek
    property bool peekedByHover: false
    property var minimizedIds: []

    // Connections {
    //     target: KWindowSystem
    //     function onShowingDesktopChanged() {
    //         console.log("[peek]", Date.now() % 100000, "KWin showingDesktop ->", KWindowSystem.showingDesktop)
    //     }
    // }

    // ---- Peek ----
    function startPeek() {
        console.log("[peek]", Date.now() % 100000, "startPeek() called, showing =", KWindowSystem.showingDesktop)
        if (!KWindowSystem.showingDesktop) {
            KWindowSystem.showingDesktop = true
            peekedByHover = true
        }
    }

    function stopPeek() {
        console.log("[peek]", Date.now() % 100000, "stopPeek() called, peekedByHover =", peekedByHover)
        if (peekedByHover) {
            KWindowSystem.showingDesktop = false
            peekedByHover = false
        }
    }

    // ---- Minimize all / restore ----
    TaskManager.TasksModel {
        id: tasksModel
        sortMode: TaskManager.TasksModel.SortDisabled
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByVirtualDesktop: true
        filterByActivity: true
    }

    function toggleMinimizeAll() {
        if (minimizedIds.length === 0) {
            const ids = []
            for (let i = 0; i < tasksModel.count; i++) {
                const idx = tasksModel.index(i, 0)
                if (!tasksModel.data(idx, TaskManager.AbstractTasksModel.IsMinimized)) {
                    ids.push(String(tasksModel.data(idx, TaskManager.AbstractTasksModel.WinIdList)))
                    tasksModel.requestToggleMinimized(idx)
                }
            }
            minimizedIds = ids
        } else {
            for (let j = 0; j < tasksModel.count; j++) {
                const idx = tasksModel.index(j, 0)
                const id = String(tasksModel.data(idx, TaskManager.AbstractTasksModel.WinIdList))
                if (minimizedIds.indexOf(id) !== -1
                        && tasksModel.data(idx, TaskManager.AbstractTasksModel.IsMinimized)) {
                    tasksModel.requestToggleMinimized(idx)
                }
            }
            minimizedIds = []
        }
    }

    // ---- UI ----
    fullRepresentation: MouseArea {
        id: area
        hoverEnabled: true

        Layout.minimumWidth: Plasmoid.configuration.widgetWidth
        Layout.preferredWidth: Plasmoid.configuration.widgetWidth
        Layout.maximumWidth: Plasmoid.configuration.widgetWidth
        Layout.fillHeight: true

        Timer {
            id: peekTimer
            interval: Plasmoid.configuration.hoverDelay
            onTriggered: {
                if (area.containsMouse) {
                root.startPeek()
                }
            }
        }

        // Grace period before un-peeking, so brief exit/enter glitches are ignored
                Timer {
                    id: unpeekTimer
                    interval: 150
                    onTriggered: {
                        if (!area.containsMouse) {
                            root.stopPeek()
                        }
                    }
                }

        // After a click, give KWin a moment to un-peek before minimizing
        Timer {
            id: clickTimer
            interval: 250
            onTriggered: root.toggleMinimizeAll()
        }

        onEntered: {
            //console.log("[peek]", Date.now() % 100000, "ENTER at", mouseX, mouseY, "widget size", width, height)
            unpeekTimer.stop()
            if (!root.peekedByHover) {
                peekTimer.restart()
            }
        }
        onExited: {
            //console.log("[peek]", Date.now() % 100000, "EXIT at", mouseX, mouseY, "widget size", width, height)
            peekTimer.stop()
            if (root.peekedByHover) {
                unpeekTimer.restart()
            }
        }
        onClicked: {
            peekTimer.stop()
            unpeekTimer.stop()
            if (root.peekedByHover) {
                root.stopPeek()
                clickTimer.start()
            } else {
                root.toggleMinimizeAll()
            }
        }

        Rectangle {
            anchors.fill: parent
            color: area.containsMouse ? Qt.alpha(Kirigami.Theme.highlightColor, 0.25)
                                      : "transparent"
        }
        Rectangle {
            width: 1
            height: parent.height
            anchors.left: parent.left
            color: Qt.alpha(Kirigami.Theme.textColor, 0.3)
        }
    }
}
