// File: StorageActions.js
// Description: Actions to include in other scripts. Needs including:
// .import QtQuick.LocalStorage 2.0 as Database
// to work!
var db = Database.LocalStorage.openDatabaseSync("YouTodoTasks", "", "YouTodo Tasks", 1000000)

function migrate() {
    if (db.version === "1.0") {
        db.changeVersion("1.0", "3.0", function(tx) {
            tx.executeSql('CREATE TABLE Tasks_new (id INTEGER PRIMARY KEY AUTOINCREMENT, description TEXT NOT NULL, done BOOL NOT NULL DEFAULT 0, starred BOOL NOT NULL DEFAULT 0)')
            tx.executeSql('INSERT INTO Tasks_new (description, done) SELECT description, done FROM Tasks')
            tx.executeSql('DROP TABLE Tasks')
            tx.executeSql('ALTER TABLE Tasks_new RENAME TO Tasks')
        })
    } else if (db.version === "") {
        db.changeVersion("", "3.0", function(tx) {
            tx.executeSql('CREATE TABLE Tasks (id INTEGER PRIMARY KEY AUTOINCREMENT, description TEXT NOT NULL, done BOOL NOT NULL DEFAULT 0, starred BOOL NOT NULL DEFAULT 0)')
        })
    } else if (db.version === "2.0") {
        db.changeVersion("2.0", "3.0", function(tx) {
            tx.executeSql('ALTER TABLE Tasks ADD COLUMN starred BOOL NOT NULL DEFAULT 0')
        })
    }
}

function transaction(query, params, callback, errorCallback) {
    if (typeof params === 'function') {
        errorCallback = callback
        callback = params
        params = []
    }
    params = params || []
    try {
        db.transaction(function(tx) {
            var result = tx.executeSql(query, params)
            if (callback) callback(result)
        })
    } catch (e) {
        console.error("StorageActions.transaction failed:", query, e)
        if (errorCallback) errorCallback(e)
    }
}
