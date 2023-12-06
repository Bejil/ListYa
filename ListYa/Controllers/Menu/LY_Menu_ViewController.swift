//
//  LY_Menu_ViewController.swift
//  ListYa
//
//  Created by BLIN Michael on 06/11/2023.
//

import Foundation
import FSCalendar

public class LY_Menu_ViewController : LY_ViewController {
	
	public var selectedDate:Date? {
		
		didSet {
			
			calendar.select(selectedDate, scrollToDate: true)
			launchRequest()
		}
	}
	private var fullLists:[LY_List]? {
		
		didSet {
			
			calendar.reloadData()
		}
	}
	private var lists:[LY_List]? {
		
		didSet {
			
			updateBarButtonItems()
			
			tableView.reloadData()
			
			buttonsView.isHidden = lists?.isEmpty ?? true
			
			tableView.dismissPlaceholder()
			
			if lists?.isEmpty ?? true {
				
				let placeholderView = tableView.showPlaceholder()
				placeholderView.image = UIImage(named: "placeholder_menu")
				placeholderView.title = String(key: "menu.placeholder.title")
				placeholderView.addLabel(String(key: "menu.placeholder.content"))
				placeholderView.addButton(String(key: "menu.placeholder.button")) { [weak self] button in
					
					self?.scheduleAction(button: button)
				}
			}
		}
	}
	private lazy var calendar:LY_Calendar = {
		
		$0.addLine(position: .bottom)
		$0.scope = .week
		$0.delegate = self
		$0.dataSource = self
		return $0
		
	}(LY_Calendar())
	private lazy var tableView:LY_TableView = {
		
		$0.register(LY_List_Menu_TableViewCell.self, forCellReuseIdentifier: LY_List_Menu_TableViewCell.identifier)
		$0.delegate = self
		$0.dataSource = self
		$0.separatorInset = .zero
		return $0
		
	}(LY_TableView())
	private lazy var buttonsView:UIView = { view in
		
		view.backgroundColor = Colors.Background.View
		view.addLine(position: .top)
		
		let button:LY_Button = .init(String(key: "menu.program.button")) { [weak self] button in
			
			self?.scheduleAction(button: button)
		}
		view.addSubview(button)
		button.snp.makeConstraints { make in
			make.top.left.right.equalToSuperview().inset(UI.Margins)
			make.bottom.equalTo(view.safeAreaLayoutGuide).inset(UI.Margins)
		}
		
		return view
		
	}(UIView())
	
	public override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
		
		super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
		
