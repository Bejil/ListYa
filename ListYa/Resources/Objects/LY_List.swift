//
//  LY_List.swift
//  ListYa
//
//  Created by BLIN Michael on 17/03/2023.
//

import Foundation
import Firebase
import FirebaseFirestore
import FirebaseFirestoreSwift

public class LY_List : Codable, Equatable {
	
	public class Consumable : Codable, Equatable {
		
		public class Unit : Codable, Equatable {
			
			public var title:String?
			public var subtitle:String?
			
			public static func == (lhs: Unit, rhs: Unit) -> Bool {
				
				return lhs.title?.lowercased() == rhs.title?.lowercased() && lhs.subtitle?.lowercased() == rhs.subtitle?.lowercased()
			}
			
			public static var all:[Unit]? {
				
				if let url = Bundle.main.url(forResource: "LY_Units", withExtension: "json"), let data = try?Data(contentsOf: url), let units = try?JSONDecoder().decode([Unit].self, from: data) {
					
					return units
				}
				
				return nil
			}
		}
		
		public enum Status : Int, Codable, CaseIterable {
			
			case Unchecked = 0
			case Checked = 1
		}
		
		public class Tag : Codable {
			
			public var name:String?
			public var color:String?
		}
		
		public static func == (lhs: Consumable, rhs: Consumable) -> Bool {
			
			return lhs.name?.lowercased() == rhs.name?.lowercased() && lhs.unit == rhs.unit
		}
		
		@DocumentID public var id: String?
		public var name:String?
		public var status:Status?
		public var quantity:Double?
		public var unit:Unit?
		public var creationDate:Date = .init()
		public var modificationDate:Date?
		public var order:Int?
		public var usageCount:Int?
		public var tag:Tag?
	}
	
	public class Vote : Codable {
		
		public var uid:String?
		public var isUp:Bool?
	}
	
	public class Share : Codable {
		
		public var uid:String?
		public var id:String?
		public var isSynch:Bool?
	}
	
	public class Tag : Codable {
		
		public enum Style : String, Codable, CaseIterable {
			
			case Starter = "starter"
			case Dish = "dish"
			case Dessert = "dessert"
			case Misc = "misc"
			case Custom = "custom"
		}
		
		public var style:Style = .Misc
		private var _name:String?
		public var name:String? {
			
			set {
				
				if style == .Custom {
					
					_name = newValue
				}
			}
			
			get {
				
				return style == .Custom ? _name : style.name
			}
		}
	}
	
	public enum Diet : String, Codable, CaseIterable {
		
		case Vegetarian = "vegetarian"
		case Vegan = "vegan"
		case Flexitarian = "flexitarian"
		case Pescetarian = "pescetarian"
		case RawFood = "rawFood"
		case GlutenFree = "glutenFree"
		case LactoseFree = "lactoseFree"
	}
	
	public class ScheduleDate : Codable, Equatable {
		
		public static func == (lhs: LY_List.ScheduleDate, rhs: LY_List.ScheduleDate) -> Bool {
			
			return lhs.start == rhs.start && lhs.end == rhs.end && lhs.recurrence == rhs.recurrence
		}
		
		public var start:Date?
		public var end:Date?
		public var recurrence: Recurrence?
		public var notification: Bool?
		
		public enum Recurrence: String, CaseIterable, Codable {
			
			case never
			case daily
			case weekly
			case monthly
			case annually
		}
	}
	
	public static func == (lhs: LY_List, rhs: LY_List) -> Bool {
		
		return lhs.id == rhs.id
	}
	
	@DocumentID public var id: String?
	public var uid:String? = LY_Account.shared.user?.uid
	public var emoji:String?
	public var name:String?
	public var color:String?
	public var description:String?
	public var creationDate:Date = .init()
	public var modificationDate:Date = .init()
	public var consumables:[Consumable] = .init()
	public var isPinned:Bool?
	public var favorites:[String]?
	public var votes:[Vote]?
	public var isOwner:Bool?
	public var shares:[Share]?
	public var sharedUids:[String]?
	public var tag:Tag?
	public var diet:Diet? = .Flexitarian
	public var isLocked:Bool?
	public var pictureUrl:String?
	public var scheduleDates:[ScheduleDate]?
	public var persons:Int?
}

