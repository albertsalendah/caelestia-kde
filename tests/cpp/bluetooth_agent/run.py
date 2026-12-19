#!/usr/bin/env python3
"""Drives the real BluetoothAgent (compiled into ./harness) from a fake BlueZ on a private bus.

usage: run.py HARNESS_BINARY
Exits 0 when every check passed; prints one PASS/FAIL line per check.
"""
import asyncio
import os
import subprocess
import sys

from dbus_next import BusType, DBusError, Message, MessageType
from dbus_next.aio import MessageBus
from dbus_next.constants import PropertyAccess
from dbus_next.service import ServiceInterface, dbus_property, method

AGENT_PATH = "/org/caelestia/BluetoothAgent"
KEYBOARD = "/org/bluez/hci0/dev_AA_BB_CC_DD_EE_01"
PHONE = "/org/bluez/hci0/dev_AA_BB_CC_DD_EE_02"
PAIRED_HEADSET = "/org/bluez/hci0/dev_AA_BB_CC_DD_EE_03"
failures = []


def check(name, ok, detail=""):
    print(("PASS: " if ok else "FAIL: ") + name + ("" if ok else f" ({detail})"))
    if not ok:
        failures.append(name)


class AgentManager(ServiceInterface):
    def __init__(self):
        super().__init__("org.bluez.AgentManager1")
        self.calls = []

    @method()
    def RegisterAgent(self, agent: "o", capability: "s"):
        self.calls.append(("RegisterAgent", agent, capability))

    @method()
    def UnregisterAgent(self, agent: "o"):
        self.calls.append(("UnregisterAgent", agent))

    @method()
    def RequestDefaultAgent(self, agent: "o"):
        self.calls.append(("RequestDefaultAgent", agent))


class Device(ServiceInterface):
    def __init__(self, address, alias, icon, paired=False, trusted=False):
        super().__init__("org.bluez.Device1")
        self._address, self._alias, self._icon = address, alias, icon
        self._paired, self._trusted = paired, trusted
        self._connected = False

    @dbus_property(access=PropertyAccess.READ)
    def Address(self) -> "s":
        return self._address

    @dbus_property(access=PropertyAccess.READ)
    def Alias(self) -> "s":
        return self._alias

    @dbus_property(access=PropertyAccess.READ)
    def Icon(self) -> "s":
        return self._icon

    @dbus_property(access=PropertyAccess.READ)
    def Paired(self) -> "b":
        return self._paired

    @dbus_property(access=PropertyAccess.READ)
    def Trusted(self) -> "b":
        return self._trusted

    @dbus_property(access=PropertyAccess.READ)
    def Connected(self) -> "b":
        return self._connected

    def connect(self):
        self._connected = True
        self.emit_properties_changed({"Connected": True})

    def pair(self):
        self._paired = True
        self.emit_properties_changed({"Paired": True})


class FakeBluez:
    def __init__(self, address):
        self.address = address
        self.bus = None
        self.manager = AgentManager()
        self.agent_name = None
        self.devices = {
            KEYBOARD: Device("AA:BB:CC:DD:EE:01", "AK820 5.1-1", "input-keyboard"),
            PHONE: Device("AA:BB:CC:DD:EE:02", "Pixel", "phone"),
            PAIRED_HEADSET: Device("AA:BB:CC:DD:EE:03", "JETE T15", "audio-headset", paired=True),
        }

    async def start(self):
        self.bus = await MessageBus(bus_address=self.address).connect()

        def watch(msg):
            if msg.message_type == MessageType.METHOD_CALL and msg.member == "RegisterAgent":
                self.agent_name = msg.sender

        self.bus.add_message_handler(watch)
        self.bus.export("/org/bluez", self.manager)
        for path, dev in self.devices.items():
            self.bus.export(path, dev)
        await self.bus.request_name("org.bluez")

    async def stop(self):
        await self.bus.release_name("org.bluez")

    def call_agent(self, member, signature, body):
        return self.bus.call(Message(destination=self.agent_name, path=AGENT_PATH, interface="org.bluez.Agent1",
                                     member=member, signature=signature, body=body))


