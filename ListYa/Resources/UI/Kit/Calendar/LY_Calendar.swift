//
//  LY_Calendar.swift
//  ListYa
//
//  Created by BLIN Michael on 16/11/2023.
//

import Foundation
import FSCalendar

public class LY_Calendar : FSCalendar {
	
	public override init(frame: CGRect) {
		
		super.init(frame: frame)
		
		scrollDirection = .vertical
		
		headerHeight = 0
		
		appearance.borderSelectionColor = .clear
		
		appearance.caseOptions = [.weekdayUsesUpperCase]
		appearance.weekdayFont = Fonts.Content.Text.Regular.withSize(Fonts.Size-4)
		weekdayHeight = appearance.weekdayFont.pointSize + UI.Margins
		appearance.weekdayTextColor = Colors.Content.Text
		
		appearance.selectionColor = Colors.Primary
		
		appearance.todayColor = Colors.Secondary
		appearance.titleTodayColor = .white
		appearance.subtitleTodayColor = .white
		
		appearance.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size+2)
		appearance.titleDefaultColor = Colors.Content.Text
		appearance.titleSelectionColor = .white
		appearance.titlePlaceholderColor = UIColor.white.withAlphaComponent(0.5)
		
		appearance.subtitleOffset = .init(x: 0, y: 4)
		appearance.subtitleFont = Fonts.Content.Text.Regular.withSize(Fonts.Size-5)
		appearance.subtitleDefaultColor = Colors.Content.Text
		appearance.subtitleSelectionColor = .white
		appearance.subtitlePlaceholderColor = UIColor.white.withAlphaComponent(0.5)
		
		appearance.eventDefaultColor = Colors.Primary
		appearance.eventSelectionColor = Colors.Primary
		appearance.eventOffset = .init(x: 0, y: 3)
		
		firstWeekday = 2
		
		select(.init())
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override var scope: FSCalendarScope {
		
		didSet {
			
			if scope == .week {
				
				snp.updateConstraints { (make) in
					make.height.equalTo(23.5*UI.Margins)
				}
			}
			else {
				
				snp.updateConstraints { (make) in
					make.height.equalTo(23.5*UI.Margins)
				}
			}
		}
	}
}
