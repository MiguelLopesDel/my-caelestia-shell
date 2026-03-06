//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QSG_RENDER_LOOP=threaded
//@ pragma Env QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000

import "modules"
import "modules/drawers"
import "modules/background"
import "modules/areapicker"
import "modules/lock"
import "config"
import Quickshell
import QtQuick

ShellRoot {
    Component.onCompleted: {
        console.log("------------------------------------------");
        console.log("Caelestia Shell Starting...");
        console.log("Feature: Dynamic Media Colors - " + (Config.services.dynamicMediaColors ? "ACTIVE ✅" : "DISABLED ❌"));
        console.log("------------------------------------------");
    }

    Background {}
    Drawers {}
    AreaPicker {}
    Lock {
        id: lock
    }

    Shortcuts {}
    BatteryMonitor {}
    IdleMonitors {
        lock: lock
    }
}
