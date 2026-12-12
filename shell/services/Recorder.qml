pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.utils

Singleton {
    id: root

    readonly property string recordBin: Paths.bin("caelestia-record")

    readonly property alias running: props.running
    readonly property alias paused: props.paused
    readonly property alias elapsed: props.elapsed
    readonly property bool probing: running || needsStart || needsStop || needsPause || _starting
    // Claimed by UI that is showing the recorder state, so the probe can poll
    // quickly while someone is watching it and slowly when nobody is.
    property int refCount: 0
    property bool needsStart
    property list<string> startArgs
    property bool needsStop
    property bool needsPause
    // A start can block on a region selection before the recorder exists, so
    // keep the probe quick until it appears or the selection is abandoned.
    property bool _starting: false

    function start(extraArgs = []): void {
        needsStart = true;
        startArgs = extraArgs;
        _starting = true;
        startGrace.restart();
        checkProc.running = true;
    }

    function startGif(): void {
        needsStart = true;
        startArgs = ["--gif"];
        _starting = true;
        startGrace.restart();
        checkProc.running = true;
    }

    function stop(): void {
        needsStop = true;
        checkProc.running = true;
    }

    function togglePause(): void {
        needsPause = true;
        checkProc.running = true;
    }

    function launchSpectacle(): void {
        Launch.exec(["spectacle", "-R", "r"]);
    }

    // Forces a fresh probe of gpu-screen-recorder; `running` updates on exit.
    function probeRecording(): void {
        if (!checkProc.running) checkProc.running = true;
    }

    PersistentProperties {
        id: props

        property bool running: false
        property bool paused: false
        property real elapsed: 0

        reloadableId: "recorder"
    }

    property bool _wasRunning: false

    Process {
        id: checkProc

        command: ["pidof", "gpu-screen-recorder"]
        onExited: code => { // qmllint disable signal-handler-parameters
            let isRunning = (code === 0);

            if (isRunning && !root._wasRunning) {
                props.elapsed = 0;
                props.paused = false;
            }

            if (root._starting && isRunning) {
                root._starting = false;
                startGrace.stop();
            }

            root._wasRunning = isRunning;
            props.running = isRunning;

            if (isRunning) {
                if (root.needsStop) {
                    Launch.exec([root.recordBin, "--stop"]);
                    props.running = false;
                    props.paused = false;
                    root._starting = false;
                    startGrace.stop();
                    probeSoon.restart();
                } else if (root.needsPause) {
                    Launch.exec([root.recordBin, "--pause"]);
                    props.paused = !props.paused;
                }
            } else if (root.needsStart) {
                Launch.exec([root.recordBin, ...root.startArgs]);
            }

            root.needsStart = false;
            root.needsStop = false;
            root.needsPause = false;
        }
    }

    Timer {
        // Half a second while something is waiting on the answer: the state
        // changing under the pointer. Ten seconds is enough to notice a recording
        // started or stopped outside the shell, and costs one `pidof` per tick.
        interval: root.probing || root.refCount > 0 ? 500 : 10000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: {
            if (!checkProc.running) {
                checkProc.running = true;
            }
        }
    }

    // After a stop there is nothing left to poll quickly for; check once the
    // recorder has had time to finalise instead of waiting for the slow tick.
    Timer {
        id: probeSoon

        interval: 1500
        onTriggered: {
            if (!checkProc.running) {
                checkProc.running = true;
            }
        }
    }

    // Gives up on a start that never produced a recorder, e.g. a cancelled
    // region selection, so the fast poll does not run until the next start.
    Timer {
        id: startGrace

        interval: 60000
        onTriggered: root._starting = false
    }

    Timer {
        interval: 1000
        repeat: true
        running: props.running && !props.paused

        onTriggered: {
            props.elapsed++;
        }
    }
}
