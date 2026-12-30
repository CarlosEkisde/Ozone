import QtQuick
import QtQuick.Templates as T
import org.kde.qqc2oxygenstyle.private

T.MenuSeparator {
    id: control

    implicitWidth: implicitContentWidth
    implicitHeight: visible ? implicitContentHeight : 0
    width: parent?.width
    padding: 0
    focusPolicy: Qt.NoFocus

    contentItem: OxygenMenuPrimitive {
        implicitWidth: 1
        implicitHeight: 7
        primitive: OxygenMenuPrimitive.Separator
        surfaceHeight: (control.ListView.view?.height ?? 0) + 4
        surfaceY: control.y + control.height / 2 + 2
    }
}
