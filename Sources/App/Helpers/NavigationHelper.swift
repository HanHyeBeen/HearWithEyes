//
//  NavigationHelper.swift
//  LipReading
//
//  Created by Enoch on 2/25/26.
//

import SwiftUI

extension View {
  func popToRoot() {
    let keyWindow = UIApplication.shared.connectedScenes
      .filter { $0.activationState == .foregroundActive }
      .compactMap { $0 as? UIWindowScene }
      .first?.windows
      .filter { $0.isKeyWindow }.first
    
    if let rootVC = keyWindow?.rootViewController {
      findNavigationController(viewController: rootVC)?.popToRootViewController(animated: true)
    }
  }
  
  private func findNavigationController(viewController: UIViewController?) -> UINavigationController? {
    guard let viewController = viewController else {
      return nil
    }
    
    if let navigationController = viewController as? UINavigationController {
      return navigationController
    }
    
    for childViewController in viewController.children {
      return findNavigationController(viewController: childViewController)
    }
    
    return nil
  }
}
