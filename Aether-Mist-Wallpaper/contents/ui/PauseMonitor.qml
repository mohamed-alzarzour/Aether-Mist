import QtQuick
import org.kde.taskmanager as TaskManager
import org.kde.kwindowsystem

Item {
    id: monitor
    visible: false

    property rect screenGeometry: Qt.rect(0, 0, 1920, 1080)
    property int mode: 1
    property bool windowCovers: false
    readonly property bool covered: windowCovers && !KWindowSystem.showingDesktop

    function rectCoverage(winRect, screenRect) {
        if (!winRect || screenRect.width <= 0 || screenRect.height <= 0) return 0
        var x1 = Math.max(winRect.x, screenRect.x)
        var y1 = Math.max(winRect.y, screenRect.y)
        var x2 = Math.min(winRect.x + winRect.width, screenRect.x + screenRect.width)
        var y2 = Math.min(winRect.y + winRect.height, screenRect.y + screenRect.height)
        if (x2 <= x1 || y2 <= y1) return 0
        return ((x2 - x1) * (y2 - y1)) / (screenRect.width * screenRect.height)
    }

    function evaluate() {
        var hit = false
        for (var i = 0; i < tasks.count && !hit; ++i) {
            var idx = tasks.index(i, 0)
            if (tasks.data(idx, TaskManager.AbstractTasksModel.IsMinimized) === true) continue
            hit = tasks.data(idx, TaskManager.AbstractTasksModel.IsMaximized) === true
               || tasks.data(idx, TaskManager.AbstractTasksModel.IsFullScreen) === true
            if (!hit && monitor.mode === 2) {
                hit = rectCoverage(tasks.data(idx, TaskManager.AbstractTasksModel.Geometry), monitor.screenGeometry) >= 0.8
            }
        }
        windowCovers = hit
    }

    TaskManager.VirtualDesktopInfo { id: desktopInfo }
    TaskManager.ActivityInfo { id: activityInfo }
    TaskManager.TasksModel {
        id: tasks
        groupMode: TaskManager.TasksModel.GroupDisabled
        sortMode: TaskManager.TasksModel.SortDisabled
        filterByVirtualDesktop: true
        filterByActivity: true
        filterByScreen: true
        virtualDesktop: desktopInfo.currentDesktop
        activity: activityInfo.currentActivity
        screenGeometry: monitor.screenGeometry
    }

    Timer { id: recheck; interval: 120; onTriggered: monitor.evaluate() }
    Connections {
        target: tasks
        function onDataChanged() { recheck.restart() }
        function onRowsInserted() { recheck.restart() }
        function onRowsRemoved() { recheck.restart() }
        function onModelReset() { recheck.restart() }
        function onCountChanged() { recheck.restart() }
    }
    onModeChanged: recheck.restart()
    onScreenGeometryChanged: recheck.restart()
    Component.onCompleted: recheck.restart()
}