extension LY_List {
	
	public static func listenShared(_ completion:(()->Void)?) {
		
		Firestore.firestore().collection("listsCustom").whereField("sharedUids", arrayContains: LY_Account.shared.user?.uid ?? "").addSnapshotListener { querySnapshot, error in
			
			if error == nil {
				
				UIApplication.wait {
					
					completion?()
				}
			}
		}
	}
	
	public static func listen(_ completion:(()->Void)?) {
		
		Firestore.firestore().collection("listsCustom").whereField("uid", isEqualTo: LY_Account.shared.user?.uid ?? "").addSnapshotListener { querySnapshot, error in
			
			if error == nil {
				
				UIApplication.wait {
					
					completion?()
				}
			}
		}
	}
	
	public func listenCustom(_ completion:((LY_List?,DocumentChangeType?)->Void)?) -> ListenerRegistration {
		
		return Firestore.firestore().collection("listsCustom").whereField(FieldPath.documentID(), isEqualTo: id ?? "").addSnapshotListener { querySnapshot, error in
			
			if error == nil {
				
				UIApplication.wait {
					
					completion?(try?querySnapshot?.documentChanges.first?.document.data(as: LY_List.self),querySnapshot?.documentChanges.first?.type)
				}
			}
		}
	}
	
	public func listenInspiration(_ completion:((LY_List?,DocumentChangeType?)->Void)?) -> ListenerRegistration {
		
		return Firestore.firestore().collection("listsInspirations").whereField(FieldPath.documentID(), isEqualTo: id ?? "").addSnapshotListener { querySnapshot, error in
			
			if error == nil {
				
				UIApplication.wait {
					
					completion?(try?querySnapshot?.documentChanges.first?.document.data(as: LY_List.self),querySnapshot?.documentChanges.first?.type)
				}
			}
		}
	}
	
	public static func getAllCustom(_ completion:(([LY_List]?,Error?)->Void)?) {
		
		Firestore.firestore().collection("listsCustom").whereField("uid", isEqualTo: LY_Account.shared.user?.uid ?? "").getDocuments { querySnapshot, error in
			
			completion?(querySnapshot?.documents.compactMap({ try?$0.data(as: LY_List.self) }).sorted(by: { $0.modificationDate > $1.modificationDate }),error)
		}
	}
	
	public static func getCustom(_ id:String?, _ completion:((LY_List?,Error?)->Void)?) {
		
		Firestore.firestore().collection("listsCustom").whereField("uid", isEqualTo: LY_Account.shared.user?.uid ?? "").whereField(FieldPath.documentID(), isEqualTo: id ?? "").getDocuments { querySnapshot, error in
			
			completion?(querySnapshot?.documents.compactMap({ try?$0.data(as: LY_List.self) }).first,error)
		}
	}
	
	public static func get(_ id:String?, _ completion:((LY_List?,Error?)->Void)?) {
		
		Firestore.firestore().collection("listsCustom").whereField(FieldPath.documentID(), isEqualTo: id ?? "").getDocuments { querySnapshot, error in
			
			completion?(querySnapshot?.documents.compactMap({ try?$0.data(as: LY_List.self) }).first,error)
		}
	}
	
	public func saveCustom(_ completion:((Error?)->Void)?) {
		
		do {
			
			let documentReference = try Firestore.firestore().collection("listsCustom").addDocument(from: self)
			id = documentReference.documentID
			completion?(nil)
		}
		catch {
			
			completion?(error)
		}
	}
	
