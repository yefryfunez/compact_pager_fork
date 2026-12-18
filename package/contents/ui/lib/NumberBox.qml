/*
 * Copyright 2021-2026  Tino Lorenz <tilrnz@gmx.net>
 * Copyright 2022  Diego Miguel <hello@diegomiguel.me>
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kquickcontrolsaddons as KQuickControlsAddonsComponents
import org.kde.kirigami as Kirigami

Rectangle {
	id: numberBox
	property alias text: numberText.text
	property bool fontSizeChecked: plasmoid.configuration.fontSizeChecked
	property color fontColor: plasmoid.configuration.fontColorChecked ?
	plasmoid.configuration.fontColor : Kirigami.Theme.textColor
	property bool isPanelHorizontal:
	plasmoid.location === PlasmaCore.Types.TopEdge ||
	plasmoid.location === PlasmaCore.Types.BottomEdge

	border.width: plasmoid.configuration.displayBorder ? plasmoid.configuration.borderThickness : 0
	radius: plasmoid.configuration.borderRadius

	Text {
		id: sizeRefText
		visible: false
		text: numberBox.text
		font {
			family: plasmoid.configuration.fontFamily || Kirigami.Theme.defaultFont.family
			bold: plasmoid.configuration.fontBold
			italic: plasmoid.configuration.fontItalic
			pixelSize: fontSizeChecked ? plasmoid.configuration.fontSize : Kirigami.Theme.defaultFont.pixelSize
		}
	}

	Layout.minimumWidth: isPanelHorizontal ? sizeRefText.width + 15 : sizeRefText.height
	Layout.minimumHeight: isPanelHorizontal ? sizeRefText.height : sizeRefText.width + 15

	Layout.preferredWidth: isPanelHorizontal && iconGrid.showAllIcons && plasmoid.configuration.showWindowIcons ?
		(iconGrid.iconSize * (tasksModel.count <= plasmoid.configuration.iconsPerDesktop + 1 ? tasksModel.count : plasmoid.configuration.iconsPerDesktop + 1) + 15)
		: sizeRefText.width
	Layout.preferredHeight: !isPanelHorizontal && iconGrid.showAllIcons && plasmoid.configuration.showWindowIcons ?
		(iconGrid.iconSize * (tasksModel.count <= plasmoid.configuration.iconsPerDesktop + 1 ? tasksModel.count : plasmoid.configuration.iconsPerDesktop + 1) + 15)
		: sizeRefText.height

	Layout.fillWidth: Plasmoid.formFactor != PlasmaCore.Types.Horizontal
	Layout.fillHeight: Plasmoid.formFactor != PlasmaCore.Types.Vertical

	Text {
		id: numberText
		visible: !plasmoid.configuration.showWindowIcons || tasksModel.count === 0

		anchors.centerIn: parent
		width: parent.width
		height: parent.height
		horizontalAlignment: Text.AlignHCenter
		verticalAlignment: Text.AlignVCenter

		color: fontColor
		font {
			family: plasmoid.configuration.fontFamily || Kirigami.Theme.defaultFont.family
			bold: plasmoid.configuration.fontBold
			italic: plasmoid.configuration.fontItalic
			pixelSize: fontSizeChecked ? plasmoid.configuration.fontSize : 999
		}
		fontSizeMode: fontSizeChecked ? Text.FixedSize : Text.Fit
		minimumPixelSize: Kirigami.Theme.smallFont.pixelSize
	}

	// true: muestra la cantidad de ventanas (2, 3, ... 9+). false: muestra solo "+"
	property bool showWindowCountNumber: true

	Grid {
		id: iconGrid
		anchors.centerIn: parent
		visible: plasmoid.configuration.showWindowIcons && tasksModel.count > 0
		spacing: 2

		readonly property bool showIconsInColumn: !isPanelHorizontal
		readonly property bool showAllIcons: true
		readonly property int shorterSide: Math.min(numberBox.height, numberBox.width)
		readonly property int iconSize: shorterSide * 0.85


		columns: (showIconsInColumn || !showAllIcons) ? 1 : tasksModel.count
		rows: (showIconsInColumn && showAllIcons) ? tasksModel.count : 1
		flow: showIconsInColumn ? Grid.TopToBottom : Grid.LeftToRight

		component BoxIcon: Kirigami.Icon {
			height: iconGrid.iconSize
			width: iconGrid.iconSize
			roundToIconSize: false
		}

		Repeater {
			model: tasksModel

			delegate: Item {
				id: iconItem
				width: iconGrid.iconSize
				height: iconGrid.iconSize
				visible: iconGrid.showAllIcons && appIndex <= plasmoid.configuration.iconsPerDesktop

				property int appIndex: index
				readonly property int windowCount: model.ChildCount > 0 ? model.ChildCount : 1
				readonly property bool hasMultipleWindows: windowCount > 1

				BoxIcon {
					anchors.fill: parent
					source: model.decoration
					visible: appIndex < plasmoid.configuration.iconsPerDesktop
				}
				Kirigami.Icon {
					height: iconGrid.shorterSide * 0.8
					width: iconGrid.shorterSide * 0.8
					roundToIconSize: true
					visible: iconItem.appIndex == plasmoid.configuration.iconsPerDesktop
					source: iconGrid.showIconsInColumn ? "view-more-symbolic" : "view-more-horizontal-symbolic"
				}
				Rectangle {
					id: countBadge
					visible: iconItem.hasMultipleWindows && iconItem.appIndex < plasmoid.configuration.iconsPerDesktop

					//==========================================================================================
					property int _horizontalPosition: plasmoid.configuration.indicatorPosition % 3
					property int _verticalPosition: Math.floor(plasmoid.configuration.indicatorPosition / 3)
					anchors {
						left: _horizontalPosition === 0 ? parent.left : undefined
						horizontalCenter: _horizontalPosition === 1 ? parent.horizontalCenter : undefined
						right: _horizontalPosition === 2 ? parent.right : undefined

						top: _verticalPosition === 0 ? parent.top : undefined
						verticalCenter: _verticalPosition === 1 ? parent.verticalCenter : undefined
						bottom: _verticalPosition === 2 ? parent.bottom : undefined
						
						leftMargin: -2
						rightMargin: -2
						topMargin: -2
						bottomMargin: -2
					}

					//==========================================================================================
					property int _indicatorSize: Math.round(
						iconGrid.iconSize * (plasmoid.configuration.indicatorSize === 0 ? 0.5 : (plasmoid.configuration.indicatorSize === 2 ? 0.7 : 0.6))
					)

					height: _indicatorSize
					width: _indicatorSize
					radius: height / 2


					//==========================================================================================
					color: Kirigami.Theme.highlightColor
					border.color: Qt.rgba(
						Math.max(0, Kirigami.Theme.highlightColor.r + 0.2),
						Math.max(0, Kirigami.Theme.highlightColor.g + 0.2),
						Math.max(0, Kirigami.Theme.highlightColor.b + 0.2),
						Kirigami.Theme.highlightColor.a
					)
					

					Text {
						id: countText
						anchors.centerIn: parent
						text: !numberBox.showWindowCountNumber ? "+"
						: (iconItem.windowCount > 9 ? "+" : iconItem.windowCount)

						color: Kirigami.Theme.highlightedTextColor
						font.weight: Font.DemiBold
						font.pixelSize: Math.round(countBadge.height * (iconItem.windowCount > 9 ? 1.0 : 0.8))
					}
				}
			}
		}
	}

}
