// Standalone test for HomeSlotsModel (needs only Qt6 Core + Test).
#include "homeslotsmodel.h"

#include <QAbstractItemModelTester>
#include <QDir>
#include <QFile>
#include <QTemporaryDir>
#include <QtTest>

static void write(const QString &path, const QByteArray &content)
{
    QDir().mkpath(QFileInfo(path).absolutePath());
    QFile f(path);
    QVERIFY(f.open(QIODevice::WriteOnly));
    f.write(content);
}

static QByteArray meta(const QString &id, int order = -1, const QString &script = {})
{
    QString slot = QStringLiteral("{");
    if (order >= 0) slot += QStringLiteral("\"Order\": %1").arg(order);
    if (!script.isEmpty()) slot += QStringLiteral("%1\"MainScript\": \"%2\"").arg(order >= 0 ? QStringLiteral(",") : QString(), script);
    slot += QStringLiteral("}");
    return QStringLiteral("{\"KPlugin\": {\"Id\": \"%1\", \"Name\": \"Name %1\"}, \"X-Bigscreen-HomeSlot\": %2}").arg(id, slot).toUtf8();
}

class Test : public QObject
{
    Q_OBJECT
private Q_SLOTS:
    void emptyAndMissingRoots()
    {
        HomeSlotsModel m(QStringList{QStringLiteral("/nonexistent")});
        QCOMPARE(m.count(), 0);
    }

    void scanOrderAndValidation()
    {
        QTemporaryDir user, system;
        QVERIFY(user.isValid() && system.isValid());
        auto slot = [](const QTemporaryDir &d, const QString &id) { return d.path() + QStringLiteral("/") + id; };
        const QString main = QStringLiteral("/contents/ui/main.qml");

        write(slot(user, QStringLiteral("b.slot")) + main, "Item {}");
        write(slot(user, QStringLiteral("b.slot")) + QStringLiteral("/metadata.json"), meta(QStringLiteral("b.slot"), 20));
        write(slot(user, QStringLiteral("a.slot")) + main, "Item {}");
        write(slot(user, QStringLiteral("a.slot")) + QStringLiteral("/metadata.json"), meta(QStringLiteral("a.slot"), 20));
        // lower order sorts first, default order is 100
        write(slot(system, QStringLiteral("first")) + main, "Item {}");
        write(slot(system, QStringLiteral("first")) + QStringLiteral("/metadata.json"), meta(QStringLiteral("first"), 1));
        write(slot(system, QStringLiteral("last")) + main, "Item {}");
        write(slot(system, QStringLiteral("last")) + QStringLiteral("/metadata.json"), meta(QStringLiteral("last")));
        // duplicate id in the second root loses to the first
        write(slot(system, QStringLiteral("a.slot")) + main, "Item {}");
        write(slot(system, QStringLiteral("a.slot")) + QStringLiteral("/metadata.json"), meta(QStringLiteral("a.slot"), 5));
        // invalid: id mismatch, bad JSON, missing script, script is a directory, script escaping the directory, no metadata
        write(slot(system, QStringLiteral("mismatch")) + main, "Item {}");
        write(slot(system, QStringLiteral("mismatch")) + QStringLiteral("/metadata.json"), meta(QStringLiteral("other")));
        write(slot(system, QStringLiteral("badjson")) + main, "Item {}");
        write(slot(system, QStringLiteral("badjson")) + QStringLiteral("/metadata.json"), "{ nope");
        write(slot(system, QStringLiteral("noscript")) + QStringLiteral("/metadata.json"), meta(QStringLiteral("noscript")));
        QDir().mkpath(slot(system, QStringLiteral("dirscript")) + QStringLiteral("/contents/ui"));
        write(slot(system, QStringLiteral("dirscript")) + QStringLiteral("/metadata.json"), meta(QStringLiteral("dirscript"), -1, QStringLiteral("contents/ui")));
        write(slot(system, QStringLiteral("escape")) + QStringLiteral("/metadata.json"), meta(QStringLiteral("escape"), -1, QStringLiteral("../first/contents/ui/main.qml")));
        QDir().mkpath(slot(system, QStringLiteral("nometa")));
        // empty Name falls back to slot id
        write(slot(system, QStringLiteral("noname")) + main, "Item {}");
        write(slot(system, QStringLiteral("noname")) + QStringLiteral("/metadata.json"),
              QByteArrayLiteral("{\"KPlugin\": {\"Id\": \"noname\", \"Name\": \"\"}, \"X-Bigscreen-HomeSlot\": {\"Order\": 200}}"));

        HomeSlotsModel m(QStringList{user.path(), system.path()});
        QAbstractItemModelTester tester(&m);

        QStringList ids;
        for (int i = 0; i < m.count(); ++i) ids << m.index(i).data(HomeSlotsModel::SlotIdRole).toString();
        // a.slot (order 20, user wins), b.slot (20), first(1), last(100), noname(200)
        QCOMPARE(ids, (QStringList{QStringLiteral("first"), QStringLiteral("a.slot"), QStringLiteral("b.slot"), QStringLiteral("last"), QStringLiteral("noname")}));
        QCOMPARE(m.index(1).data(HomeSlotsModel::OrderRole).toInt(), 20); // user copy, not the order-5 duplicate
        const QUrl url = m.index(1).data(HomeSlotsModel::MainScriptRole).toUrl();
        QVERIFY(url.isLocalFile());
        QVERIFY(url.toLocalFile().startsWith(user.path()));
        QCOMPARE(m.index(1).data(HomeSlotsModel::NameRole).toString(), QStringLiteral("Name a.slot"));
        QCOMPARE(m.index(4).data(HomeSlotsModel::NameRole).toString(), QStringLiteral("noname"));
    }

    void reloadEmitsCount()
    {
        QTemporaryDir d;
        HomeSlotsModel m(QStringList{d.path()});
        QSignalSpy spy(&m, &HomeSlotsModel::countChanged);
        write(d.path() + QStringLiteral("/x/contents/ui/main.qml"), "Item {}");
        write(d.path() + QStringLiteral("/x/metadata.json"), meta(QStringLiteral("x")));
        m.reload();
        QCOMPARE(m.count(), 1);
        QCOMPARE(spy.count(), 1);
        m.reload();
        QCOMPARE(spy.count(), 1); // unchanged count, no signal
    }
};

QTEST_GUILESS_MAIN(Test)
#include "test_homeslotsmodel.moc"