	public func updateCustom(except:String? = nil, _ completion:((Error?)->Void)? = nil) {
		
		if let shares = shares?.filter({ $0.isSynch ?? false && except != $0.id }).compactMap({ $0.id }), !shares.isEmpty {
			
			shares.forEach { id in
				
				LY_List.get(id) { [weak self] list, error in
					
					if let list = list {
						
						list.modificationDate = .init()
						list.emoji = self?.emoji
						list.name = self?.name
						list.color = self?.color
						list.description = self?.description
						list.consumables = self?.consumables ?? .init()
						
						let docRef = Firestore.firestore().collection("listsCustom").document(id)
						try?docRef.setData(from: list)
					}
				}
			}
		}
		
		modificationDate = .init()
		
		let docRef = Firestore.firestore().collection("listsCustom").document(id ?? "")
		try?docRef.setData(from: self) { error in
			
			completion?(error)
		}
	}
	
	public func deleteCustom(recursively isRecursive:Bool, _ completion:((Error?)->Void)? = nil) {
		
		if let shares = shares?.filter({ $0.isSynch ?? false }).compactMap({ $0.id }), !shares.isEmpty {
			
			shares.forEach {
				
				LY_List.get($0) { [weak self] list, error in
					
					if isRecursive && self?.isOwner ?? false {
						
						list?.deleteCustom(recursively: false)
					}
					else {
						
						list?.shares?.removeAll(where:{ $0.uid == LY_Account.shared.user?.uid ?? "" })
						list?.sharedUids?.removeAll(where:{ $0 == LY_Account.shared.user?.uid ?? "" })
						list?.updateCustom()
					}
				}
			}
		}
		
		LY_List.deleteCustom(id, completion)
	}
	
	public static func deleteCustom(_ id:String?, _ completion:((Error?)->Void)? = nil) {
		
		let docRef = Firestore.firestore().collection("listsCustom").document(id ?? "")
		docRef.delete(completion: completion)
	}
	
	public static func getAllInspirations(_ completion:(([LY_List]?,Error?)->Void)?) {
		
		Firestore.firestore().collection("listsInspirations").getDocuments { querySnapshot, error in
			
			completion?(querySnapshot?.documents.compactMap({ try?$0.data(as: LY_List.self) }).sorted(by: { $0.creationDate > $1.creationDate }),error)
		}
	}
	
	public static func getAllInspirationsFavorites(_ completion:(([LY_List]?,Error?)->Void)?) {
		
		Firestore.firestore().collection("listsInspirations").whereField("favorites", arrayContains: LY_Account.shared.user?.uid ?? "").getDocuments { querySnapshot, error in
			
			completion?(querySnapshot?.documents.compactMap({ try?$0.data(as: LY_List.self) }).sorted(by: { $0.creationDate > $1.creationDate }),error)
		}
	}
	
	public static func getInspiration(_ id:String?, _ completion:((LY_List?,Error?)->Void)?) {
		
		Firestore.firestore().collection("listsInspirations").whereField(FieldPath.documentID(), isEqualTo: id ?? "").getDocuments { querySnapshot, error in
			
			completion?(querySnapshot?.documents.compactMap({ try?$0.data(as: LY_List.self) }).first,error)
		}
	}
	
	public var isInspirationsFavorite:Bool? {
		
		return favorites?.contains(LY_Account.shared.user?.uid ?? "")
	}
	
	public func saveInspirations(_ completion:((Error?)->Void)?) {
		
		do {
			
			scheduleDates = nil
			sharedUids = nil
			shares = nil
			isLocked = false
			isPinned = false
			isOwner = false
			
			try Firestore.firestore().collection("listsInspirations").addDocument(from: self)
			completion?(nil)
		}
		catch {
			
			completion?(error)
		}
	}
	
	public func updateInspirations(except:String? = nil, _ completion:((Error?)->Void)? = nil) {
		
		let docRef = Firestore.firestore().collection("listsInspirations").document(id ?? "")
		try?docRef.setData(from: self) { error in
			
			completion?(error)
		}
	}
	
	public func deleteInspirations(_ completion:((Error?)->Void)? = nil) {
		
		let docRef = Firestore.firestore().collection("listsInspirations").document(id ?? "")
		docRef.delete(completion: completion)
	}
	
