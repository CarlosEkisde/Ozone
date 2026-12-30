#include "helper.h"
#include <KConfigGroup>

OxygenHelper::OxygenHelper(QObject *parent)
    : QObject(parent)
{
    _config = KSharedConfig::openConfig(QStringLiteral("oxygenrc"));
    _helper.reset(new Oxygen::Helper(_config));
}

bool OxygenHelper::useBackgroundGradient() const
{
    return _config->group("Common").readEntry("UseBackgroundGradient", true);
}

bool OxygenHelper::useInactiveColor() const
{
    return _config->group("Common").readEntry("UseInactiveColor", true);
}

QString OxygenHelper::menuHighlightMode() const
{
    return _config->group("Style").readEntry("MenuHighlightMode", "MM_DARK");
}

int OxygenHelper::menuAnimationDuration() const
{
    const auto group = _config->group("Style");
    if (!group.readEntry("AnimationsEnabled", true) || group.readEntry("MenuAnimationType", "ME_FADE") == "ME_NONE")
        return 0;
    return group.readEntry("MenuAnimationsDuration", 150);
}

bool OxygenHelper::isInExclusiveGroup(const QObject *action) const
{
    const QObject *group = action ? action->parent() : nullptr;
    return group && group->inherits("QQuickActionGroup") && group->property("exclusive").toBool();
}

void OxygenHelper::renderWindowBackground(QPainter *painter, const QRectF &clipRect, const QRectF &windowRect, const QColor &color)
{
    _helper->renderWindowBackground(painter, clipRect, windowRect, color, -20);
}
