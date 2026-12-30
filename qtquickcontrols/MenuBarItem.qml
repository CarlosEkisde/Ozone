import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.qqc2oxygenstyle.private

T.MenuBarItem {
    id: control

    readonly property bool open: down || menu?.opened === true

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    horizontalPadding: 10 // MenuBarItem_MarginWidth
    verticalPadding: 6 // MenuBarItem_MarginHeight
    hoverEnabled: true

    Kirigami.MnemonicData.enabled: enabled && visible
    Kirigami.MnemonicData.controlType: Kirigami.MnemonicData.MenuItem
    Kirigami.MnemonicData.label: text

    Shortcut {
        // with an explicit & the control handles it by itself
        enabled: !(RegExp(/\&[^\&]/).test(control.text))
        sequence: control.Kirigami.MnemonicData.sequence
        onActivated: control.clicked()
    }

    SystemPalette { id: activePalette; colorGroup: SystemPalette.Active }
    SystemPalette { id: disabledPalette; colorGroup: SystemPalette.Disabled }

    contentItem: Text {
        text: control.Kirigami.MnemonicData.richTextLabel
        font: control.font
        color: !control.enabled ? disabledPalette.windowText
             : control.open && OxygenHelper.menuHighlightMode === "MM_STRONG" ? activePalette.highlightedText
             : activePalette.windowText
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Screen.devicePixelRatio % 1 === 0 ? Text.NativeRendering : Text.QtRendering
    }

    background: OxygenMenuPrimitive {
        primitive: OxygenMenuPrimitive.MenuBarHighlight
        opacity: control.enabled && (control.highlighted || control.open) ? 1 : 0
        pressed: control.open
        surfaceHeight: control.Window.height
        surfaceY: control.parent ? control.mapToItem(null, 0, control.height / 2).y : 0

        Behavior on opacity {
            NumberAnimation { duration: OxygenHelper.menuAnimationDuration }
        }
    }
}
