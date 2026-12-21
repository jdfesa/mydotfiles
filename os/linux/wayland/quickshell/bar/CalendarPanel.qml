import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Layouts

// A month with today marked. Single arrows: another month; double arrows: another year.
BtopPopup {
    id: root

    required property date today
    // Any day of the month in view.
    property date shown: today
    // English like the rest of the bar, with weeks that start on Monday.
    readonly property var weeks: Qt.locale("en_GB")

    component Cell: Label {
        width: 40
        height: Theme.boxHeight
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: Theme.smallSize + 1
    }

    function move(months: int): void {
        shown = new Date(shown.getFullYear(), shown.getMonth() + months, 1);
    }

    title: "calendar"
    onVisibleChanged: shown = today

    RowLayout {
        spacing: 0

        IconButton {
            icon: "\uf100"
            onClicked: root.move(-12)
        }
        IconButton {
            icon: "\uf104"
            onClicked: root.move(-1)
        }
        Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDate(root.shown, "MMMM yyyy")
        }
        IconButton {
            icon: "\uf105"
            onClicked: root.move(1)
        }
        IconButton {
            icon: "\uf101"
            onClicked: root.move(12)
        }
    }
    Line {}
    Controls.DayOfWeekRow {
        locale: root.weeks
        spacing: 0
        delegate: Cell {
            required property string shortName

            text: shortName
            color: Theme.dim
        }
    }
    Controls.MonthGrid {
        id: grid
        locale: root.weeks
        month: root.shown.getMonth()
        year: root.shown.getFullYear()
        spacing: 0
        delegate: Cell {
            id: cell

            required property var model
            readonly property bool isToday: model.day === root.today.getDate() && model.month === root.today.getMonth() && model.year === root.today.getFullYear()

            text: model.day
            color: isToday ? Theme.popup : model.month === grid.month ? Theme.text : Theme.frame

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                z: -1
                visible: cell.isToday
                color: Theme.purple
                radius: Theme.gap
            }
        }
    }
}
