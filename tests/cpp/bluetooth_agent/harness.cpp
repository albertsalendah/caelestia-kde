// Runs the real BluetoothAgent (shell/plugin/src/Caelestia/Services/bluetoothagent.cpp) on the bus named by
// DBUS_SYSTEM_BUS_ADDRESS and talks to the test over stdin/stdout, one line each way:
//   out: "registered true|false", "raised ID KIND NAME ADDRESS CODE", "updated ID CODE", "ended ID"
//   in:  "answer ID yes|no", "quit"
#include "bluetoothagent.hpp"

#include <qcoreapplication.h>
#include <qsocketnotifier.h>
#include <qtextstream.h>

#include <cstdio>
#include <unistd.h>

using caelestia::services::BluetoothAgent;

static void out(const QString& line) {
    QTextStream(stdout) << line << "\n";
    fflush(stdout);
}

int main(int argc, char** argv) {
    QCoreApplication app(argc, argv);
    BluetoothAgent agent;

    QObject::connect(&agent, &BluetoothAgent::registeredChanged, [&agent]() {
        out(QStringLiteral("registered %1").arg(agent.registered() ? "true" : "false"));
    });
    QObject::connect(&agent, &BluetoothAgent::requestRaised,
        [](int id, const QString& kind, const QString& name, const QString& address, const QString& code) {
            out(QStringLiteral("raised %1 %2 %3 %4 %5").arg(id).arg(kind, name.isEmpty() ? "-" : name,
                address.isEmpty() ? "-" : address, code.isEmpty() ? "-" : code));
        });
    QObject::connect(&agent, &BluetoothAgent::requestUpdated,
        [](int id, const QString& code) { out(QStringLiteral("updated %1 %2").arg(id).arg(code)); });
    QObject::connect(&agent, &BluetoothAgent::requestEnded, [](int id) { out(QStringLiteral("ended %1").arg(id)); });

    QSocketNotifier notifier(STDIN_FILENO, QSocketNotifier::Read);
    static QTextStream in(stdin);
    QObject::connect(&notifier, &QSocketNotifier::activated, [&app, &agent]() {
        const QString line = in.readLine();
        if (line.isNull() || line == QLatin1String("quit")) {
            app.quit();
            return;
        }
        const QStringList parts = line.split(u' ');
        if (parts.size() == 3 && parts.at(0) == QLatin1String("answer"))
            agent.answer(parts.at(1).toInt(), parts.at(2) == QLatin1String("yes"));
    });

    out(QStringLiteral("ready"));
    return app.exec();
}
