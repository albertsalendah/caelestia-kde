#pragma once

#include <qdbusabstractadaptor.h>
#include <qdbusmessage.h>
#include <qdbusextratypes.h>
#include <qhash.h>
#include <qobject.h>
#include <qqmlintegration.h>
#include <qstring.h>
#include <qstringlist.h>
#include <qvariant.h>

class QDBusServiceWatcher;
class QTimer;

namespace caelestia::services {

class BluetoothAgent;

// The BlueZ side: org.bluez.Agent1, with every call handed to BluetoothAgent. Replies that wait for the
// user are sent later, so each slot takes the call's message and answers it itself.
class BluetoothAgentAdaptor : public QDBusAbstractAdaptor {
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.bluez.Agent1")

public:
    explicit BluetoothAgentAdaptor(BluetoothAgent* agent);

public Q_SLOTS:
    void Release();
    void RequestPinCode(const QDBusObjectPath& device, const QDBusMessage& message);
    void DisplayPinCode(const QDBusObjectPath& device, const QString& pincode);
    void RequestPasskey(const QDBusObjectPath& device, const QDBusMessage& message);
    void DisplayPasskey(const QDBusObjectPath& device, quint32 passkey, quint16 entered);
    void RequestConfirmation(const QDBusObjectPath& device, quint32 passkey, const QDBusMessage& message);
    void RequestAuthorization(const QDBusObjectPath& device, const QDBusMessage& message);
    void AuthorizeService(const QDBusObjectPath& device, const QString& uuid, const QDBusMessage& message);
    void Cancel();

private:
    BluetoothAgent* m_agent;
};

// The pairing agent of the session. KDE's agent lives in kded6, which this session does not run, and
// BlueZ refuses to pair a device that needs a passkey confirmed when no agent answers ("No agent
// available for request type 2"). The agent registers with BlueZ as the default one and turns each
// question into a request that the shell shows to the user: confirm a passkey, type a code on the
// device, accept a pairing, allow a device to use a service.
class BluetoothAgent : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(bool registered READ registered NOTIFY registeredChanged)

public:
    explicit BluetoothAgent(QObject* parent = nullptr);
    ~BluetoothAgent() override;

    [[nodiscard]] bool registered() const;

    // The user's answer to a "confirm", "authorize" or "service" request.
    Q_INVOKABLE void answer(int requestId, bool accepted);

    // Called by the adaptor.
    void requestPinCode(const QString& devicePath, const QDBusMessage& message);
    void displayCode(const QString& devicePath, const QString& code);
    void rejectPasskey(const QDBusMessage& message);
    void confirm(const QString& devicePath, quint32 passkey, const QDBusMessage& message);
    void authorizePairing(const QString& devicePath, const QDBusMessage& message);
    void authorizeService(const QString& devicePath, const QString& uuid, const QDBusMessage& message);
    void cancelAll();

signals:
    void registeredChanged();
    // kind: "confirm" and "display" and "pin" show a code, "authorize" and "service" have none.
    // "confirm", "authorize" and "service" wait for answer(); the others end by themselves.
    void requestRaised(int requestId, const QString& kind, const QString& deviceName, const QString& deviceAddress,
        const QString& code);
    void requestUpdated(int requestId, const QString& code);
    void requestEnded(int requestId);

private slots:
    void onDeviceChanged(const QDBusMessage& message);

private:
    struct Request {
        QString kind;
        QString devicePath;
        QDBusMessage message;
        bool waiting = false;
    };

    struct DeviceInfo {
        QString name;
        QString address;
        QString icon;
        bool paired = false;
        bool trusted = false;
    };

    static QString formatPasskey(quint32 passkey);
    [[nodiscard]] DeviceInfo deviceInfo(const QString& devicePath) const;
    int raise(const QString& kind, const QString& devicePath, const QString& code, const QDBusMessage& message,
        bool waiting);
    void endRequest(int requestId, bool sendRejection);
    void watchDevice(const QString& devicePath);
    void tryRegister();
    void setRegistered(bool registered);

    QString m_objectPath;
    QHash<int, Request> m_requests;
    int m_nextId = 1;
    bool m_registered = false;
    bool m_registering = false;
    QDBusServiceWatcher* m_watcher = nullptr;
    QStringList m_watchedDevices;
};

} // namespace caelestia::services
