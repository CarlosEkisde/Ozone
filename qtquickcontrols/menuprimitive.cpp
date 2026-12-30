#include "menuprimitive.h"
#include "../kstyle/oxygenstylehelper.h"

#include <KColorUtils>
#include <KConfigGroup>
#include <QGuiApplication>
#include <QPainter>
#include <QPainterPath>

static Oxygen::StyleHelper &styleHelper()
{
    // pixmap caches must not outlive QGuiApplication destruction
    static auto helper = new Oxygen::StyleHelper(KSharedConfig::openConfig(QStringLiteral("oxygenrc")));
    return *helper;
}

static QString highlightMode()
{
    return KSharedConfig::openConfig(QStringLiteral("oxygenrc"))->group(QStringLiteral("Style")).readEntry("MenuHighlightMode", "MM_DARK");
}

OxygenMenuPrimitive::OxygenMenuPrimitive(QQuickItem *parent)
    : QQuickPaintedItem(parent)
{
    connect(this, &OxygenMenuPrimitive::changed, this, [this]() {
        update();
    });
    connect(this, &QQuickItem::enabledChanged, this, [this]() {
        update();
    });
    qGuiApp->installEventFilter(this);
}

bool OxygenMenuPrimitive::eventFilter(QObject *object, QEvent *event)
{
    if (object == qGuiApp && event->type() == QEvent::ApplicationPaletteChange)
        update();
    return QQuickPaintedItem::eventFilter(object, event);
}

void OxygenMenuPrimitive::itemChange(ItemChange change, const ItemChangeData &data)
{
    if (change == ItemVisibleHasChanged && data.boolValue)
        update();
    QQuickPaintedItem::itemChange(change, data);
}

