import QtQuick 2.4
import Ubuntu.Components 1.3
import Ubuntu.Components.Popups 1.3
import "../components"
import "../models"

Page {
    id: listPage
    anchors.fill: parent

    header: PageHeader {
        id: header
        title: i18n.tr('YouTodo')
        trailingActionBar {
            actions: [
                Action {
                    text: i18n.tr("Info")
                    iconName: "info"
                    onTriggered: mainStack.push(Qt.resolvedUrl("InfoPage.qml"))
                },
                Action {
                    text: i18n.tr("Clear done")
                    iconName: "edit-clear"
                    visible: taskModel.completedCount > 0
                    onTriggered: PopupUtils.open(cleanupDialog)
                },
                Action {
                    text: i18n.tr("Add task")
                    iconName: "add"
                    onTriggered: PopupUtils.open(addTaskDialog)
                }
            ]
        }
    }

    TaskModel {
        id: taskModel
    }

    ListView {
        id: taskList
        width: parent.width
        height: parent.height - header.height
        anchors.top: header.bottom
        delegate: TaskDelegate {}
        model: taskModel
        move: Transition {
            SmoothedAnimation { property: "y"; duration: 300 }
        }
        displaced: Transition {
            SmoothedAnimation { property: "y"; duration: 300 }
        }

        Label {
            text: i18n.tr("To add a task, use the + button in the header")
            textSize: Label.Large
            color: UbuntuColors.graphite
            anchors.centerIn: parent
            width: parent.width - units.gu(4)
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            visible: taskModel.count === 0
        }
    }

    Component {
        id: addTaskDialog
        Dialog {
            id: addDialogue
            title: i18n.tr("Add task")

            function _tryAdd() {
                var desc = newTaskInput.displayText.trim()
                if (desc === "") return
                if (taskModel.exists(desc)) {
                    errorLabel.visible = true
                    return
                }
                taskModel.add(desc)
                PopupUtils.close(addDialogue)
            }

            TextField {
                id: newTaskInput
                focus: true
                placeholderText: i18n.tr("What to do?")
                Keys.onReturnPressed: addDialogue._tryAdd()
            }

            Label {
                id: errorLabel
                visible: false
                text: i18n.tr("This task already exists.")
                color: UbuntuColors.red
                wrapMode: Text.Wrap
            }

            Button {
                text: i18n.tr("Add")
                color: theme.palette.normal.positive
                onClicked: addDialogue._tryAdd()
            }

            Button {
                text: i18n.tr("Cancel")
                onClicked: PopupUtils.close(addDialogue)
            }
        }
    }

    Component {
        id: cleanupDialog
        Dialog {
            id: cleanupDialogue
            title: i18n.tr("Clear selected tasks?")
            text: i18n.tr("All completed tasks will be permanently deleted.")
            Button {
                text: i18n.tr("Delete")
                color: UbuntuColors.red
                onClicked: {
                    taskModel.cleanUp()
                    PopupUtils.close(cleanupDialogue)
                }
            }
            Button {
                text: i18n.tr("Cancel")
                onClicked: PopupUtils.close(cleanupDialogue)
            }
        }
    }
}
