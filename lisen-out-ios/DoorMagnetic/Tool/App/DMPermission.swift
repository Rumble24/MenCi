//
//  DMPermission.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/17.
//

import UIKit
import CoreLocation
import SystemConfiguration.CaptiveNetwork

class DMPermission: NSObject {
    /// 定位权限
    static func showAddressAlert() {
        let title = "获取wifi需要定位权限"
        let cancle = "comm_no".localized
        let ok = "comm_yes".localized
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        let action = UIAlertAction(title: cancle, style: .default) { (action) in
        }
        alert.addAction(action)
        let action1 = UIAlertAction(title: ok, style: .default) { (action) in
            // 跳转到开启定位服务页面
            guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
            if(UIApplication.shared.canOpenURL(url)) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
        alert.addAction(action1)
    }
    
    static func getWiFiName() -> String? {
        guard let unwrappedCFArrayInterfaces = CNCopySupportedInterfaces() else {
            return nil
        }
        guard let swiftInterfaces = (unwrappedCFArrayInterfaces as NSArray) as? [String] else {
            return nil
        }
        var wifiName: String?
        for interface in swiftInterfaces {
            guard let unwrappedCFDictionaryForInterface = CNCopyCurrentNetworkInfo(interface as CFString) else {
                return nil
            }
            guard let SSIDDict = (unwrappedCFDictionaryForInterface as NSDictionary) as? [String: AnyObject] else {
                return nil
            }
            wifiName = (SSIDDict["SSID"] as? String)
        }
        return wifiName
    }
}
