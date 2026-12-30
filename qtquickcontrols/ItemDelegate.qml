import QtQuick
import org.kde.desktop as Style
import org.kde.kirigami as Kirigami
import org.kde.qqc2oxygenstyle.private

Style.ItemDelegate {
  id: controlRoot
  Kirigami.Theme.colorSet: Kirigami.Theme.Button

  Binding {
    target: Kirigami.Theme
    property: "colorGroup"
    value: SystemPalette.Active
    when: OxygenHelper.useInactiveColor
    restoreMode: Binding.RestoreBindingOrValue
  }

  background: Rectangle {
    id: backgroundItem
    visible: controlRoot.highlighted || controlRoot.down || controlRoot.hovered
    color: Kirigami.Theme.highlightColor
    opacity: controlRoot.highlighted || controlRoot.down ? 1 : 0.3
    radius: Kirigami.Units.cornerRadius
    border.width: 1
    border.color: backgroundItem.color
    gradient: Gradient {
      orientation: Gradient.Vertical
      GradientStop {
        position: 0.0
        color: Qt.lighter(backgroundItem.color, 1.35)
      }
      GradientStop {
        position: 1.0
        color: backgroundItem.color
      }
    }
  }
}
