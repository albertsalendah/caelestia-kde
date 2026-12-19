#include "bluetoothagent.hpp"

#include <qdbusconnection.h>
#include <qdbusconnectioninterface.h>
#include <qdbusinterface.h>
#include <qdbuspendingcall.h>
#include <qdbuspendingreply.h>
#include <qdbusreply.h>
#include <qdbusservicewatcher.h>
#include <qloggingcategory.h>
#include <qrandom.h>
#include <qtimer.h>

namespace caelestia::services {

using namespace Qt::StringLiterals;

namespace {

Q_LOGGING_CATEGORY(lcBtAgent, "caelestia.services.bluetoothagent", QtWarningMsg)

constexpr auto bluezService = "org.bluez";
constexpr auto agentCapability = "DisplayYesNo";
constexpr auto rejectedError = "org.bluez.Error.Rejected";
constexpr auto canceledError = "org.bluez.Error.Canceled";

// How long a code stays on screen when BlueZ never says it is done with it: BlueZ gives a pairing about a
// minute, and a finished pairing ends the request earlier through the device's own signal.
constexpr int displayTimeoutMs = 90000;

QDBusConnection bus() {
    return QDBusConnection::systemBus();
}

void reply(const QDBusMessage& message) {
    bus().send(message.createReply());
}

void reject(const QDBusMessage& message, const QString& text = u"Rejected by the user"_s) {
    bus().send(message.createErrorReply(QString::fromLatin1(rejectedError), text));
}

} // namespace

// --------------------------------------------------------------------------------
// BluetoothAgentAdaptor
// --------------------------------------------------------------------------------

BluetoothAgentAdaptor::BluetoothAgentAdaptor(BluetoothAgent* agent)
    : QDBusAbstractAdaptor(agent)
    , m_agent(agent) {}

void BluetoothAgentAdaptor::Release() {
    // BlueZ is going away or dropped the agent: whatever was asked will not be answered.
    m_agent->cancelAll();
}

void BluetoothAgentAdaptor::RequestPinCode(const QDBusObjectPath& device, const QDBusMessage& message) {
    message.setDelayedReply(true);
    m_agent->requestPinCode(device.path(), message);
}

void BluetoothAgentAdaptor::DisplayPinCode(const QDBusObjectPath& device, const QString& pincode) {
    m_agent->displayCode(device.path(), pincode);
}

void BluetoothAgentAdaptor::RequestPasskey(const QDBusObjectPath& device, const QDBusMessage& message) {
    Q_UNUSED(device);
    // Typing the passkey a device shows on its own screen needs a keyboard prompt that this agent does
    // not offer: it announces DisplayYesNo, so BlueZ should not ask. Refuse cleanly if it does.
    message.setDelayedReply(true);
    m_agent->rejectPasskey(message);
}

void BluetoothAgentAdaptor::DisplayPasskey(const QDBusObjectPath& device, quint32 passkey, quint16 entered) {
    Q_UNUSED(entered);
    m_agent->displayCode(device.path(), QString::number(passkey).rightJustified(6, u'0'));
}

void BluetoothAgentAdaptor::RequestConfirmation(
    const QDBusObjectPath& device, quint32 passkey, const QDBusMessage& message) {
    message.setDelayedReply(true);
    m_agent->confirm(device.path(), passkey, message);
}

void BluetoothAgentAdaptor::RequestAuthorization(const QDBusObjectPath& device, const QDBusMessage& message) {
    message.setDelayedReply(true);
    m_agent->authorizePairing(device.path(), message);
}

void BluetoothAgentAdaptor::AuthorizeService(
    const QDBusObjectPath& device, const QString& uuid, const QDBusMessage& message) {
    message.setDelayedReply(true);
    m_agent->authorizeService(device.path(), uuid, message);
}

void BluetoothAgentAdaptor::Cancel() {
    m_agent->cancelAll();
}

// --------------------------------------------------------------------------------
// BluetoothAgent
// --------------------------------------------------------------------------------

BluetoothAgent::BluetoothAgent(QObject* parent)
    : QObject(parent)
    , m_objectPath(u"/org/caelestia/BluetoothAgent"_s) {
    if (!bus().isConnected()) {
        qCWarning(lcBtAgent) << "no system bus: the Bluetooth pairing agent is off";
        return;
    }

    new BluetoothAgentAdaptor(this);
    if (!bus().registerObject(m_objectPath, this)) {
        qCWarning(lcBtAgent) << "could not export the agent object" << bus().lastError().message();
        return;
    }

    // bluetoothd can start after the shell and can restart under it; a new owner has forgotten the agent.
    m_watcher = new QDBusServiceWatcher(
        QString::fromLatin1(bluezService), bus(), QDBusServiceWatcher::WatchForOwnerChange, this);
    connect(m_watcher, &QDBusServiceWatcher::serviceOwnerChanged, this,
        [this](const QString&, const QString&, const QString& newOwner) {
            if (newOwner.isEmpty()) {
                cancelAll();
                setRegistered(false);
            } else {
                tryRegister();
            }
        });

    tryRegister();
}

BluetoothAgent::~BluetoothAgent() {
    if (m_registered) {
        QDBusMessage msg = QDBusMessage::createMethodCall(
            QString::fromLatin1(bluezService), u"/org/bluez"_s, u"org.bluez.AgentManager1"_s, u"UnregisterAgent"_s);
        msg << QVariant::fromValue(QDBusObjectPath(m_objectPath));
        bus().call(msg, QDBus::NoBlock);
    }
    for (auto it = m_requests.cbegin(); it != m_requests.cend(); ++it) {
        if (it->waiting)
            reject(it->message, u"The shell is closing"_s);
    }
}

bool BluetoothAgent::registered() const {
    return m_registered;
}

void BluetoothAgent::setRegistered(bool registered) {
    if (m_registered == registered)
        return;
    m_registered = registered;
    emit registeredChanged();
}

void BluetoothAgent::tryRegister() {
    if (m_registering || !bus().interface() || !bus().interface()->isServiceRegistered(QString::fromLatin1(bluezService)))
        return;
    m_registering = true;

    QDBusMessage msg = QDBusMessage::createMethodCall(
        QString::fromLatin1(bluezService), u"/org/bluez"_s, u"org.bluez.AgentManager1"_s, u"RegisterAgent"_s);
    msg << QVariant::fromValue(QDBusObjectPath(m_objectPath)) << QString::fromLatin1(agentCapability);

    auto* watcher = new QDBusPendingCallWatcher(bus().asyncCall(msg), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this](QDBusPendingCallWatcher* w) {
        w->deleteLater();
        const QDBusPendingReply<> registerReply = *w;
        // "AlreadyExists" means an earlier registration of ours is still on record: go on and ask to be the default.
        if (registerReply.isError() && registerReply.error().name() != u"org.bluez.Error.AlreadyExists"_s) {
            qCWarning(lcBtAgent) << "RegisterAgent failed:" << registerReply.error().message();
            m_registering = false;
            return;
        }

        QDBusMessage defaultMsg = QDBusMessage::createMethodCall(QString::fromLatin1(bluezService), u"/org/bluez"_s,
            u"org.bluez.AgentManager1"_s, u"RequestDefaultAgent"_s);
        defaultMsg << QVariant::fromValue(QDBusObjectPath(m_objectPath));
        auto* defaultWatcher = new QDBusPendingCallWatcher(bus().asyncCall(defaultMsg), this);
        connect(defaultWatcher, &QDBusPendingCallWatcher::finished, this, [this](QDBusPendingCallWatcher* dw) {
            dw->deleteLater();
            const QDBusPendingReply<> defaultReply = *dw;
            m_registering = false;
            if (defaultReply.isError()) {
                qCWarning(lcBtAgent) << "RequestDefaultAgent failed:" << defaultReply.error().message();
                return;
            }
            setRegistered(true);
        });
    });
}