	public func saveInspirationsFavorite(_ completion:((Error?)->Void)?) {
		
		if !(isInspirationsFavorite ?? false) {
			
			favorites = favorites ?? .init()
			favorites?.append(LY_Account.shared.user?.uid ?? "")
			
			let docRef = Firestore.firestore().collection("listsInspirations").document(id ?? "")
			
			do {
				
				try docRef.setData(from: self)
				completion?(nil)
			}
			catch {
				
				completion?(error)
			}
		}
		else {
			
			completion?(LY_Error(String(key: "lists.inspirations.tip.favorite.add.error")))
		}
	}
	
	public func deleteInspirationsFavorite(_ completion:((Error?)->Void)?) {
		
		if isInspirationsFavorite ?? false {
			
			favorites?.removeAll(where: { $0 == LY_Account.shared.user?.uid ?? "" })
			
			let docRef = Firestore.firestore().collection("listsInspirations").document(id ?? "")
			
			do {
				
				try docRef.setData(from: self)
				completion?(nil)
			}
			catch {
				
				completion?(error)
			}
		}
		else {
			
			completion?(LY_Error(String(key: "lists.inspirations.tip.favorite.delete.error")))
		}
	}
	
	public func addVote(_ isUp:Bool, _ completion:((Error?)->Void)?) {
		
		var localVotes = votes ?? []
		
		let uid = LY_Account.shared.user?.uid ?? ""
		
		if let index = localVotes.firstIndex(where: { $0.uid == uid }) {
			
			if localVotes[index].isUp != isUp {
				
				let vote:Vote = .init()
				vote.uid = uid
				vote.isUp = isUp
				localVotes.append(vote)
			}
			
			localVotes.remove(at: index)
		}
		else {
			
			let vote:Vote = .init()
			vote.uid = uid
			vote.isUp = isUp
			localVotes.append(vote)
		}
		
		votes = localVotes
		
		let docRef = Firestore.firestore().collection("listsInspirations").document(id ?? "")
		
		do {
			
			try docRef.setData(from: self)
			completion?(nil)
		}
		catch {
			
			completion?(error)
		}
	}
}

extension LY_List {
	
	public var fullName:String {
		
		return [emoji,name].compactMap({ $0 }).joined(separator: " ")
	}
	
	public var readableCreationDate:String? {
		
		let dateComponents = Calendar.current.dateComponents([.day, .hour, .minute, .second], from: creationDate, to: Date())
		
		if Calendar.current.isDateInToday(creationDate) {
			
			if let hour = dateComponents.hour, hour > 0 {
				
				return String(key: "list.creationDate.ago") + " \(hour)" + String(key: "list.creationDate.hour") + (hour == 1 ? "" : String(key: "list.creationDate.multiple"))
			}
			else if let minute = dateComponents.minute, minute > 0 {
				
				return String(key: "list.creationDate.ago") + " \(minute)" + String(key: "list.creationDate.minute") + (minute == 1 ? "" : String(key: "list.creationDate.multiple"))
			}
			else if let second = dateComponents.second, second > 0 {
				
				return String(key: "list.creationDate.ago") + " \(second)" + String(key: "list.creationDate.second") + (second == 1 ? "" : String(key: "list.creationDate.multiple"))
			}
		}
		else if let day = dateComponents.day {
			
			if day > 0 && day <= 6 {
				
				return String(key: "list.creationDate.ago") + " \(day)" + String(key: "list.creationDate.day") + (day == 1 ? "" : String(key: "list.creationDate.multiple"))
			}
		}
		
		let dateFormatter:DateFormatter = .init()
		dateFormatter.dateFormat = "dd/MM/yyyy"
		dateFormatter.timeZone = TimeZone(identifier: "UTC")
		dateFormatter.locale = .current
		
		return String(key: "list.creationDate.default") + " \(dateFormatter.string(from: creationDate))"
	}
	
