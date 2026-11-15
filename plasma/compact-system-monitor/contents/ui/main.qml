pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.title: "Compact System Monitor"

    property string cpuValue: "-"
    property string gpuValue: "-"
    property string ramValue: "-"
    property string gpuTemp: "-"
    property string downloadRate: "0.00"
    property string uploadRate: "0.00"
    property string displayText: `T${gpuTemp} C${cpuValue} G${gpuValue} R${ramValue} D${downloadRate} U${uploadRate}`

    function numberOrDash(value) {
        if (value === null || value === undefined || value === "") return "-"
        const parsed = Number(value)
        return Number.isFinite(parsed) ? Math.round(parsed).toString() : "-"
    }

    Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage"; onValueChanged: root.cpuValue = root.numberOrDash(value) }
    Sensors.Sensor { id: ram; sensorId: "memory/physical/usedPercent"; onValueChanged: root.ramValue = root.numberOrDash(value) }

    property var previousSample: null
    readonly property string sampleCommand: {
        const path = decodeURIComponent(Qt.resolvedUrl("../code/sample.py").toString().replace(/^file:\/\//, ""))
        return "python3 '" + path.replace(/'/g, "'\\''") + "'"
    }

    P5Support.DataSource {
        id: sampler
        engine: "executable"
        interval: 1000
        connectedSources: [root.sampleCommand]
        onNewData: (sourceName, data) => {
            if (data["exit code"] !== 0) {
                root.gpuValue = "-"
                root.gpuTemp = "-"
                root.downloadRate = "-"
                root.uploadRate = "-"
                root.previousSample = null
                return
            }
            try {
                const sample = JSON.parse(data.stdout)
                root.gpuValue = root.numberOrDash(sample.gpu)
                root.gpuTemp = root.numberOrDash(sample.temperature)
                let rx = 0, tx = 0
                const previous = root.previousSample
                if (previous && sample.time > previous.time) {
                    for (const name of Object.keys(sample.interfaces)) {
                        if (!previous.interfaces[name]) continue
                        rx += Math.max(0, sample.interfaces[name][0] - previous.interfaces[name][0])
                        tx += Math.max(0, sample.interfaces[name][1] - previous.interfaces[name][1])
                    }
                    const divisor = (sample.time - previous.time) * 1000000
                    root.downloadRate = (rx / divisor).toFixed(2)
                    root.uploadRate = (tx / divisor).toFixed(2)
                }
                root.previousSample = sample
            } catch (error) {
                console.warn("Compact System Monitor sample:", error)
            }
        }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: label.implicitWidth
        Layout.preferredWidth: label.implicitWidth
        Layout.minimumHeight: label.implicitHeight
        Layout.preferredHeight: label.implicitHeight
        Text {
            id: label
            anchors.centerIn: parent
            text: root.displayText
            color: Kirigami.Theme.textColor
            font: Kirigami.Theme.defaultFont
            verticalAlignment: Text.AlignVCenter
        }
    }

    toolTipMainText: "System Monitor"
    toolTipSubText: `GPU temp °C · CPU % · GPU % · RAM % · Download MB/s · Upload MB/s\n${displayText}`
}