QString BluetoothAgent::formatPasskey(quint32 passkey) {
    return QString::number(passkey).rightJustified(6, u'0');
}

BluetoothAgent::DeviceInfo BluetoothAgent::deviceInfo(const QString& devicePath) const {
    DeviceInfo info;
    QDBusInterface props(QString::fromLatin1(bluezService), devicePath, u"org.freedesktop.DBus.Properties"_s, bus());
    props.setTimeout(2000);
    QDBusReply<QVariantMap> all = props.call(u"GetAll"_s, u"org.bluez.Device1"_s);
    if (all.isValid()) {
        const QVariantMap map = all.value();
        info.address = map.value(u"Address"_s).toString();
        info.name = map.value(u"Alias"_s).toString();
        if (info.name.isEmpty())
            info.name = map.value(u"Name"_s).toString();
        info.icon = map.value(u"Icon"_s).toString();
        info.paired = map.value(u"Paired"_s).toBool();
        info.trusted = map.value(u"Trusted"_s).toBool();
    }
    if (info.name.isEmpty())
        info.name = info.address;
    if (info.name.isEmpty())
        info.name = u"A Bluetooth device"_s;
    return info;
}

int BluetoothAgent::raise(
    const QString& kind, const QString& devicePath, const QString& code, const QDBusMessage& message, bool waiting) {
    const int id = m_nextId++;
    m_requests.insert(id, { kind, devicePath, message, waiting });

    const DeviceInfo info = deviceInfo(devicePath);
    emit requestRaised(id, kind, info.name, info.address, code);

    if (!waiting) {
        // A code that is only shown has nobody to answer for it: it goes when the device is paired, when
        // BlueZ cancels, or at the latest after the time BlueZ gives a pairing.
        watchDevice(devicePath);
        QTimer::singleShot(displayTimeoutMs, this, [this, id]() { endRequest(id, false); });
    }
    return id;
}