		tabBarItem = .init(title: String(key: "tabBar.menu"), image: UIImage(systemName: "calendar"), tag: LY_TabBarController.Indexes.Menu.rawValue)
	}
	
	required init?(coder: NSCoder) {
		
		fatalError("init(coder:) has not been implemented")
	}
	
	public override func loadView() {
		
		super.loadView()
		
		navigationItem.title = String(key: "menu.title")
		
		let stackView:UIStackView = .init(arrangedSubviews: [calendar,tableView,buttonsView])
		stackView.axis = .vertical
		view.addSubview(stackView)
		stackView.snp.makeConstraints { make in
			make.top.right.left.equalTo(view.safeAreaLayoutGuide)
			make.bottom.equalToSuperview()
		}
		
		LY_List.listen { [weak self] in
			
			self?.fullUpdate()
		}
	}
	
	public override func viewWillAppear(_ animated: Bool) {
		
		super.viewWillAppear(animated)
		
		fullUpdate()
	}
	
	public override func setEditing(_ editing: Bool, animated: Bool) {
		
		super.setEditing(editing, animated: animated)
		
		tableView.setEditing(editing, animated: animated)
	}
	
	private func updateBarButtonItems() {
		
		var rightBarButtonItems:[UIBarButtonItem] = .init()
		
		if !(lists?.isEmpty ?? true) {
			
			rightBarButtonItems.append(editButtonItem)
		}
		
		rightBarButtonItems.append(contentsOf: [
			
			.init(image: UIImage(systemName: "calendar"), primaryAction: .init(handler: { [weak self] _ in
				
				let alertController:LY_Alert_Controller = .init()
				alertController.title = String(key: "menu.date.alert.title")
				
				let calendar:LY_Calendar = .init()
				calendar.scope = .month
				calendar.delegate = self
				calendar.dataSource = self
				calendar.select(self?.selectedDate)
				alertController.add(calendar)
				
				alertController.addButton(title: String(key: "menu.date.alert.button")) { [weak self] _ in
					
					alertController.close()
					
					self?.selectedDate = calendar.selectedDate
				}
				alertController.addCancelButton()
				alertController.present()
			})),
			.init(title: String(key: "menu.navigationItem.today"), primaryAction: .init(handler: { [weak self] _ in
				
				self?.selectedDate = .init()
			}))
		])
		
		navigationItem.rightBarButtonItems = rightBarButtonItems
	}
	
	private func fullUpdate() {
		
		view.showPlaceholder(.Loading)
		
		LY_List.getAllCustom { [weak self] lists, error in
			
			self?.view.dismissPlaceholder()
			
			self?.fullLists = lists
		}
		
		launchRequest()
	}
	
	private func launchRequest() {
		
		tableView.showPlaceholder(.Loading)
		
		LY_List.getAllCustom { [weak self] lists, error in
			
			self?.tableView.dismissPlaceholder()
			
			self?.lists = lists?.filter({ 
				
				$0.scheduleDates?.contains(where: {
					
					Calendar.current.isDate($0.start ?? Date(), inSameDayAs: self?.selectedDate ?? Date()) ||
					Calendar.current.isDate($0.end ?? Date(), inSameDayAs: self?.selectedDate ?? Date())
					
				}) ?? false && $0.isOwner ?? false
				
			}).sorted(by: {
				
				if let startDate1 = $0.scheduleDates?.first?.start, let startDate2 = $1.scheduleDates?.first?.start {
					
					return startDate1 < startDate2
				}
				
				return false
			})
		}
	}
	
	private func scheduleAction(button:LY_Button?) {
		
		button?.isLoading = true
		
		LY_List.getAllCustom { [weak self] lists, error in
			
			button?.isLoading = false
			
			if let error = error {
				
				LY_Alert_Controller.present(error)
			}
			else {
				
				if lists?.isEmpty ?? true {
					
					LY_Alert_Controller.present(LY_Error("placeholder.empty.content"))
				}
				else {
					
					let lc_list = lists?.filter({
						
						!($0.scheduleDates?.contains(where: {
							
							Calendar.current.isDate($0.start ?? Date(), inSameDayAs: self?.selectedDate ?? Date()) ||
							Calendar.current.isDate($0.end ?? Date(), inSameDayAs: self?.selectedDate ?? Date())
							
						}) ?? false)
					})
					
					if lc_list?.isEmpty ?? true {
						
						LY_Alert_Controller.present(LY_Error("placeholder.empty.content"))
					}
					else {
						
						let alertController:LY_Alert_Controller = .init()
						alertController.title = String(key: "menu.program.alert.title")
						alertController.add(String(key: "menu.program.alert.content"))
						
						lc_list?.forEach({ list in
							
							let button = alertController.addButton(title: list.fullName) { [weak self] _ in
								
								alertController.close { [weak self] in
									
									self?.programAction(list)
								}
							}
							button.style = .tinted
							button.configuration?.baseBackgroundColor = list.color?.color
						})
						
						alertController.addCancelButton()
						alertController.present(as: .Sheet)
					}
				}
			}
		}
	}
	
	private func programAction(_ list:LY_List?, editing:Bool = false) {
		
		let alertController:LY_Alert_Controller = .init()
		alertController.title = list?.fullName
		alertController.add(String(key: "menu.program.alert.list.content"))
		
		let hoursSegments = [("morning",8,10),("noon",12,14),("evening",20,22)]
		
		let segmentedControl:LY_SegmentedControl = .init(items: hoursSegments.map({ String(key: "menu.program.alert.list.\($0.0)") }))
		alertController.add(segmentedControl)
		
		let startDateLabel:LY_Label = .init(String(key: "menu.program.alert.list.start"))
		
		let startDatePicker:LY_DatePicker = .init()
		startDatePicker.datePickerMode = .dateAndTime
		startDatePicker.setContentHuggingPriority(.init(1), for: .horizontal)
		
		let startDateStackView:UIStackView = .init(arrangedSubviews: [startDateLabel,startDatePicker])
		startDateStackView.axis = .horizontal
		startDateStackView.alignment = .center
		alertController.add(startDateStackView)
		
		let endDateLabel:LY_Label = .init(String(key: "menu.program.alert.list.end"))
		
		let endDatePicker:LY_DatePicker = .init()
		endDatePicker.datePickerMode = .dateAndTime
		endDatePicker.setContentHuggingPriority(.init(1), for: .horizontal)
		
		let endDateStackView:UIStackView = .init(arrangedSubviews: [endDateLabel,endDatePicker])
		endDateStackView.axis = .horizontal
		endDateStackView.alignment = .center
		alertController.add(endDateStackView)
		
		let recurrenceLabel:LY_Label = .init(String(key: "menu.program.alert.list.recurrence"))
		
		let recurrenceButton:LY_Button = .init(String(key: "Non"))
		recurrenceButton.setContentHuggingPriority(.init(1000), for: .horizontal)
		recurrenceButton.style = .tinted
		recurrenceButton.titleFont = Fonts.Content.Text.Bold.withSize(Fonts.Size-2)
		recurrenceButton.showsMenuAsPrimaryAction = true
		recurrenceButton.menu = .init(children: [
			
			UIAction(title:String(key: "Non"), handler: { action in
				
				recurrenceButton.title = action.title
			}),
			UIAction(title:String(key: "Quotidienne"), handler: { action in
				
				recurrenceButton.title = action.title
			}),
			UIAction(title:String(key: "Hebdomadaire"), handler: { action in
				
				recurrenceButton.title = action.title
			}),
			UIAction(title:String(key: "Mensuelle"), handler: { action in
				
				recurrenceButton.title = action.title
			}),
			UIAction(title:String(key: "Annuelle"), handler: { action in
				
				recurrenceButton.title = action.title
			})
		])
		recurrenceButton.snp.remakeConstraints { make in
			
			make.size.greaterThanOrEqualTo(2*UI.Margins)
		}
		
		let recurrenceStackView:UIStackView = .init(arrangedSubviews: [recurrenceLabel,recurrenceButton])
		recurrenceStackView.axis = .horizontal
		recurrenceStackView.alignment = .center
		recurrenceStackView.spacing = UI.Margins
		alertController.add(recurrenceStackView)
		
		let notificationLabel:LY_Label = .init(String(key: "menu.program.alert.list.notification"))
		
		let notificationSwitch:LY_Switch = .init()
		notificationSwitch.isOn = true
		
		let notificationStackView:UIStackView = .init(arrangedSubviews: [notificationLabel,notificationSwitch])
		notificationStackView.axis = .horizontal
		notificationStackView.alignment = .center
		notificationStackView.spacing = UI.Margins
		alertController.add(notificationStackView)
		
		alertController.addButton(title: String(key: "menu.program.alert.list.button")) { [weak self] button in
			
			if let scheduledList = self?.fullLists?.first(where: {
				
				$0 == list &&
				$0.scheduleDates?.contains(where: {
					
					Calendar.current.isDate($0.start ?? Date(), inSameDayAs: startDatePicker.date) ||
					Calendar.current.isDate($0.end ?? Date(), inSameDayAs: endDatePicker.date) ||
					Calendar.current.isDate($0.start ?? Date(), inSameDayAs: endDatePicker.date) ||
					Calendar.current.isDate($0.end ?? Date(), inSameDayAs: startDatePicker.date)
					
				}) ?? false
				
			}), !editing {
				
				let alertController:LY_Alert_Controller = .init()
				alertController.titleLabel.text = String(key: "alert.error.title")
				alertController.add(UIImage(named: "placeholder_error"))
				alertController.add(String(key: "menu.program.alert.list.error.content"))
				alertController.addButton(title: String(key: "menu.program.alert.list.error.button")) { replaceButton in
					
					if let index = scheduledList.scheduleDates?.firstIndex(where: {
						
						Calendar.current.isDate($0.start ?? Date(), inSameDayAs: startDatePicker.date) ||
						Calendar.current.isDate($0.end ?? Date(), inSameDayAs: endDatePicker.date) ||
						Calendar.current.isDate($0.start ?? Date(), inSameDayAs: endDatePicker.date) ||
						Calendar.current.isDate($0.end ?? Date(), inSameDayAs: startDatePicker.date)
					}) {
						
						scheduledList.scheduleDates?.remove(at: index)
						
						replaceButton?.isLoading = true
						
						scheduledList.updateCustom() { error in
							
							alertController.close {
								
								if let error = error {
									
									LY_Alert_Controller.present(error)
								}
								else {
									
									button?.sendActions(for: .touchUpInside)
								}
							}
						}
					}
				}
				alertController.addCancelButton()
				alertController.present()
			}
			else {
				
				list?.scheduleDates = list?.scheduleDates ?? .init()
				
				if let index = list?.scheduleDates?.firstIndex(where: {
					
					Calendar.current.isDate($0.start ?? Date(), inSameDayAs: startDatePicker.date) ||
					Calendar.current.isDate($0.end ?? Date(), inSameDayAs: endDatePicker.date) ||
					Calendar.current.isDate($0.start ?? Date(), inSameDayAs: endDatePicker.date) ||
					Calendar.current.isDate($0.end ?? Date(), inSameDayAs: startDatePicker.date)
				}) {
					
					list?.scheduleDates?.remove(at: index)
				}
				
				if let dates:LY_List.ScheduleDate = list?.scheduleDates?.first(where: {
					
					Calendar.current.isDate($0.start ?? Date(), inSameDayAs: self?.selectedDate ?? Date()) ||
					Calendar.current.isDate($0.end ?? Date(), inSameDayAs: self?.selectedDate ?? Date())
					
				}) {
					
					dates.start = startDatePicker.date
					dates.end = endDatePicker.date
					
					if notificationSwitch.isOn {
						
						LY_Notifications.shared.check { _ in
							
							LY_Notifications.shared.scheduleMenu(list,dates)
						}
					}
					else {
						
						LY_Notifications.shared.cancelMenu(list)
					}
				}
				else {
					
					let dates:LY_List.ScheduleDate = .init()
					dates.start = startDatePicker.date
					dates.end = endDatePicker.date
					list?.scheduleDates?.append(dates)
					
					if notificationSwitch.isOn {
						
						LY_Notifications.shared.check { _ in
							
							LY_Notifications.shared.scheduleMenu(list,dates)
						}
					}
					else {
						
						LY_Notifications.shared.cancelMenu(list)
					}
				}
				
				button?.isLoading = true
				
				list?.updateCustom { [weak self] error in
					
					alertController.close { [weak self] in
						
						if let error = error {
							
							LY_Alert_Controller.present(error)
						}
						else {
							
							self?.fullUpdate()
						}
					}
				}
			}
		}
		
		segmentedControl.addAction(.init(handler: { _ in
			
			let selectedHourSegment = hoursSegments[segmentedControl.selectedSegmentIndex]
			
			let calendar = Calendar.current
			
			var startDateComponents = calendar.dateComponents([.year, .month, .day], from: startDatePicker.date)
			startDateComponents.hour = selectedHourSegment.1
			
			var endDateComponents = calendar.dateComponents([.year, .month, .day], from: startDatePicker.date)
			endDateComponents.hour = selectedHourSegment.2
			
			if let startDate = calendar.date(from: startDateComponents), let endDate = calendar.date(from: endDateComponents) {
				
				startDatePicker.date = startDate
				endDatePicker.date = endDate
			}
			
		}), for: .valueChanged)
		
		startDatePicker.addAction(.init(handler: { _ in
			
			segmentedControl.selectedSegmentIndex = LY_SegmentedControl.noSegment
			endDatePicker.minimumDate = startDatePicker.date
			
		}), for: .valueChanged)
		
		endDatePicker.addAction(.init(handler: { _ in
			
			segmentedControl.selectedSegmentIndex = LY_SegmentedControl.noSegment
			
		}), for: .valueChanged)
		
		let scheduleDate = list?.scheduleDates?.first(where: {
			
			Calendar.current.isDate($0.start ?? Date(), inSameDayAs: selectedDate ?? Date()) ||
			Calendar.current.isDate($0.end ?? Date(), inSameDayAs: selectedDate ?? Date())
		})
		
		let segmentedControlDateClosure:((Int,Int)->(Date?,Date?)) = { [weak self] startHour, endHour in
			
			let calendar = Calendar.current
			
			var startDateComponents = calendar.dateComponents([.year, .month, .day], from: self?.selectedDate ?? Date())
			startDateComponents.hour = startHour
			
			var endDateComponents = calendar.dateComponents([.year, .month, .day], from: self?.selectedDate ?? Date())
			endDateComponents.hour = endHour
			
			return (calendar.date(from: startDateComponents), calendar.date(from: endDateComponents))
		}
		
		let segmentedControlDates = hoursSegments.map({ segmentedControlDateClosure($0.1,$0.2) })
		segmentedControl.selectedSegmentIndex = segmentedControlDates.firstIndex(where: { scheduleDate?.start == $0.0 && scheduleDate?.end == $0.1 }) ?? LY_SegmentedControl.noSegment
		
		let calendar = Calendar.current
		let components = calendar.dateComponents([.hour, .minute, .second], from: Date())
		
		if !editing,
		   let hour = components.hour, let minute = components.minute, let second = components.second,
		   let selectedDate = selectedDate, let date = calendar.date(bySettingHour: hour, minute: minute, second: second, of: selectedDate) {
			
			startDatePicker.date = date
			endDatePicker.date = date
		}
		else {
			
			startDatePicker.date = scheduleDate?.start ?? selectedDate ?? Date()
			endDatePicker.date = scheduleDate?.end ?? selectedDate ?? Date()
		}
		
		alertController.addCancelButton()
		alertController.present()
	}
}

