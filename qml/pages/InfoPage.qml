import QtQuick 2.4
import Ubuntu.Components 1.3
import QtGraphicalEffects 1.0

Page {
    anchors.fill: parent

    header: PageHeader {
        id: header
        title: i18n.tr('Info')
    }

    Column {
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: units.gu(4)
        spacing: units.gu(3)

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: units.gu(2)
            anchors.rightMargin: units.gu(2)
            color: theme.palette.normal.base
            radius: units.gu(1)
            height: descriptionLabel.contentHeight + units.gu(3)

            Label {
                id: descriptionLabel
                anchors.centerIn: parent
                width: parent.width - units.gu(4)
                text: i18n.tr('YouTodo lets you create and manage your to-do lists.\nAdd tasks, mark them as done, and delete them once completed.\nSwipe on a task for more options.')
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
            }
        }

        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width / 2
            height: width

            Image {
                id: coffeeImage
                anchors.fill: parent
                source: "../../assets/coffee.svg"
                layer.enabled: true
                layer.effect: ColorOverlay {
                    color: theme.palette.normal.baseText
                }
            }
        }

        Button {
            anchors.horizontalCenter: parent.horizontalCenter
            color: UbuntuColors.green
            text: i18n.tr('Buy me a coffee')
            onClicked: Qt.openUrlExternally("https://www.paypal.com/cgi-bin/webscr?cmd=_s-xclick&hosted_button_id=ZAGCFNJ2SKZY8")
        }
    }

    Label {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: units.gu(3)
        text: i18n.tr('YouTodo by Christian Pauly') + "\n" + i18n.tr('Email: ') + ' christian-pauly@posteo.de'
        horizontalAlignment: Text.AlignHCenter
    }
}