void BluetoothAgent::watchDevice(const QString& devicePath) {
    if (m_watchedDevices.contains(devicePath))
        return;
    m_watchedDevices.append(devicePath);
    bus().connect(QString::fromLatin1(bluezService), devicePath, u"org.freedesktop.DBus.Properties"_s,
        u"PropertiesChanged"_s, this, SLOT(onDeviceChanged(QDBusMessage)));
}

void BluetoothAgent::onDeviceChanged(const QDBusMessage& message) {
    const auto args = message.arguments();
    if (args.size() < 2 || args.at(0).toString() != u"org.bluez.Device1"_s)
        return;

    const QVariantMap changed = qdbus_cast<QVariantMap>(args.at(1));
    const bool done = changed.value(u"Paired"_s).toBool() || changed.value(u"Connected"_s).toBool();
    if (!done)
        return;

    const QString path = message.path();
    const auto ids = m_requests.keys();
    for (const int id : ids) {
        const auto it = m_requests.constFind(id);
        if (it != m_requests.constEnd() && !it->waiting && it->devicePath == path)
            endRequest(id, false);
    }
}

void BluetoothAgent::endRequest(int requestId, bool sendRejection) {
    const auto it = m_requests.find(requestId);
    if (it == m_requests.end())
        return;

    const Request request = *it;
    m_requests.erase(it);
    if (request.waiting && sendRejection)
        bus().send(request.message.createErrorReply(QString::fromLatin1(canceledError), u"Canceled"_s));
    emit requestEnded(requestId);
}

void BluetoothAgent::answer(int requestId, bool accepted) {
    const auto it = m_requests.find(requestId);
    if (it == m_requests.end() || !it->waiting)
        return;

    const Request request = *it;
    m_requests.erase(it);
    if (accepted)
        reply(request.message);
    else
        reject(request.message);
    emit requestEnded(requestId);
}

void BluetoothAgent::cancelAll() {
    const auto ids = m_requests.keys();
    for (const int id : ids)
        endRequest(id, true);
}

void BluetoothAgent::requestPinCode(const QString& devicePath, const QDBusMessage& message) {
    const DeviceInfo info = deviceInfo(devicePath);

    // Old devices pair with a PIN that one side makes up and the other types. A keyboard has nothing to show
    // it on, so the PIN is made here, shown, and typed on the keyboard; everything else takes the usual 0000.
    if (info.icon != u"input-keyboard"_s) {
        bus().send(message.createReply(QVariant(u"0000"_s)));
        return;
    }

    const QString pin = QString::number(QRandomGenerator::system()->bounded(1000000u)).rightJustified(6, u'0');
    bus().send(message.createReply(QVariant(pin)));
    raise(u"pin"_s, devicePath, pin, message, false);
}

void BluetoothAgent::displayCode(const QString& devicePath, const QString& code) {
    // The passkey comes with every digit typed so far; the same request is kept and its code refreshed.
    for (auto it = m_requests.cbegin(); it != m_requests.cend(); ++it) {
        if (it->devicePath == devicePath && it->kind == u"display"_s && !it->waiting) {
            emit requestUpdated(it.key(), code);
            return;
        }
    }
    raise(u"display"_s, devicePath, code, QDBusMessage(), false);
}

void BluetoothAgent::rejectPasskey(const QDBusMessage& message) {
    reject(message, u"This agent cannot type a passkey"_s);
}

void BluetoothAgent::confirm(const QString& devicePath, quint32 passkey, const QDBusMessage& message) {
    raise(u"confirm"_s, devicePath, formatPasskey(passkey), message, true);
}

void BluetoothAgent::authorizePairing(const QString& devicePath, const QDBusMessage& message) {
    raise(u"authorize"_s, devicePath, QString(), message, true);
}

void BluetoothAgent::authorizeService(const QString& devicePath, const QString& uuid, const QDBusMessage& message) {
    // A device that was paired on purpose may use its services again without being asked each time: a headset
    // or keyboard that reconnects by itself must keep doing so. Only a device we know nothing about is asked.
    const DeviceInfo info = deviceInfo(devicePath);
    if (info.paired || info.trusted) {
        reply(message);
        return;
    }
    raise(u"service"_s, devicePath, uuid, message, true);
}

} // namespace caelestia::services