extension LY_Menu_ViewController : FSCalendarDelegate, FSCalendarDataSource {
	
	public func calendar(_ calendar: FSCalendar, boundingRectWillChange bounds: CGRect, animated: Bool) {
		
		calendar.snp.updateConstraints { (make) in
			make.height.equalTo(bounds.height+(UI.Margins/2))
		}
		
		view.layoutIfNeeded()
	}
	
	public func calendar(_ calendar: FSCalendar, subtitleFor date: Date) -> String? {
		
		let dateFormatter:DateFormatter = .init()
		dateFormatter.dateFormat = "MMM"
		return dateFormatter.string(from: date).uppercased()
	}
	
	public func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition) {
		
		UIApplication.feedBack(.On)
		
		if calendar == self.calendar {
			
			selectedDate = date
			
			UIApplication.feedBack(.On)
			
			launchRequest()
		}
	}
	
	public func calendar(_ calendar: FSCalendar, numberOfEventsFor date: Date) -> Int {
		
		return fullLists?.filter({
			
			$0.scheduleDates?.contains(where: {
				
				Calendar.current.isDate($0.start ?? Date(), inSameDayAs: date) ||
				Calendar.current.isDate($0.end ?? Date(), inSameDayAs: date)
				
			}) ?? false
			
		}).count ?? 0
	}
}

