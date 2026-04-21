//
//  SITApple.swift
//  StarLive
//
//  Created by 王立朋 on 2021/2/18.
//

import Foundation
import AuthenticationServices

public class SITAuthUser: NSObject {
    // 上传这个
    var userID: String?
    var accessToken: String?
    
    var email: String?
    var nickName: String?
    var givenName: String?
    var familyName: String?
    var name: String?
}


public typealias SITAuthCallback = (SITAuthUser?, NSError?) -> Void
public typealias SITLoginCallback = (Any?, NSError?) -> Void

public protocol SITLoginProvider {
    func login(_ viewController: UIViewController, _ callback: @escaping SITAuthCallback)
    
    func handleUrl(app: UIApplication,
                   url: URL,
               options: [UIApplication.OpenURLOptionsKey :Any]) -> Bool
}

class SITApple: NSObject, SITLoginProvider {
    static let shared: SITApple = {
        let instance = SITApple()
        return instance
    }()
    
    var callback: SITAuthCallback!
    var viewController: UIViewController!

    func handleUrl(app: UIApplication,
                   url: URL,
                options: [UIApplication.OpenURLOptionsKey :Any]) -> Bool {
        return false
    }
    
    func login(_ viewController: UIViewController, _ callback: @escaping SITAuthCallback) {
        self.callback = callback
        self.viewController = viewController

        if #available(iOS 13.0, *) {
            let appleIDProvider = ASAuthorizationAppleIDProvider()
            let request = appleIDProvider.createRequest()
            request.requestedScopes = [.fullName, .email]
               
            let authorizationController = ASAuthorizationController(authorizationRequests: [request])
            authorizationController.delegate = self
            authorizationController.presentationContextProvider = self
            authorizationController.performRequests()
        }
    }
}

// Apple Sign in callback
@available(iOS 13.0, *)
extension SITApple : ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {      print("Login SITApple error:\(error.localizedDescription)")
        callback(nil, error as NSError)
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            if let identityTokenData = appleIDCredential.identityToken,
                let identityTokenString = String(data: identityTokenData, encoding: .utf8) {
                let given_name = appleIDCredential.fullName?.givenName ?? ""
                let family_name = appleIDCredential.fullName?.familyName ?? ""
                let full_name = given_name + " " + family_name
                let nick_name = appleIDCredential.fullName?.nickname ?? ""
                let name = nick_name.count > 0 ? nick_name : full_name
                let aUser = SITAuthUser()
                aUser.accessToken = identityTokenString
                aUser.userID = appleIDCredential.user
                aUser.email = appleIDCredential.email ?? ""
                aUser.nickName = nick_name
                aUser.givenName = given_name
                aUser.familyName = family_name
                aUser.name = name
                callback(aUser, nil)
            }
        }
    }
}

@available(iOS 13.0, *)
extension SITApple : ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return self.viewController.view.window!
    }
}
