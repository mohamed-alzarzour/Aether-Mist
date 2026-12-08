/*global Panel, desktopsForActivity, currentActivity, getApiVersion, screenGeometry */

function setupDesktop(desktopList) {
    for (let i = 0; i < desktopList.length; i++) {
        desktopList[i].wallpaperPlugin = "Aether-Mist-Wallpaper";
    }
}

function createDock() {
    const dock = new Panel;
    dock.screen = 0;
    dock.location = "bottom";
    dock.alignment = "center";
    dock.floating = true;
    dock.hiding = "autohide";
    dock.lengthMode = "fit";
    dock.opacity = "translucent";
    dock.height = 48;

    const tasks = dock.addWidget("org.kde.plasma.icontasks");
    tasks.currentConfigGroup = ["General"];
    tasks.writeConfig("launchers", [
        "applications:org.kde.konsole.desktop",
        "applications:org.kde.dolphin.desktop",
        "preferred://browser",
        "applications:systemsettings.desktop"
    ]);
    tasks.writeConfig("wheelEnabled", "AllTask");
}

function createTopBar() {
    const bar = new Panel;
    bar.screen = 0;
    bar.location = "top";
    bar.alignment = "center";
    bar.floating = true;
    bar.hiding = "autohide";
    bar.lengthMode = "fit";
    bar.opacity = "adaptive";
    bar.height = 34;

    const geom = screenGeometry(0);
    bar.maximumLength = Math.round(geom.width * 0.65);

    const kickoff = bar.addWidget("org.kde.plasma.kickoff");
    kickoff.currentConfigGroup = ["General"];
    kickoff.writeConfig("appNameFormat", 0);

    bar.addWidget("org.kde.plasma.panelspacer");
    bar.addWidget("org.kde.plasma.appmenu");
    bar.addWidget("org.kde.plasma.digitalclock");
    bar.addWidget("org.kde.plasma.panelspacer");
    bar.addWidget("org.kde.plasma.systemtray");
}

getApiVersion(1);
setupDesktop(desktopsForActivity(currentActivity()));
createDock();
createTopBar();
