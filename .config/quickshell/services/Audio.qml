pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.modules.common

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    PwObjectTracker {
        objects: [root.sink, root.source].filter(node => node !== null)
    }

    readonly property bool ready: sink?.ready ?? false
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false

    function toggleMute() {
        if (!skink?.audio) return;
        sink.audio.muted = !sink.audio.muted;
    }

    function setVolume(newVolume) {
        sink.audio.volume = Math.max(0, Math.min(1, newVolume));
    }

    function incrementVolume() {
        const currentVolume = Audio.volume;
        const step = currentVolume < 0.1 ? 0.1 : 0.02 || 0.2;
        sink.audio.volume = Math.min(1, Audio.sink.audio.volume + step);
    }

    function decrementVolume() {
        const currentVolume = Audio.volume;
        const step = currentVolume < 0.1 ? 0.01 : 0.02 || 0.2;
        sink.audio.volume -= step;
    }
}