class Harness:
    def __init__(self, binary, address):
        self.binary, self.address = binary, address

    async def start(self):
        env = dict(os.environ, DBUS_SYSTEM_BUS_ADDRESS=self.address)
        self.proc = await asyncio.create_subprocess_exec(
            self.binary, env=env, stdin=asyncio.subprocess.PIPE, stdout=asyncio.subprocess.PIPE)
        self.seen = []
        await self.expect("ready")

    async def expect(self, prefix, timeout=10):
        async def read():
            while True:
                line = (await self.proc.stdout.readline()).decode().strip()
                if not line:
                    raise EOFError("the harness closed its output")
                self.seen.append(line)
                if line.startswith(prefix):
                    return line
        return await asyncio.wait_for(read(), timeout)

    def send(self, text):
        self.proc.stdin.write((text + "\n").encode())

    async def quiet(self, seconds=0.5):
        """True when no line arrives for a while (a request that was not supposed to be raised)."""
        before = len(self.seen)
        try:
            await self.expect("\0never", seconds)
        except (asyncio.TimeoutError, EOFError):
            pass
        return len(self.seen) == before


async def main(binary):
    daemon = subprocess.Popen(["dbus-daemon", "--session", "--nofork", "--print-address=1"],
                              stdout=subprocess.PIPE, text=True)
    address = daemon.stdout.readline().strip()
    bluez = FakeBluez(address)
    harness = Harness(binary, address)
    try:
        await bluez.start()
        await harness.start()
        line = await harness.expect("registered")
        check("the agent registers once BlueZ is on the bus", line == "registered true", line)
        names = [c[0] for c in bluez.manager.calls]
        check("it registers with DisplayYesNo, then asks to be the default",
              bluez.manager.calls[:2] == [("RegisterAgent", AGENT_PATH, "DisplayYesNo"),
                                          ("RequestDefaultAgent", AGENT_PATH)], str(bluez.manager.calls))

        # 1. confirm a passkey: yes
        call = asyncio.ensure_future(bluez.call_agent("RequestConfirmation", "ou", [KEYBOARD, 123456]))
        line = await harness.expect("raised")
        check("a passkey confirmation is raised with the device and the six digits",
              line.endswith("confirm AK820 5.1-1 AA:BB:CC:DD:EE:01 123456") or
              line.split()[2:4] == ["confirm", "AK820"] and line.split()[-1] == "123456", line)
        confirm_id = line.split()[1]
        check("the call stays open until the user answers", not call.done())
        harness.send(f"answer {confirm_id} yes")
        reply = await asyncio.wait_for(call, 5)
        check("yes answers the call with success", reply.message_type == MessageType.METHOD_RETURN, str(reply.error_name))
        await harness.expect("ended")

        # 2. confirm a passkey: no
        call = asyncio.ensure_future(bluez.call_agent("RequestConfirmation", "ou", [KEYBOARD, 7]))
        line = await harness.expect("raised")
        check("a short passkey is padded to six digits", line.split()[-1] == "000007", line)
        harness.send(f"answer {line.split()[1]} no")
        reply = await asyncio.wait_for(call, 5)
        check("no answers with org.bluez.Error.Rejected", reply.error_name == "org.bluez.Error.Rejected", str(reply.error_name))
        await harness.expect("ended")

        # 3. BlueZ cancels a pending question
        call = asyncio.ensure_future(bluez.call_agent("RequestConfirmation", "ou", [PHONE, 111111]))
        await harness.expect("raised")
        await bluez.call_agent("Cancel", "", [])
        line = await harness.expect("ended")
        reply = await asyncio.wait_for(call, 5)
        check("Cancel ends the request and answers it org.bluez.Error.Canceled",
              reply.error_name == "org.bluez.Error.Canceled", str(reply.error_name))

        # 4. a passkey shown for the user to type on the device
        await bluez.call_agent("DisplayPasskey", "ouq", [KEYBOARD, 4242, 0])
        line = await harness.expect("raised")
        check("DisplayPasskey raises a display request with the padded code",
              line.split()[2] == "display" and line.split()[-1] == "004242", line)
        display_id = line.split()[1]
        await bluez.call_agent("DisplayPasskey", "ouq", [KEYBOARD, 4242, 3])
        line = await harness.expect("updated")
        check("the same request is kept while digits are typed", line.split()[1] == display_id, line)
        bluez.devices[KEYBOARD].pair()
        line = await harness.expect("ended")
        check("the shown code goes away when the device is paired", line.split()[1] == display_id, line)

        # 5. a service request: a paired device is let in without a question, a stranger is asked
        reply = await asyncio.wait_for(bluez.call_agent(
            "AuthorizeService", "os", [PAIRED_HEADSET, "0000110b-0000-1000-8000-00805f9b34fb"]), 5)
        check("a paired device is authorized without a prompt", reply.message_type == MessageType.METHOD_RETURN
              and await harness.quiet(), str(reply.error_name))
        call = asyncio.ensure_future(bluez.call_agent("AuthorizeService", "os", [PHONE, "0000110b-0000-1000-8000-00805f9b34fb"]))
        line = await harness.expect("raised")
        check("an unknown device is asked about", line.split()[2] == "service" and "Pixel" in line, line)
        harness.send(f"answer {line.split()[1]} yes")
        reply = await asyncio.wait_for(call, 5)
        check("and Accept lets it in", reply.message_type == MessageType.METHOD_RETURN, str(reply.error_name))
        await harness.expect("ended")

        # 6. a pairing started by the other side
        call = asyncio.ensure_future(bluez.call_agent("RequestAuthorization", "o", [PHONE]))
        line = await harness.expect("raised")
        check("RequestAuthorization raises an authorize request without a code",
              line.split()[2] == "authorize" and line.split()[-1] == "-", line)
        harness.send(f"answer {line.split()[1]} no")
        reply = await asyncio.wait_for(call, 5)
        check("Reject refuses it", reply.error_name == "org.bluez.Error.Rejected", str(reply.error_name))
        await harness.expect("ended")

        # 7. legacy PIN: a keyboard gets a made-up PIN that is shown, anything else 0000
        reply = await asyncio.wait_for(bluez.call_agent("RequestPinCode", "o", [KEYBOARD]), 5)
        pin = reply.body[0] if reply.message_type == MessageType.METHOD_RETURN else ""
        line = await harness.expect("raised")
        check("a keyboard gets a six-digit PIN that is also shown", len(pin) == 6 and pin.isdigit()
              and line.split()[2] == "pin" and line.split()[-1] == pin, f"{pin} / {line}")
        pin_id = line.split()[1]
        reply = await asyncio.wait_for(bluez.call_agent("RequestPinCode", "o", [PHONE]), 5)
        check("another device gets 0000 and no prompt", reply.body == ["0000"] and await harness.quiet(), str(reply.body))
        bluez.devices[KEYBOARD].connect()
        await harness.expect("ended")

        # 8. typing a passkey is not offered
        reply = await asyncio.wait_for(bluez.call_agent("RequestPasskey", "o", [PHONE]), 5)
        check("RequestPasskey is refused cleanly", reply.error_name == "org.bluez.Error.Rejected", str(reply.error_name))

        # 9. bluetoothd goes away and comes back: the agent registers again
        call = asyncio.ensure_future(bluez.call_agent("RequestConfirmation", "ou", [PHONE, 222222]))
        await harness.expect("raised")
        before = len(bluez.manager.calls)
        await bluez.stop()
        await harness.expect("ended")
        line = await harness.expect("registered")
        check("the agent notices BlueZ leaving and drops what was asked", line == "registered false", line)
        await bluez.bus.request_name("org.bluez")
        line = await harness.expect("registered")
        check("and registers again when BlueZ is back", line == "registered true", line)
        # the question that was open when BlueZ left is gone with it: its call just ends
        try:
            await asyncio.wait_for(call, 2)
        except Exception:
            pass
        check("with a fresh RegisterAgent", [c[0] for c in bluez.manager.calls[before:]][:2] == ["RegisterAgent", "RequestDefaultAgent"],
              str(bluez.manager.calls[before:]))
    finally:
        try:
            harness.send("quit")
            await asyncio.wait_for(harness.proc.wait(), 5)
        except Exception:
            harness.proc.kill()
        daemon.kill()
    print(f"{len(failures)} failed" if failures else "all passed")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(asyncio.run(main(sys.argv[1])))
