//
//  LY_Recipe_WordTagger.swift
//  ListYa
//
//  Created by BLIN Michael on 30/03/2023.
//

import Foundation
import NaturalLanguage

class LY_Recipe_WordTagger {
	
	public class Tag : Codable {
		
		public enum Style : String, Codable {
			
			case QUANTITY = "QUANTITY"
			case MEASUREMENT = "MEASUREMENT"
			case INGREDIENT = "INGREDIENT"
			case NONE = "NONE"
		}
		
		public var value:String?
		public var type:Style?
	}
	
	public static let shared:LY_Recipe_WordTagger = .init()
	private let scheme = NLTagScheme("Name")
	private lazy var tagger:NLTagger = {
		
		let url = Bundle.main.url(forResource: "RecipeWordTagger", withExtension: "mlmodelc")!
		let model = try! NLModel(contentsOf: url)
		$0.setModels([model], forTagScheme: scheme)
		return $0
		
	}(NLTagger(tagSchemes: [scheme]))
	
	private func tag(_ string:String) -> [Tag] {
		
		tagger.string = string.lowercased()
		return tagger.tags(in: string.startIndex..<string.endIndex, unit: .word, scheme: scheme, options: [.omitWhitespace, .omitOther]).compactMap { tag, range in
			
			let tagReturned:Tag = .init()
			tagReturned.type = .init(rawValue: tag?.rawValue ?? "NONE")
			tagReturned.value = String(string[range])
			return tagReturned
		}
	}
	
	public func consumable(_ string:String) -> LY_List.Consumable? {
		
		let tags = tag(string)
		let name = tags.filter({ $0.type == .INGREDIENT }).compactMap({ $0.value }).joined(separator: " ").capitalized
		
		if !name.isEmpty {
			
			let consumable:LY_List.Consumable = .init()
			consumable.name = name
			
			if let quantity = tags.first(where: { $0.type == .QUANTITY })?.value {
				
				consumable.quantity = Double(quantity)
			}
			
			if let value = tags.first(where: { $0.type == .MEASUREMENT })?.value {
				
				let unit:LY_List.Consumable.Unit = .init()
				unit.subtitle = value
				consumable.unit = unit
			}
			
			return consumable
		}
		
		return nil
	}
}