	public func getShareUrl(_ withSync:Bool) -> URL? {
		
		return URL(string: "listya://share?id=\(id ?? "")&isSynch=\(withSync ? "true" : "false")")
	}
	
	public var votesUpCount:Int? {
		
		return votes?.filter({ $0.isUp ?? false }).count
	}
	
	public var votesDownCount:Int? {
		
		return votes?.filter({ !($0.isUp ?? false) }).count
	}
	
	public var hasVotedUp:Bool {
		
		return votes?.contains(where: { $0.isUp ?? false && $0.uid == LY_Account.shared.user?.uid ?? "" }) ?? false
	}
	
	public var hasVotedDown:Bool {
		
		return votes?.contains(where: { !($0.isUp ?? false) && $0.uid == LY_Account.shared.user?.uid ?? "" }) ?? false
	}
	
	public static var suggestions:LY_List? {
		
		if let consumables = LY_List.Consumable.mostUsed, !consumables.isEmpty {
			
			let list:LY_List = .init()
			list.name = String(key: "lists.custom.tip.suggestions.title")
			list.emoji = String(key: "👍")
			list.color = Colors.Secondary.hexString
			list.consumables = consumables
			list.description = String(key: "lists.custom.tip.suggestions.content")
			return list
		}
		
		return nil
	}
	
	public var isComplete:Bool {
		
		return !consumables.isEmpty && consumables.unchecked?.isEmpty ?? true
	}
}

extension LY_List.Tag.Style {
	
	public var name:String {
		
		return String(key: "list.tag.style.name.\(rawValue)")
	}
}

extension LY_List.Diet {
	
	public var name:String {
		
		return String(key: "list.diet.style.name.\(rawValue)")
	}
}

extension [LY_List] {
	
	public var pinned:[LY_List]? {
		
		return filter({ $0.isPinned ?? false })
	}
	
	public var favorites:[LY_List]? {
		
		return filter({ $0.isInspirationsFavorite ?? false })
	}
	
	public var unchecked:[LY_List]? {
		
		return filter({ ($0.consumables.isEmpty || !$0.consumables.allSatisfy({ $0.status == .Checked })) && !($0.isPinned ?? false) })
	}
	
	public var checked:[LY_List]? {
		
		return filter({ !$0.consumables.isEmpty && $0.consumables.allSatisfy({ $0.status == .Checked }) && !($0.isPinned ?? false) })
	}
}

extension LY_List.Consumable {
	
	public var fullName:String {
		
		var strings = [name]
		
		if !readableQuantity.isEmpty {
			
			strings.append("(\(readableQuantity))")
		}
		
		return strings.compactMap({ $0 }).joined(separator: " ")
	}
	
	public var readableQuantity:String {
		
		var strings:[String] = []
		
		if let quantity = quantity, quantity != 0.0 {
			
			if floor(quantity) == quantity {
				
				strings.append("\(Int(quantity))")
			}
			else {
				
				strings.append("\(quantity)")
			}
			
		}
		
		if let unit = unit?.subtitle, !unit.isEmpty {
			
			strings.append(unit)
		}
		
		return strings.joined(separator: " ")
	}
	
	public static var mostUsed:[LY_List.Consumable]? {
		
		var uniqueNames = Set<String?>()
		return Array(LY_User.current?.consumables.filter({ $0.usageCount ?? 0 > 1 && uniqueNames.insert($0.name).inserted }).sorted(by: { $0.usageCount ?? 0 > $1.usageCount ?? 0 }).prefix(25) ?? [])
	}
}

extension LY_List.Consumable.Status {
	
	public var name:String {
		
		switch self {
		case .Checked:
			return String(key: "consumable.status.checked.label")
		default:
			return String(key: "consumable.status.unchecked.label")
		}
	}
}

extension [LY_List.Consumable] {
	
	public var unchecked:[LY_List.Consumable]? {
		
		return filter({ $0.status ?? .Unchecked == .Unchecked })
	}
	
	public var checked:[LY_List.Consumable]? {
		
		return filter({ $0.status ?? .Unchecked == .Checked })
	}
}
