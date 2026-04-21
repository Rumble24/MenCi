//
//  UIViewController+SLAdd.swift
//  StarLive
//
//  Created by rumble on 2021/1/18.
//

import UIKit

extension UIViewController {
    
    static func pushViewController(_ viewController: UIViewController, animated: Bool) {
        getCurrentViewController()?.navigationController?.pushViewController(viewController, animated: animated)
    }
    
    static func getRootViewController() -> (UIViewController?) {
        let window = UIApplication.shared.keyWindow
        let vc = window?.rootViewController
        return vc
    }
    
    static func getCurrentViewController() -> (UIViewController?) {
        var window = UIApplication.shared.keyWindow
        if window?.windowLevel != UIWindow.Level.normal{
            let windows = UIApplication.shared.windows
            for  windowTemp in windows{
                if windowTemp.windowLevel == UIWindow.Level.normal{
                    window = windowTemp
                    break
                }
            }
        }
        let vc = window?.rootViewController
        return currentViewController(vc)
    }
    
    static func getCurrentBaseController() -> (DMBaseController?) {
        var window = UIApplication.shared.keyWindow
        if window?.windowLevel != UIWindow.Level.normal{
            let windows = UIApplication.shared.windows
            for  windowTemp in windows{
                if windowTemp.windowLevel == UIWindow.Level.normal{
                    window = windowTemp
                    break
                }
            }
        }
        let vc = window?.rootViewController
        return currentViewController(vc) as? DMBaseController
    }
    
    static func currentViewController(_ vc :UIViewController?) -> UIViewController? {
        if vc == nil {
            return nil
        }
        if let presentVC = vc?.presentedViewController {
            return currentViewController(presentVC)
        }
        else if let tabVC = vc as? UITabBarController {
            if let selectVC = tabVC.selectedViewController {
                return currentViewController(selectVC)
            }
            return nil
        }
        else if let naiVC = vc as? UINavigationController {
            return currentViewController(naiVC.visibleViewController)
        }
        else {
            return vc
        }
    }
}
