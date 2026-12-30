import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.qqc2oxygenstyle.private

// Geometry follows Style::menuItemSizeFromContents and Style::drawMenuItemControl
T.MenuItem {
    id: control

    readonly property int marginWidth: 3
    readonly property int itemSpacing: 4
    readonly property int checkBoxSize: 23
    readonly property int arrowSize: 20
    readonly property int smallIconSize: 16

    readonly property Item view: ListView.view
    readonly property bool hasIcon: icon.name !== "" || icon.source.toString() !== ""
    readonly property bool exclusive: autoExclusive || T.ButtonGroup.group?.exclusive === true
        || action?.T.ActionGroup.group?.exclusive === true || OxygenHelper.isInExclusiveGroup(action)

    readonly property int iconColumn: (view?.hasIcons ?? hasIcon) ? smallIconSize + 4 : 0
    readonly property int checkColumn: (view?.hasCheckables ?? checkable) ? checkBoxSize + itemSpacing : 0
    readonly property int textStart: marginWidth + checkColumn + iconColumn + itemSpacing
    readonly property int textEnd: marginWidth + arrowSize + itemSpacing

    readonly property int shortcutWidth: shortcutText.text ? Math.ceil(shortcutText.implicitWidth) : 0
    readonly property int oxygenBaseWidth: textStart + Math.ceil(label.implicitWidth) + (shortcutWidth ? 16 : 0) + textEnd

    // position inside the menu, needed to follow its background gradient
    readonly property real menuY: y + height / 2 + (menu?.topPadding ?? 0)
    readonly property real menuHeight: menu?.height ?? height
    readonly property bool strong: highlighted && enabled && OxygenHelper.menuHighlightMode === "MM_STRONG"
    readonly property color textColor: !enabled ? disabledPalette.windowText
        : strong ? activePalette.highlightedText : activePalette.windowText

    function mirror(x, itemWidth) {
        return mirrored ? width - x - itemWidth : x;
    }

    implicitWidth: oxygenBaseWidth + shortcutWidth
    implicitHeight: Math.max(Math.ceil(label.implicitHeight), checkBoxSize) + 2 * marginWidth
    height: visible ? implicitHeight : 0
    hoverEnabled: true

    Kirigami.MnemonicData.enabled: enabled && visible
    Kirigami.MnemonicData.controlType: Kirigami.MnemonicData.MenuItem
    Kirigami.MnemonicData.label: text

    Shortcut {
        // with an explicit & the control handles it by itself
        enabled: !(RegExp(/\&[^\&]/).test(control.text))
        sequence: control.Kirigami.MnemonicData.sequence
        onActivated: {
            if (control.checkable) {
                control.toggle();
            } else {
                control.clicked();
            }
        }
    }

    SystemPalette { id: activePalette; colorGroup: SystemPalette.Active }
    SystemPalette { id: disabledPalette; colorGroup: SystemPalette.Disabled }

    contentItem: Item {
        Kirigami.Icon {
            visible: control.hasIcon
            x: control.mirror(control.marginWidth + control.checkColumn + (control.iconColumn - width) / 2, width)
            y: Math.round((parent.height - height) / 2)
            width: control.smallIconSize
            height: control.smallIconSize
            source: control.icon.name !== "" ? control.icon.name : control.icon.source
            color: control.icon.color
            selected: control.highlighted && OxygenHelper.menuHighlightMode !== "MM_DARK"
        }

        Text {
            id: label
            x: control.mirrored ? control.width - control.textStart - width : control.textStart
            width: Math.max(0, control.width - control.textStart - control.textEnd
                               - (control.shortcutWidth ? control.shortcutWidth + 16 : 0))
            anchors.verticalCenter: parent.verticalCenter
            text: control.Kirigami.MnemonicData.richTextLabel
            font: control.font
            color: control.textColor
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignLeft
            renderType: Screen.devicePixelRatio % 1 === 0 ? Text.NativeRendering : Text.QtRendering
        }

        Text {
            id: shortcutText
            x: control.mirror(control.width - control.textEnd - width, width)
            anchors.verticalCenter: parent.verticalCenter
            text: shortcut.nativeText
            font: control.font
            color: control.textColor
            renderType: label.renderType

            // only used to format the text: the action itself owns the key binding
            Shortcut {
                id: shortcut
                enabled: false
                sequence: control.action?.shortcut ?? ""
            }
        }
    }

    indicator: OxygenMenuPrimitive {
        x: control.mirror(control.marginWidth, width)
        y: control.marginWidth + Math.floor((control.height - 2 * control.marginWidth - height) / 2) - 1
        width: control.checkBoxSize
        height: control.checkBoxSize
        visible: control.checkable
        primitive: control.exclusive ? OxygenMenuPrimitive.RadioButton : OxygenMenuPrimitive.CheckBox
        checked: control.checked
        hovered: control.hovered
        surfaceHeight: control.menuHeight
        surfaceY: control.menuY - control.height / 2 + y
    }

    arrow: OxygenMenuPrimitive {
        x: control.mirror(control.width - control.marginWidth - width, width)
        y: Math.round((control.height - height) / 2)
        width: control.arrowSize
        height: control.arrowSize
        visible: control.subMenu !== null
        primitive: OxygenMenuPrimitive.Arrow
        mirrored: control.mirrored
        checked: control.highlighted // selects the highlighted text color
    }

    background: OxygenMenuPrimitive {
        primitive: OxygenMenuPrimitive.ItemHighlight
        opacity: control.enabled && (control.highlighted || control.down) ? 1 : 0
        hasSubMenu: control.subMenu !== null
        mirrored: control.mirrored
        surfaceHeight: control.menuHeight
        surfaceY: control.menuY

        Behavior on opacity {
            NumberAnimation { duration: OxygenHelper.menuAnimationDuration }
        }
    }
}

