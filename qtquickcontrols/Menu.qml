import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.qqc2oxygenstyle.private

T.Menu {
    id: control

    z: Kirigami.OverlayZStacking.z

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)

    margins: 0
    padding: 2 // PM_MenuPanelWidth
    overlap: 2

    delegate: MenuItem {}

    contentItem: ListView {
        id: listview

        readonly property var items: Array.from(contentItem.children)
        readonly property bool hasCheckables: items.some(item => item.checkable === true)
        readonly property bool hasIcons: items.some(item => item.hasIcon === true)

        implicitWidth: items.reduce((width, item) => Math.max(width, item.oxygenBaseWidth ?? item.implicitWidth), 1)
                       + items.reduce((width, item) => Math.max(width, item.shortcutWidth ?? 0), 0)
        implicitHeight: Math.max(1, contentHeight)

        model: control.contentModel
        currentIndex: control.currentIndex
        interactive: Window.window ? contentHeight + control.topPadding + control.bottomPadding > Window.window.height : false
        clip: true
        keyNavigationEnabled: true
        keyNavigationWraps: true

        T.ScrollBar.vertical: ScrollBar {}

        Connections {
            target: listview.currentItem
            ignoreUnknownSignals: true

            function onHoveredChanged() {
                const item = listview.currentItem;
                if (item instanceof T.MenuItem && item.highlighted && !item.subMenu && !item.hovered) {
                    control.currentIndex = -1;
                }
            }
        }
    }

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: OxygenHelper.menuAnimationDuration }
    }

    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: OxygenHelper.menuAnimationDuration }
    }

    background: Kirigami.ShadowedRectangle {
        radius: 4
        color: "transparent"
        shadow.yOffset: 2
        shadow.color: Qt.rgba(0, 0, 0, 0.3)
        shadow.size: 8

        OxygenMenuPrimitive {
            anchors.fill: parent
            primitive: OxygenMenuPrimitive.Panel
        }
    }
}
