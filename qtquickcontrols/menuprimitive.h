#pragma once
#include <QPalette>
#include <QQuickPaintedItem>
#include <qqml.h>

class OxygenMenuPrimitive : public QQuickPaintedItem
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(Primitive primitive MEMBER _primitive NOTIFY changed)
    // height of the whole menu/window
    Q_PROPERTY(qreal surfaceHeight MEMBER _surfaceHeight NOTIFY changed)
    // vertical center of the item inside it
    Q_PROPERTY(qreal surfaceY MEMBER _surfaceY NOTIFY changed)
    Q_PROPERTY(bool checked MEMBER _checked NOTIFY changed)
    Q_PROPERTY(bool hovered MEMBER _hovered NOTIFY changed)
    Q_PROPERTY(bool pressed MEMBER _pressed NOTIFY changed)
    Q_PROPERTY(bool hasSubMenu MEMBER _hasSubMenu NOTIFY changed)
    Q_PROPERTY(bool mirrored MEMBER _mirrored NOTIFY changed)

public:
    enum Primitive {
        Panel,
        ItemHighlight,
        MenuBarHighlight,
        Separator,
        Arrow,
        CheckBox,
        RadioButton,
    };
    Q_ENUM(Primitive)

    explicit OxygenMenuPrimitive(QQuickItem *parent = nullptr);

    void paint(QPainter *painter) override;

signals:
    void changed();

protected:
    void itemChange(ItemChange change, const ItemChangeData &data) override;
    bool eventFilter(QObject *object, QEvent *event) override;

private:
    Primitive _primitive = Panel;
    qreal _surfaceHeight = 0;
    qreal _surfaceY = 0;
    bool _checked = false;
    bool _hovered = false;
    bool _pressed = false;
    bool _hasSubMenu = false;
    bool _mirrored = false;
};
