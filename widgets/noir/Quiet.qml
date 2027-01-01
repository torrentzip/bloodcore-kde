pragma Singleton
import QtQuick
import QtQml
import org.kde.taskmanager as TaskManager

// One shared watcher for all our widgets: busy is true while a game is open (also minimized) or any app is fullscreen.
// Decorative motion stops then. Installed in ~/.local/share/plasma/noir; widgets import it as "../../../../noir".
QtObject {
    id: quiet
    property bool busy: false
    // Window names of games. Launchers are not games. Others count once they are fullscreen.
    readonly property var games: /^steam_app_\d|^gamescope|^minecraft|\.exe$/i

    function scan() {
        let b = false
        for (let i = 0; i < windows.count && !b; ++i) {
            const w = windows.objectAt(i)
            if (w && ((w.fullscreen && !w.minimized) || games.test(w.app))) b = true
        }
        busy = b
    }
    readonly property Timer later: Timer { interval: 250; onTriggered: quiet.scan() }
    readonly property TaskManager.TasksModel tasks: TaskManager.TasksModel {
        groupMode: TaskManager.TasksModel.GroupDisabled
        sortMode: TaskManager.TasksModel.SortDisabled
    }
    readonly property Instantiator windows: Instantiator {
        model: quiet.tasks
        delegate: QtObject {
            required property var model
            readonly property string app: String(model.AppId ?? "").replace(/\.desktop$/, "")
            readonly property bool minimized: model.IsMinimized === true
            readonly property bool fullscreen: model.IsFullScreen === true
            onAppChanged: quiet.later.restart()
            onMinimizedChanged: quiet.later.restart()
            onFullscreenChanged: quiet.later.restart()
        }
        onObjectAdded: quiet.later.restart()
        onObjectRemoved: quiet.later.restart()
    }
}
