//
//  SITGoogle.swift
//  StarLive
//
//  Created by 王立朋 on 2021/2/18.
// https://blog.csdn.net/ochenmengo/article/details/129101219
// https://www.jianshu.com/p/1e40ec43c4ba

import Foundation
import GoogleSignIn

class SITGoogle: NSObject, SITLoginProvider {
    static let shared: SITGoogle = {
        let instance = SITGoogle()
        return instance
    }()
        
    func handleUrl(app: UIApplication,
                   url: URL,
                options: [UIApplication.OpenURLOptionsKey :Any]) -> Bool {
        return GIDSignIn.sharedInstance.handle(url)
    }
    
    func login(_ viewController: UIViewController, _ callback: @escaping SITAuthCallback) {
        GIDSignIn.sharedInstance.signOut()
        GIDSignIn.sharedInstance.signIn(withPresenting: viewController) { signInResult, error in
            guard let user = signInResult?.user else {
                return
            }
            let aUser = SITAuthUser()
            aUser.userID = user.userID
            aUser.accessToken = user.idToken?.tokenString
            
            aUser.email = user.profile?.email

            aUser.name = user.profile?.name
            aUser.givenName = user.profile?.givenName
            aUser.familyName = user.profile?.familyName

            let profilePicUrl = user.profile?.imageURL(withDimension: 320)
            
            callback(aUser, nil)
        }
    }
}
