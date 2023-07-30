//
//  LY_InAppPurchase.swift
//  ListYa
//
//  Created by BLIN Michael on 26/07/2022.
//

import Foundation
import StoreKit

public class LY_InAppPurchase : NSObject {
	
	public enum Identifiers:String, CaseIterable {
		
		case removeAds = "com.michaelblin.ListYa.RemoveAds"
	}
	
	static let shared:LY_InAppPurchase = .init()
	
	private let productIdentifiers: Set<String> = Set(Identifiers.allCases.compactMap({ $0.rawValue }))
	private var productsRequest: SKProductsRequest?
	public typealias Get_Completion = ((Error?,[SKProduct]?)->Void)?
	private var productsRequestCompletionHandler:Get_Completion = nil
	public typealias Purchase_Completion = ((Bool)->Void)?
	private var purchaseHandler:Purchase_Completion = nil
	public typealias Restore_Completion = (([Identifiers])->Void)?
	private var restoreHandler:Restore_Completion = nil
	
	public override init() {
		
		super.init()
		
		SKPaymentQueue.default().add(self)
	}
	
	public func requestProducts(_ completion:Get_Completion) {
		
		productsRequest?.cancel()
		productsRequestCompletionHandler = completion
	 
		productsRequest = SKProductsRequest(productIdentifiers: productIdentifiers)
		productsRequest?.delegate = self
		productsRequest?.start()
	}
	
	public func purchase(_ product:SKProduct, _ completion:Purchase_Completion) {
		
		purchaseHandler = completion
		
		let payment = SKPayment(product: product)
		SKPaymentQueue.default().add(payment)
	}
	
	private func clearRequestAndHandler() {
		
		productsRequest = nil
		productsRequestCompletionHandler = nil
	}
	
	public func restorePurchases(_ completion:Restore_Completion) {
		
		restoreHandler = completion
		SKPaymentQueue.default().restoreCompletedTransactions()
	}
	
	public func removeAds(_ completion:(()->Void)?) {
		
		requestProducts { error, products in
			
			completion?()
			
			if let error = error {
				
				LY_Alert_Controller.present(error)
			}
			else if let product = products?.first(where: { $0.productIdentifier == LY_InAppPurchase.Identifiers.removeAds.rawValue }) {
				
				let alertController:LY_Alert_Controller = .init()
				alertController.title = product.localizedTitle
				alertController.add(product.localizedDescription)
				
				let buyButton = alertController.addButton(title: String(key: "inApp.removeAds.alert.button.buy")) { _ in
					
					alertController.close {
						
						let alertController = LY_Alert_Controller.presentLoading()
						
						LY_InAppPurchase.shared.purchase(product) { status in
							
							alertController.close {
								
								if status {
									
									UserDefaults.set(true, .inAppRemoveAds)
									NotificationCenter.post(.updateInAppPurchaseRemoveAds)
									
									let alertController:LY_Alert_Controller = .init()
									alertController.title = String(key: "inApp.removeAds.buy.alert.success.alert.title")
									alertController.add(String(key: "inApp.removeAds.buy.alert.success.alert.label"))
									alertController.addDismissButton()
									alertController.present()
								}
								else {
									
									LY_Alert_Controller.present(LY_Error(String(key: "inApp.removeAds.buy.alert.error.alert.label")))
								}
							}
						}
					}
				}
				buyButton.image = UIImage(systemName: "cart")
				
				let numberFormatter = NumberFormatter()
				numberFormatter.locale = product.priceLocale
				numberFormatter.numberStyle = .currency
				buyButton.subtitle = numberFormatter.string(from: product.price)
				
				let restoreButton = alertController.addButton(title: String(key: "inApp.removeAds.alert.button.restore")) { _ in
					
					alertController.close {
						
						let alertController = LY_Alert_Controller.presentLoading()
						
						LY_InAppPurchase.shared.restorePurchases { identifiers in
							
							alertController.close {
								
								if identifiers.contains(LY_InAppPurchase.Identifiers.removeAds) {
									
									UserDefaults.set(true, .inAppRemoveAds)
									NotificationCenter.post(.updateInAppPurchaseRemoveAds)
									
									let alertController:LY_Alert_Controller = .init()
									alertController.title = String(key: "inApp.removeAds.restore.alert.success.alert.title")
									alertController.add(String(key: "inApp.removeAds.restore.alert.success.alert.label"))
									alertController.addDismissButton()
									alertController.present()
								}
								else {
									
									LY_Alert_Controller.present(LY_Error(String(key: "inApp.removeAds.restore.alert.error.alert.label")))
								}
							}
						}
					}
				}
				restoreButton.style = .tinted
				restoreButton.isPrimary = false
				
				alertController.present(as: .Sheet)
			}
		}
	}
}

extension LY_InAppPurchase: SKProductsRequestDelegate {
	
	public func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
		
		DispatchQueue.main.async { [weak self] in
			
			self?.productsRequestCompletionHandler?(nil,response.products)
			self?.clearRequestAndHandler()
		}
	}
	
	public func request(_ request: SKRequest, didFailWithError error: Error) {
		
		DispatchQueue.main.async { [weak self] in
			
			self?.productsRequestCompletionHandler?(error, nil)
			self?.clearRequestAndHandler()
		}
	}
}

extension LY_InAppPurchase: SKPaymentTransactionObserver {
	
	public func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
		
		transactions.forEach({ transaction in
			
			if transaction.transactionState != .purchasing {
				
				DispatchQueue.main.async { [weak self] in
					
					self?.purchaseHandler?(transaction.transactionState == .purchased)
					self?.purchaseHandler = nil
				}
				
				SKPaymentQueue.default().finishTransaction(transaction)
			}
		})
	}
	
	public func paymentQueueRestoreCompletedTransactionsFinished(_ queue: SKPaymentQueue) {
		
		DispatchQueue.main.async { [weak self] in
			
			self?.restoreHandler?(queue.transactions.compactMap({ $0.payment.productIdentifier }).compactMap({ Identifiers(rawValue: $0 )}))
			self?.restoreHandler = nil
		}
	}
}
