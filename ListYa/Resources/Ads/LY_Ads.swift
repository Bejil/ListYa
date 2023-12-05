//
//  LY_Ads.swift
//  ListYa
//
//  Created by BLIN Michael on 31/01/2023.
//

import Foundation
import GoogleMobileAds

public class LY_Ads : NSObject {
	
	public struct Identifiers {
		
		public struct FullScreen {
			
			#if DEBUG
			static let AppOpening:String = "ca-app-pub-3940256099942544/4411468910"
			static let CustomShare:String = "ca-app-pub-3940256099942544/6978759866"
			static let CustomExport:String = "ca-app-pub-3940256099942544/6978759866"
			static let CustomSuccess:String = "ca-app-pub-3940256099942544/4411468910"
			static let InspirationAdd:String = "ca-app-pub-3940256099942544/6978759866"
			static let InspirationCopy:String = "ca-app-pub-3940256099942544/6978759866"
			static let InspirationExport:String = "ca-app-pub-3940256099942544/6978759866"
			#else
			static let AppOpening:String = "ca-app-pub-9540216894729209/9859035260"
			static let CustomShare:String = "ca-app-pub-9540216894729209/4249300149"
			static let CustomExport:String = "ca-app-pub-9540216894729209/5499178613"
			static let CustomSuccess:String = "ca-app-pub-9540216894729209/5925343894"
			static let InspirationAdd:String = "ca-app-pub-9540216894729209/6959702898"
			static let InspirationCopy:String = "ca-app-pub-9540216894729209/2553075093"
			static let InspirationExport:String = "ca-app-pub-9540216894729209/2786181524"
			#endif
		}
		
		public struct Banner {
			
			#if DEBUG
			static let CustomList:String = "ca-app-pub-3940256099942544/2934735716"
			static let CustomDetail:String = "ca-app-pub-3940256099942544/2934735716"
			static let InspirationList:String = "ca-app-pub-3940256099942544/2934735716"
			static let InspirationDetail:String = "ca-app-pub-3940256099942544/2934735716"
			#else
			static let CustomList:String = "ca-app-pub-9540216894729209/7041300231"
			static let CustomDetail:String = "ca-app-pub-9540216894729209/1541561542"
			static let InspirationList:String = "ca-app-pub-9540216894729209/9296461318"
			static let InspirationDetail:String = "ca-app-pub-9540216894729209/3490752246"
			#endif
		}
	}
	
	public static let shared:LY_Ads = .init()
	private var adReward:GADAdReward?
	private var adRewardCompletion:(()->Void)?
	private var rewardedInterstitialAd:GADRewardedInterstitialAd?
	public var shouldDisplayAd:Bool {
		
		return !(UserDefaults.get(.inAppRemoveAds) as? Bool ?? false)
	}
	
	public func start() {
		
		if shouldDisplayAd {
			
			GADMobileAds.sharedInstance().start(completionHandler: nil)
			#if DEBUG
			GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = [ GADSimulatorID ]
			#endif
		}
	}
	
	public func presentAppOpening() {
		
		if shouldDisplayAd {
			
			GADAppOpenAd.load(withAdUnitID: Identifiers.FullScreen.AppOpening, request: GADRequest()) { ad, error in
				
				if let error = error {
					print("#### ad:didFailToLoadWithError: \(error.localizedDescription)")
				}
				
				ad?.fullScreenContentDelegate = self
				ad?.present(fromRootViewController: UI.MainController)
			}
		}
	}
	
	public func presentInterstitial(_ identifier:String) {
		
		if shouldDisplayAd {
			
			GADInterstitialAd.load(withAdUnitID:identifier, request: GADRequest(), completionHandler: { [weak self] ad, _ in
				
				ad?.fullScreenContentDelegate = self
				ad?.present(fromRootViewController: UI.MainController)
			})
		}
	}
	
	public func presentRewardedInterstitial(_ identifier:String, _ completion:(()->Void)?) {
		
		adRewardCompletion = completion
		
		if shouldDisplayAd {
			
			GADRewardedInterstitialAd.load(withAdUnitID: identifier, request: GADRequest()) { [weak self] ad, error in
				
				if error != nil {
					
					self?.adRewardCompletion?()
					
					self?.rewardedInterstitialAd = nil
					self?.adRewardCompletion = nil
					self?.adReward = nil
				}
				else {
					
					self?.rewardedInterstitialAd = ad
					self?.rewardedInterstitialAd?.fullScreenContentDelegate = self
					self?.rewardedInterstitialAd?.present(fromRootViewController: UI.MainController, userDidEarnRewardHandler: { [weak self] in
						
						self?.adReward = ad?.adReward
					})
				}
			}
		}
		else {

			adRewardCompletion?()
		}
	}
	
	public func presentBanner(_ identifier:String, _ rootViewController:UIViewController) -> GADBannerView? {
		
		if shouldDisplayAd {
			
			let bannerView:GADBannerView = .init(adSize: GADAdSizeBanner)
			bannerView.adUnitID = identifier
			bannerView.rootViewController = rootViewController
			bannerView.delegate = self
			bannerView.load(GADRequest())
			return bannerView
		}
		
		return nil
	}
}

extension LY_Ads : GADFullScreenContentDelegate {
	
	public func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
		
		if rewardedInterstitialAd != nil && adRewardCompletion != nil && adReward != nil && ad is GADRewardedInterstitialAd {
			
			adRewardCompletion?()
			
			rewardedInterstitialAd = nil
			adRewardCompletion = nil
			adReward = nil
		}
	}
	
	public func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
		
		if rewardedInterstitialAd != nil && adRewardCompletion != nil && ad is GADRewardedInterstitialAd {
			
			adRewardCompletion?()
			
			rewardedInterstitialAd = nil
			adRewardCompletion = nil
			adReward = nil
		}
	}
}


extension LY_Ads : GADBannerViewDelegate {
	
	public func bannerView(_ bannerView: GADBannerView, didFailToReceiveAdWithError error: Error) {
		
		UIView.animate {
			
			bannerView.isHidden = true
			bannerView.alpha = bannerView.isHidden ? 0.0 : 1.0
			bannerView.superview?.layoutIfNeeded()
		}
	}
}
