//
//  Constants.swift
//  Secret Camera
//
//  Created by BLIN Michael on 30/01/2023.
//

import Foundation
import UIKit

struct UI {
	
	static var MainController :UIViewController {
		
		return UIApplication.shared.topMostViewController()!
	}
	static let Margins:CGFloat = 15.0
	static let CornerRadius:CGFloat = 2*Margins
}

public struct Colors {
	
	public static let Primary:UIColor = UIColor(named: "Primary")!
	public static let Secondary:UIColor = UIColor(named: "Secondary")!
	public static let Tertiary:UIColor = UIColor(named: "Tertiary")!
	
	public struct Background {
		
		public static let Application:UIColor = UIColor(named: "BackgroundApplication")!
		public static let View:UIColor = UIColor(named: "BackgroundView")!
		public static let Dim:UIColor = UIColor(named: "BackgroundDim")!
	}
	
	public struct Navigation {
		
		public static let Background:UIColor = UIColor(named: "NavigationBackground")!
		public static let Title:UIColor = UIColor(named: "NavigationTitle")!
		public static let Button:UIColor = UIColor(named: "NavigationButton")!
	}
	
	public struct Content {
		
		public static let Title:UIColor = UIColor(named: "ContentTitle")!
		public static let Text:UIColor = UIColor(named: "ContentText")!
	}
	
	public struct Button {
		
		public struct Primary {
			
			public static let Background:UIColor = UIColor(named: "ButtonPrimaryBackground")!
			public static let Content:UIColor = UIColor(named: "ButtonPrimaryContent")!
		}
		
		public struct Secondary {
			
			public static let Background:UIColor = UIColor(named: "ButtonSecondaryBackground")!
			public static let Content:UIColor = UIColor(named: "ButtonSecondaryContent")!
		}
		
		public struct Delete {
			
			public static let Background:UIColor = UIColor(named: "ButtonDeleteBackground")!
			public static let Content:UIColor = UIColor(named: "ButtonDeleteContent")!
		}
		
		public struct Text {
			
			public static let Background:UIColor = UIColor(named: "ButtonTextBackground")!
			public static let Content:UIColor = UIColor(named: "ButtonTextContent")!
		}
	}
	
	public struct TextField {
		
		public static let Tint:UIColor = UIColor(named: "TextFieldTint")!
		public static let Invalid:UIColor = UIColor(named: "TextFieldInvalid")!
	}
}

public struct Fonts {
	
	private struct Name {
		
		static let Regular:String = "TTInterphasesProTrl-Rg"
		static let Bold:String = "TTInterphasesProTrl-Bd"
		static let Black:String = "TTInterphasesProTrl-Blk"
		static let Italic:String = "TTInterphasesProTrl-It"
		static let BoldItalic:String = "TTInterphasesProTrl-BdIt"
	}
	
	public static let Size:CGFloat = 13
	
	public struct Navigation {
		
		public struct Title {
			
			public static let Large:UIFont = UIFont(name: Name.Black, size: Fonts.Size+25)!
			public static let Small:UIFont = UIFont(name: Name.Black, size: Fonts.Size+12)!
		}
		
		public static let Button:UIFont = UIFont(name: Name.Bold, size: Fonts.Size-2)!
	}
	
	struct TabBar {
		
		static let Default:UIFont = UIFont(name: Name.Regular, size: Fonts.Size-4)!
		static let Selected:UIFont = UIFont(name: Name.Bold, size: Fonts.Size-4)!
	}
	
	public struct Content {
		
		public struct Text {
			
			public static let Regular:UIFont = UIFont(name: Name.Regular, size: Fonts.Size)!
			public static let Bold:UIFont = UIFont(name: Name.Bold, size: Fonts.Size)!
			public static let Italic:UIFont = UIFont(name: Name.Italic, size: Fonts.Size)!
			public static let BoldItalic:UIFont = UIFont(name: Name.BoldItalic, size: Fonts.Size)!
		}
		
		public struct Title {
			
			public static let H1:UIFont = UIFont(name: Name.Black, size: Fonts.Size+15)!
			public static let H2:UIFont = UIFont(name: Name.Black, size: Fonts.Size+11)!
			public static let H3:UIFont = UIFont(name: Name.Black, size: Fonts.Size+8)!
			public static let H4:UIFont = UIFont(name: Name.Black, size: Fonts.Size+5)!
		}
	}
	
	public struct Button {
		
		public static let Title:UIFont = UIFont(name: Name.Bold, size: Fonts.Size)!
		public static let Subtitle:UIFont = UIFont(name: Name.Regular, size: Fonts.Size)!
	}
}
