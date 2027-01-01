import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

// A button only: it triggers the dock's own "Open or close PunchiMenu" shortcut action.
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    toolTipMainText: "PunchiMenu"
    toolTipSubText: "Open applications"

    function toggle() {
        runner.connectSource("p=/component/org_kde_plasma_punchi_dock_remastered; i=org.kde.kglobalaccel.Component; "
            + "a=$(qdbus6 org.kde.kglobalaccel $p $i.shortcutNames | grep -m1 '^toggle-punchimenu-') && "
            + "qdbus6 org.kde.kglobalaccel $p $i.invokeShortcut \"$a\"")
    }
    Plasmoid.onActivated: toggle()

    P5Support.DataSource {
        id: runner
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            if (data["exit code"] !== 0) console.warn("PunchiMenu logo: could not open the menu", data["stderr"])
        }
    }

    fullRepresentation: MouseArea {
        id: button
        // Keeps maximized windows above the dock, on the monitor this bar is on. To turn it off, set active to false.
        Loader {
            active: button.Window.window !== null && dockScreen !== undefined
            readonly property var dockScreen: Qt.application.screens.find(s => s.name === button.Screen.name)
            sourceComponent: DockSpace { screen: dockScreen; space: 84 }
        }
        BarIcons {}
        implicitWidth: height
        implicitHeight: Kirigami.Units.iconSizes.medium
        hoverEnabled: true
        onClicked: root.toggle()
        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.min(21, parent.width, parent.height); height: width
            source: "cachyos"
            active: parent.containsMouse
        }
    }
}
