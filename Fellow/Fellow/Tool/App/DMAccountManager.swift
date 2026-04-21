//
//  DMAccountManager.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/30.
//

import Foundation

class DMAccountManager: NSObject {
    /// 是否正在登录
    var isLoging = false
    var user: DMUserModel?
    
    static let shared = DMAccountManager()
    
    var token: String? {
        didSet {
            guard let token = token else {
                return
            }
            UserDefaults.standard.set(token, forKey: "DMAccountToken")
            getUserInfo()
        }
    }
    
    /// 当前是否登录（游客为未登录）
    func isLogin() -> Bool {
        if !isBlank(str: token) {
            return true
        }
        guard let token = UserDefaults.standard.string(forKey: "DMAccountToken") else {
            return false
        }
        self.token = token
        return true
    }
    
    /// 当前是否登录（游客为未登录）
    func clearLoginData() {
        UserDefaults.standard.removeObject(forKey: "DMAccountToken")
    }
    
    func getUserInfo() {
//        DMNetManager.shared.get(getInfo, params: nil) { data in
//            if let model = DMUserInfoModel.deserialize(from: data) {
//                if model.success == true {
//                    self.user = model.user
//                    NotificationCenter.default.post(name: Notification.Name(kUserDataUpdate), object: nil,userInfo: nil)
//                }
//            }
//        } failure: { error in
//            
//        }
    }
}



