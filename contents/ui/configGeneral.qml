import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_widgetWidth: widthSpin.value
    property alias cfg_hoverDelay: delaySpin.value

    Kirigami.FormLayout {
        QQC2.SpinBox {
            id: widthSpin
            Kirigami.FormData.label: i18n("Width (px):")
            from: 2
            to: 600
            editable: true
            implicitWidth: Kirigami.Units.gridUnit * 8
            implicitHeight: Kirigami.Units.gridUnit * 2
        }

        QQC2.SpinBox {
            id: delaySpin
            Kirigami.FormData.label: i18n("Hover delay (ms):")
            from: 0
            to: 2000
            stepSize: 50
            editable: true
            implicitWidth: Kirigami.Units.gridUnit * 8
            implicitHeight: Kirigami.Units.gridUnit * 2
        }
    }
}
