import QtQuick 2.4
import Ubuntu.Components 1.3
import Ubuntu.Components.Popups 1.3

ListItem {
    id: task

    property int _taskId: taskId
    property int _pendingDeleteId: -1
    property int _pendingEditId: -1
    property string _pendingEditDescription: ""

    function _confirmDelete() {
        _pendingDeleteId = _taskId
        PopupUtils.open(confirmDialog, task)
    }

    function _openEdit() {
        _pendingEditId = _taskId
        _pendingEditDescription = description
        PopupUtils.open(editDialog, task)
    }

    onClicked: taskModel.toggle(task._taskId)

    ListItemLayout {
        title.text: description
        CheckBox {
            SlotsLayout.position: SlotsLayout.Leading
            checked: done
            onClicked: {
                taskModel.toggle(task._taskId)
                checked = Qt.binding(function() { return done })
            }
        }
        Icon {
            SlotsLayout.position: SlotsLayout.Trailing
            width: units.gu(2)
            height: units.gu(2)
            name: "starred"
            visible: starred
            color: UbuntuColors.orange
        }
    }

    leadingActions: ListItemActions {
        actions: [
            Action {
                iconName: "delete"
                onTriggered: task._confirmDelete()
            }
        ]
    }

    trailingActions: ListItemActions {
        actions: [
            Action {
                iconName: starred ? "starred" : "non-starred"
                onTriggered: taskModel.star(task._taskId)
            },
            Action {
                iconName: "edit"
                onTriggered: task._openEdit()
            }
        ]
    }

    Component {
        id: confirmDialog
        Dialog {
            id: dialogue
            title: i18n.tr("Delete task?")
            Button {
                text: i18n.tr("Delete")
                color: UbuntuColors.red
                onClicked: {
                    taskModel.cancel(task._pendingDeleteId)
                    PopupUtils.close(dialogue)
                }
            }
            Button {
                text: i18n.tr("Cancel")
                onClicked: PopupUtils.close(dialogue)
            }
        }
    }

    Component {
        id: editDialog
        Dialog {
            id: editDialogue
            title: i18n.tr("Edit task")

            function _tryEdit() {
                var desc = editInput.displayText.trim()
                if (desc === "" || desc === task._pendingEditDescription) {
                    PopupUtils.close(editDialogue)
                    return
                }
                if (taskModel.exists(desc)) {
                    errorLabel.visible = true
                    return
                }
                taskModel.edit(task._pendingEditId, desc)
                PopupUtils.close(editDialogue)
            }

            TextField {
                id: editInput
                focus: true
                text: task._pendingEditDescription
                Keys.onReturnPressed: editDialogue._tryEdit()
            }

            Label {
                id: errorLabel
                visible: false
                text: i18n.tr("This task already exists.")
                color: UbuntuColors.red
                wrapMode: Text.Wrap
            }

            Button {
                text: i18n.tr("Save")
                color: theme.palette.normal.positive
                onClicked: editDialogue._tryEdit()
            }

            Button {
                text: i18n.tr("Cancel")
                onClicked: PopupUtils.close(editDialogue)
            }
        }
    }
}
