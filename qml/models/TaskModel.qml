import QtQuick 2.4
import QtQuick.LocalStorage 2.0 as Database
import "../scripts/StorageActions.js" as StorageActions

ListModel {
    id: model

    property int completedCount: 0

    function _init() {
        StorageActions.migrate()
        StorageActions.transaction('SELECT id, description, done FROM Tasks', _updateList,
            function(e) { console.error("TaskModel: failed to load tasks:", e) })
    }


    function _updateList(rs) {
        model.clear()
        var completed = 0
        for (var i = 0; i < rs.rows.length; i++) {
            var row = rs.rows.item(i)
            var isDone = row.done ? true : false
            model.append({
                "taskId": parseInt(row.id),
                "description": row.description,
                "done": isDone
            })
            if (isDone) completed++
        }
        completedCount = completed
    }


    function _getIndexByTaskId(taskId) {
        for (var i = 0; i < model.count; i++) {
            if (model.get(i).taskId === taskId) return i
        }
        return -1
    }


    function add(description) {
        StorageActions.transaction(
            'INSERT INTO Tasks (description, done) VALUES (?, 0)',
            [description],
            function(rs) {
                model.append({ "taskId": parseInt(rs.insertId), "description": description, "done": false })
            },
            function(e) { console.error("TaskModel: failed to insert task:", description, e) }
        )
    }


    function toggle(taskId) {
        var index = _getIndexByTaskId(taskId)
        if (index === -1) return
        var newDone = !model.get(index).done
        StorageActions.transaction('UPDATE Tasks SET done = ? WHERE id = ?', [newDone ? 1 : 0, taskId])
        model.set(index, { "done": newDone })
        completedCount += newDone ? 1 : -1
    }


    function cleanUp() {
        StorageActions.transaction('DELETE FROM Tasks WHERE done = 1')
        for (var i = 0; i < model.count; i++) {
            if (model.get(i).done) {
                model.remove(i)
                i--
            }
        }
        completedCount = 0
    }


    function cancel(taskId) {
        var index = _getIndexByTaskId(taskId)
        if (index === -1) return
        if (model.get(index).done) completedCount--
        StorageActions.transaction('DELETE FROM Tasks WHERE id = ?', [taskId])
        model.remove(index)
    }


    function edit(taskId, newDescription) {
        var index = _getIndexByTaskId(taskId)
        if (index === -1) return
        StorageActions.transaction('UPDATE Tasks SET description = ? WHERE id = ?', [newDescription, taskId])
        model.setProperty(index, "description", newDescription)
    }


    function exists(description) {
        for (var i = 0; i < model.count; i++) {
            if (model.get(i).description === description) return true
        }
        return false
    }

    Component.onCompleted: _init()
}