void OxygenMenuPrimitive::paint(QPainter *painter)
{
    auto &helper = styleHelper();
    QPalette palette = QGuiApplication::palette();
    palette.setCurrentColorGroup(isEnabled() ? QPalette::Active : QPalette::Disabled);
    const QColor window = palette.color(QPalette::Window);
    const QRect rect = boundingRect().toAlignedRect();
    const int height = qMax(1, qRound(_surfaceHeight));
    const int y = qRound(_surfaceY);

    painter->setRenderHint(QPainter::Antialiasing);

    switch (_primitive) {
    case Panel: {
        // see Style::drawPanelMenuPrimitive and StyleHelper::renderMenuBackground
        painter->save();
        painter->setCompositionMode(QPainter::CompositionMode_Source);
        helper.roundCorner(window).render(rect, painter);
        painter->setCompositionMode(QPainter::CompositionMode_SourceOver);
        painter->setClipPath(helper.roundedPath(rect.adjusted(1, 1, -1, -1)), Qt::IntersectClip);

        const int splitY = qMin(200, 3 * rect.height() / 4);
        if (splitY > 0)
            painter->drawTiledPixmap(QRect(0, 0, rect.width(), splitY), helper.verticalGradient(window, splitY));
        painter->fillRect(QRect(0, splitY, rect.width(), rect.height() - splitY), helper.backgroundBottomColor(window));
        painter->restore();

        helper.drawFloatFrame(painter, rect, window, false);
        break;
    }

    case ItemHighlight: {
        // see Style::renderMenuItemRect
        const QString mode = highlightMode();
        QColor color = helper.menuBackgroundColor(helper.calcMidColor(window), height, y);
        if (mode == QLatin1String("MM_STRONG"))
            color = palette.color(QPalette::Highlight);
        else if (mode == QLatin1String("MM_SUBTLE"))
            color = KColorUtils::mix(color, KColorUtils::tint(color, palette.color(QPalette::Highlight), 0.6));

        if (_hasSubMenu) {
            painter->setPen(Qt::NoPen);
            painter->setBrush(color);
            helper.fillHole(*painter, rect);
        }
        helper.holeFlat(color, 0).render(rect.adjusted(1, 2, -2, -1), painter, Oxygen::TileSet::Full);

        if (_hasSubMenu) {
            // fade out towards the arrow
            const int fade = qMin(40, rect.width());
            const qreal from = _mirrored ? fade : rect.width() - fade;
            const qreal to = _mirrored ? 4 : rect.width() - 4;
            QLinearGradient gradient(from, 0, to, 0);
            gradient.setColorAt(0, Qt::black);
            gradient.setColorAt(1, Qt::transparent);
            painter->setCompositionMode(QPainter::CompositionMode_DestinationIn);
            painter->fillRect(QRectF(_mirrored ? 0 : from, 0, fade, rect.height()), gradient);
        }
        break;
    }

    case MenuBarHighlight: {
        // see Style::drawMenuBarItemControl
        const QString mode = highlightMode();
        QColor color = helper.calcMidColor(window);
        if (mode == QLatin1String("MM_DARK")) {
            color = helper.backgroundColor(color, height, y);
        } else {
            const QColor accent = _pressed ? palette.color(QPalette::Highlight) : helper.hoverColor(palette);
            if (mode == QLatin1String("MM_STRONG"))
                color = _pressed ? accent : KColorUtils::tint(color, accent);
            else
                color = KColorUtils::mix(color, KColorUtils::tint(color, accent, _pressed ? 0.6 : 1.0));
        }
        helper.holeFlat(color, 0).render(rect.adjusted(1, 1, -1, -1), painter, Oxygen::TileSet::Full);
        break;
    }

    case Separator:
        helper.drawSeparator(painter, rect, helper.menuBackgroundColor(window, height, y), Qt::Horizontal);
        break;

    case Arrow: {
        QPolygonF arrow;
        const qreal direction = _mirrored ? -1 : 1;
        arrow << QPointF(-2 * direction, -3.5) << QPointF(2 * direction, 0) << QPointF(-2 * direction, 3.5);
        const bool highlighted = _checked && highlightMode() == QLatin1String("MM_STRONG");
        const QColor text = palette.color(highlighted ? QPalette::HighlightedText : QPalette::WindowText);

        painter->translate(boundingRect().center());
        painter->translate(0, 1);
        painter->setPen(QPen(helper.calcLightColor(window), 1.6, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin));
        painter->drawPolyline(arrow);
        painter->translate(0, -1);
        painter->setPen(QPen(helper.decoColor(window, text), 1.6, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin));
        painter->drawPolyline(arrow);
        break;
    }

    case CheckBox: {
        // see Style::renderCheckBox, always sunken inside menus
        const QColor background = helper.menuBackgroundColor(window, height, y);
        helper.holeFlat(background, 0, false).render(rect.adjusted(1, 1, -1, -1), painter, Oxygen::TileSet::Full);
        if (!_checked)
            break;

        const QPolygonF mark({QPointF(5, -2), QPointF(-1, 5), QPointF(-4, 2)});
        painter->translate(QRectF(rect).center());
        painter->translate(0, 1);
        painter->setPen(QPen(helper.calcLightColor(background), 2, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin));
        painter->drawPolyline(mark);
        painter->translate(0, -1);
        painter->setPen(QPen(helper.decoColor(background, palette.color(QPalette::WindowText)), 2, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin));
        painter->drawPolyline(mark);
        break;
    }

    case RadioButton: {
        // see Style::renderRadioButton
        const QColor button = palette.color(QPalette::Button);
        const QColor glow = helper.buttonGlowColor(palette, _hovered ? Oxygen::Hover : Oxygen::StyleOptions(), -1, Oxygen::AnimationNone);
        const QPixmap slab = helper.roundSlab(button, glow, 0);
        const QSizeF size = slab.size() / slab.devicePixelRatio();
        const QRectF slabRect(QPointF((rect.width() - size.width()) / 2, (rect.height() - size.height()) / 2), size);
        painter->drawPixmap(slabRect.topLeft(), slab);
        if (!_checked)
            break;

        const qreal radius = 2.6;
        const QPointF center = slabRect.center();
        painter->setPen(Qt::NoPen);
        painter->setBrush(helper.calcLightColor(button));
        painter->drawEllipse(center + QPointF(0, radius / 2), radius, radius);
        painter->setBrush(helper.decoColor(button, palette.color(QPalette::ButtonText)));
        painter->drawEllipse(center, radius, radius);
        break;
    }
    }
}
