//
//  DMAppManager.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/30.
//

import Foundation
import UIKit
import Alamofire

class DMAppManager: NSObject {
    
    static let shared = DMAppManager()
    
    //var area: [DMAreaChildModel]?

    func getNetType() -> String {
        var net = "Unknown"
        let status = NetworkReachabilityManager.default?.status
        switch status {
        case .reachable(.cellular):
            net = "Mobile"
            break
        case .reachable(.ethernetOrWiFi):
            net = "WiFi"
            break
        default:
            break
        }
        return net
    }
    

    func appBuildVersion() -> String {
        let version = Bundle.main.infoDictionary!["CFBundleVersion"] as! String
        return version
    }
    
    func appVersion() -> String {
        let version = Bundle.main.infoDictionary!["CFBundleShortVersionString"] as! String
        return version
    }
    
    
    func switchRootViewController(isLogin: Bool = false) {
//        guard let window = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) else {
//            return
//        }
//        if isLogin == false {
//            window.rootViewController = NavigationController.init(rootViewController: DMLoginController())
//        } else {
//            window.rootViewController = TabBarController()
//        }
//        window.makeKeyAndVisible()
//        let appDelegate = UIApplication.shared.delegate as! AppDelegate
//        appDelegate.setUpAppearance()
    }
}
