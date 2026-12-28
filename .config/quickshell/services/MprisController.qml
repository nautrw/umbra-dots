pragma Singleton

import QtQml.Models
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.modules.common

Singleton {
    id: root

    property MprisPlayer trackedPlayer: null
    property MprisPlayer activePlayer: trackedPlayer

    signal trackChanged(reverse: bool)

    property bool __reverse: false
    property var activeTrack
    property real visualizerLevelOne: 3
    property real visualizerLevelTwo: 3
    property real visualizerLevelThree: 3

    // A player is valid when playing or paused.
    readonly property bool hasActiveSession:
        activePlayer !== null &&
        activePlayer.playbackState !== MprisPlaybackState.Stopped

    function isAvailable(player) {
        return player !== null &&
            player.playbackState !== MprisPlaybackState.Stopped;
    }

    // Prefer playing players, then paused players.
    function findAvailablePlayer(excludePlayer) {
        const available = Mpris.players.values.filter(
            player => player !== excludePlayer && isAvailable(player)
        );

        return available.find(player => player.isPlaying)
            ?? available[0]
            ?? null;
    }

    Instantiator {
        model: Mpris.players

        Connections {
            required property MprisPlayer modelData
            target: modelData

            Component.onCompleted: {
                if (root.isAvailable(modelData)) {
                    if (
                        root.trackedPlayer === null ||
                        modelData.isPlaying
                    ) {
                        root.trackedPlayer = modelData;
                    }
                }
            }

            Component.onDestruction: {
                if (root.trackedPlayer === modelData) {
                    root.trackedPlayer =
                        root.findAvailablePlayer(modelData);
                }
            }

            function onPlaybackStateChanged() {
                if (!root.isAvailable(modelData)) {
                    if (root.trackedPlayer === modelData) {
                        root.trackedPlayer =
                            root.findAvailablePlayer(modelData);
                    }
                } else if (
                    root.trackedPlayer === null ||
                    modelData.isPlaying
                ) {
                    root.trackedPlayer = modelData;
                }
            }
        }
    }

    // Position doesn't update automatically.
    Timer {
        running: root.isPlaying
        interval: 1000
        repeat: true

        onTriggered: {
            if (root.activePlayer)
                root.activePlayer.positionChanged();
        }
    }

    Timer {
        running: root.isPlaying
        interval: 130
        repeat: true
        triggeredOnStart: true

        onRunningChanged: {
            if (!running) {
                root.visualizerLevelOne = 3
                root.visualizerLevelTwo = 3
                root.visualizerLevelThree = 3
            }
        }

        onTriggered: {
            root.visualizerLevelOne = 3 + Math.random() * 10
            root.visualizerLevelTwo = 3 + Math.random() * 10
            root.visualizerLevelThree = 3 + Math.random() * 10
        }
    }

    Connections {
        target: root.activePlayer

        function onPostTrackChanged() {
            root.updateTrack();
        }

        function onTrackArtUrlChanged() {
            if (
                root.activePlayer &&
                root.activeTrack &&
                root.activePlayer.uniqueId === root.activeTrack.uniqueId &&
                root.activePlayer.trackArtUrl !== root.activeTrack.artUrl
            ) {
                const r = root.__reverse;
                root.updateTrack();
                root.__reverse = r;
            }
        }
    }

    onActivePlayerChanged: updateTrack()

    function updateTrack() {
        this.activeTrack = {
            uniqueId: this.activePlayer?.uniqueId ?? 0,
            artUrl: this.activePlayer?.trackArtUrl ?? "",
            title: this.activePlayer?.trackTitle || "Unknown Title",
            artist: this.activePlayer?.trackArtist || "Unknown",
            album: this.activePlayer?.trackAlbum || "Unknown Album"
        };

        this.trackChanged(__reverse);
        this.__reverse = false;
    }

    // Playback
    readonly property bool isPlaying:
        activePlayer !== null && activePlayer.isPlaying

    readonly property bool canTogglePlaying:
        activePlayer?.canTogglePlaying ?? false

    function togglePlaying() {
        if (canTogglePlaying)
            activePlayer.togglePlaying();
    }

    // Previous / Next
    readonly property bool canGoPrevious:
        activePlayer?.canGoPrevious ?? false

    function previous() {
        if (canGoPrevious) {
            __reverse = true;
            activePlayer.previous();
        }
    }

    readonly property bool canGoNext:
        activePlayer?.canGoNext ?? false

    function next() {
        if (canGoNext) {
            __reverse = false;
            activePlayer.next();
        }
    }

    // Volume
    property bool canChangeVolume:
        activePlayer !== null &&
        activePlayer.volumeSupported &&
        activePlayer.canControl

    // Repeat
    property bool loopSupported:
        activePlayer !== null &&
        activePlayer.loopSupported &&
        activePlayer.canControl

    property var loopState:
        activePlayer?.loopState ?? MprisLoopState.None

    function setLoopState(loopState: var) {
        if (this.loopSupported)
            this.activePlayer.loopState = loopState;
    }

    // Shuffle
    property bool shuffleSupported:
        activePlayer !== null &&
        activePlayer.shuffleSupported &&
        activePlayer.canControl

    property bool hasShuffle:
        activePlayer?.shuffle ?? false

    function setShuffle(shuffle: bool) {
        if (this.shuffleSupported)
            this.activePlayer.shuffle = shuffle;
    }

    // Manually select a player.
    function setActivePlayer(player: MprisPlayer) {
        const targetPlayer =
            player ?? findAvailablePlayer(null);

        console.log(
            `[Mpris] Active player ${targetPlayer} << ${activePlayer}`
        );

        if (targetPlayer && this.activePlayer) {
            this.__reverse =
                Mpris.players.indexOf(targetPlayer) <
                Mpris.players.indexOf(this.activePlayer);
        } else {
            this.__reverse = false;
        }

        this.trackedPlayer = targetPlayer;
    }

    // IPC
    IpcHandler {
        target: "mpris"

        function pauseAll() {
            for (const player of Mpris.players.values) {
                if (player.canPause)
                    player.pause();
            }
        }

        function playPause() {
            root.togglePlaying();
        }

        function previous() {
            root.previous();
        }

        function next() {
            root.next();
        }
    }
}
