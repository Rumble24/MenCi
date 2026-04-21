//
//  SITFacebook.swift
//  StarLive
//
//  Created by 王立朋 on 2021/2/18.
//

import Foundation
import FBSDKLoginKit

class SITFacebook: SITLoginProvider {
    func handleUrl(app: UIApplication,
                   url: URL,
                options: [UIApplication.OpenURLOptionsKey :Any]) -> Bool {
        return (ApplicationDelegate.shared.application(app,
                                                       open: url,
                                          sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String,
                                                 annotation: options[UIApplication.OpenURLOptionsKey.annotation]))
                           
    }
    
    func login(_ viewController: UIViewController, _ callback: @escaping SITAuthCallback) {
        let loginManager: LoginManager = LoginManager()
        loginManager.logOut()
        loginManager.logIn(permissions: ["public_profile"], from: viewController) { (result, error) in
            guard let res = result else {
                return
            }
            if error != nil {
                print("Login SITFacebook Process error")
                callback(nil, error as NSError?)
            } else if res.isCancelled {
                print("Login SITFacebook Cancelled")
                callback(nil, error as NSError?)
            } else {
                let aUser = SITAuthUser()
                aUser.userID = res.token?.userID
                aUser.accessToken = res.token?.tokenString
                callback(aUser, nil)
            }
        }
    }
}