extension LY_Menu_ViewController : UITableViewDelegate, UITableViewDataSource {
	
	public func numberOfSections(in tableView: UITableView) -> Int {
		
		return lists?.count ?? 0
	}
	
	public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
		
		let view:LY_TableViewHeaderView = .init(reuseIdentifier: LY_TableViewHeaderView.identifier)
		
		let scheduleDate = lists?[section].scheduleDates?.first(where: {
			
			Calendar.current.isDate($0.start ?? Date(), inSameDayAs: selectedDate ?? Date()) ||
			Calendar.current.isDate($0.end ?? Date(), inSameDayAs: selectedDate ?? Date())
		})
		
		let dateFormatter:DateFormatter = .init()
		dateFormatter.dateFormat = "HH:mm"
		
		if let startDate = scheduleDate?.start, let endDate = scheduleDate?.end {
			
			let calendar = Calendar.current
			let startComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: startDate)
			let endComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: endDate)
			
			if calendar.date(from: startComponents) == calendar.date(from: endComponents) {
				
				view.label.text = [String(key: "menu.date.exact"),dateFormatter.string(from: startDate)].joined(separator: " ")
			}
			else if Calendar.current.isDate(startDate, inSameDayAs: selectedDate ?? Date()) &&
				Calendar.current.isDate(endDate, inSameDayAs: selectedDate ?? Date()) {
				
				view.label.text = [String(key: "menu.date.fromTo.start"),dateFormatter.string(from: startDate),String(key: "menu.date.fromTo.end"),dateFormatter.string(from: endDate)].joined(separator: " ")
			}
			else if Calendar.current.isDate(startDate, inSameDayAs: selectedDate ?? Date()) {
				
				view.label.text = [String(key: "menu.date.from"),dateFormatter.string(from: startDate)].joined(separator: " ")
			}
			else if Calendar.current.isDate(endDate, inSameDayAs: selectedDate ?? Date()) {
				
				view.label.text = [String(key: "menu.date.until"),dateFormatter.string(from: endDate)].joined(separator: " ")
			}
		}
		
		return view
	}
	
	public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		
		return 1
	}
	
	public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		
		let cell = tableView.dequeueReusableCell(withIdentifier: LY_List_Menu_TableViewCell.identifier, for: indexPath) as! LY_List_Menu_TableViewCell
		cell.list = lists?[indexPath.section]
		cell.deleteHandler = { [weak self] in
			
			let list = self?.lists?[indexPath.section]
			
			let alertController:LY_Alert_Controller = .init()
			alertController.title = list?.name
			alertController.add(String(key: "menu.deprogram.alert.content"))
			
			let button = alertController.addButton(title: String(key: "menu.deprogram.alert.button")) { [weak self] button in
				
				button?.isLoading = true
				
				list?.scheduleDates?.removeAll(where: {
					
					Calendar.current.isDate($0.start ?? Date(), inSameDayAs: self?.selectedDate ?? Date()) ||
					Calendar.current.isDate($0.end ?? Date(), inSameDayAs: self?.selectedDate ?? Date())
				})
				
				LY_Notifications.shared.cancelMenu(list)
				
				list?.updateCustom() { error in
					
					alertController.close {
						
						if let error = error {
							
							LY_Alert_Controller.present(error)
						}
					}
				}
			}
			button.isDelete = true
			
			alertController.addCancelButton()
			alertController.present()
		}
		cell.updateHandler = { [weak self] in
			
			self?.programAction(self?.lists?[indexPath.section], editing: true)
		}
		return cell
	}
	
	public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		
		tableView.deselectRow(at: indexPath, animated: true)
		
		let viewController:LY_Lists_Custom_Detail_ViewController = .init()
		viewController.list = lists?[indexPath.section]
		navigationController?.pushViewController(viewController, animated: true)
	}
	
	public func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
		
		return UIContextMenuConfiguration.init(identifier: indexPath as NSIndexPath, previewProvider: { () -> UIViewController? in
			
			return nil
			
		}) { (suggestedActions) -> UIMenu? in
			
			let cell = tableView.cellForRow(at: indexPath) as? LY_List_Menu_TableViewCell
			return cell?.menu
		}
	}
	
	public func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
		
		let cell = tableView.cellForRow(at: indexPath) as? LY_List_Menu_TableViewCell
		return cell?.trailingSwipeActionsConfiguration
	}
}
