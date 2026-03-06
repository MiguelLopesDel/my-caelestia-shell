pragma Singleton

import qs.services
import Quickshell
import QtQml
import QtQuick

Singleton {
    id: root

    property string currentLyric: ""
    property list<var> lyrics: []
    property bool loading: false
    property string error: ""

    // Atualiza a letra baseada na posição do player
    readonly property int activeIndex: {
        const pos = Players.active?.position || 0;
        let index = -1;
        for (let i = 0; i < lyrics.length; i++) {
            if (lyrics[i].time <= pos) {
                index = i;
            } else {
                break;
            }
        }
        return index;
    }

    onActiveIndexChanged: {
        if (activeIndex >= 0 && activeIndex < lyrics.length) {
            currentLyric = lyrics[activeIndex].text;
        } else {
            currentLyric = "";
        }
    }

    // Monitora a troca de música
    Connections {
        target: Players.active

        function onTrackTitleChanged() { fetchLyrics() }
        function onTrackArtistChanged() { fetchLyrics() }
    }

    function fetchLyrics() {
        const title = Players.active?.trackTitle;
        const artist = Players.active?.trackArtist;

        if (!title || !artist) {
            lyrics = [];
            return;
        }

        loading = true;
        error = "";
        
        const url = `https://lrclib.net/api/search?q=${encodeURIComponent(artist + " " + title)}`;
        
        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                loading = false;
                if (xhr.status === 200) {
                    const data = JSON.parse(xhr.responseText);
                    if (data && data.length > 0) {
                        // Busca o primeiro resultado que tem letra sincronizada
                        const bestMatch = data.find(item => !!item.syncedLyrics) || data[0];
                        if (bestMatch.syncedLyrics) {
                            parseLrc(bestMatch.syncedLyrics);
                        } else if (bestMatch.plainLyrics) {
                            // Se não for sincronizada, apenas exibe o texto puro (fallback)
                            lyrics = [{time: 0, text: bestMatch.plainLyrics}];
                        }
                    } else {
                        lyrics = [];
                        error = "No lyrics found";
                    }
                } else {
                    error = "Failed to fetch lyrics";
                }
            }
        }
        xhr.open("GET", url);
        xhr.send();
    }

    function parseLrc(lrcText) {
        const lines = lrcText.split("\n");
        const result = [];
        const timeRegex = /\[(\d+):(\d+\.\d+)\](.*)/;

        for (const line of lines) {
            const match = timeRegex.exec(line);
            if (match) {
                const minutes = parseInt(match[1]);
                const seconds = parseFloat(match[2]);
                const time = minutes * 60 + seconds;
                const text = match[3].trim();
                
                if (text) {
                    result.push({time: time, text: text});
                }
            }
        }
        
        // Ordena por tempo (importante para busca binária se crescer muito)
        result.sort((a, b) => a.time - b.time);
        lyrics = result;
    }
}
