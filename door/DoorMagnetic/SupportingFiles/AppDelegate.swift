//
//  AppDelegate.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/27.
//

import UIKit
import IQKeyboardManagerSwift
import GoogleSignIn
import FBSDKCoreKit

// https://github.com/WenchaoD/FSPagerView#banner
@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?


    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
          
        ApplicationDelegate.shared.application( application, didFinishLaunchingWithOptions: launchOptions )

        //FBSDKSettings.appID = ""
        /// 三方库注册
        registerOpenLib(application, launchOptions: launchOptions)
        
        setWindow()

        setUpAppearance()
        
        return true
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        DMAudioPlayer.shared.destroyPlayer()
    }
    
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        if SITGoogle.shared.handleUrl(app: app, url: url, options: options) {
            return true
        }
        if SITFacebook().handleUrl(app: app, url: url, options: options) {
            return true
        }
        return false
    }
    
    func application(_ application: UIApplication, open url: URL, sourceApplication: String?, annotation: Any) -> Bool {
        return GIDSignIn.sharedInstance.handle(url)
    }

}

extension AppDelegate {
    
    func setWindow() {
        window = UIWindow.init(frame: UIScreen.main.bounds)
        window!.backgroundColor = UIColor.white
        let isLogin = DMAccountManager.shared.isLogin()
        let login = NavigationController.init(rootViewController: DMLoginController())
        window!.rootViewController = isLogin ? TabBarController() : login
        window!.makeKeyAndVisible()
    }
    
    func setUpAppearance() {
        // 解决ios12 pop时tabbar的闪烁问题
        UITabBar.appearance().isTranslucent = false
        if #available(iOS 15.0, *) {
            let appearance = UITabBarAppearance()
            //appearance.backgroundColor = .white
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
        if #available(iOS 13.0, *) {
            let navibarAppearance = UINavigationBarAppearance()
            navibarAppearance.configureWithOpaqueBackground()
            navibarAppearance.backgroundColor = DMB4C8D6
            //透明后去掉导航栏底部的黑色边框
            navibarAppearance.shadowImage = UIImage()
            navibarAppearance.shadowColor = UIColor.clear
            //设置字体的颜色和大小
            navibarAppearance.titleTextAttributes = [
                .foregroundColor:UIColor.white,
                .font:UIFont.monospacedSystemFont(ofSize: 24, weight: .bold)
            ]
            UINavigationBar.appearance().standardAppearance = navibarAppearance
            UINavigationBar.appearance().compactAppearance = navibarAppearance
            UINavigationBar.appearance().scrollEdgeAppearance = navibarAppearance
        } else {
            UINavigationBar.appearance().backgroundColor = DMB4C8D6
            UINavigationBar.appearance().barTintColor = DMB4C8D6
            UINavigationBar.appearance().titleTextAttributes = [
                .foregroundColor:UIColor.white,
                .font:UIFont.boldSystemFont(ofSize: 24)
            ]
        }        
        UIBarButtonItem.appearance().tintColor = DM5390BC
    }
    func registerOpenLib(_ application: UIApplication, launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        /// 设置键盘
        setupKeyboard()
        /// 阿拉伯适配
        arabianAdaptation()
        
        //当应用启动时，调用 restorePreviousSignInWithCallback 来尝试恢复已使用 Google 登录的用户的登录状态。这样做可以确保用户无需在每次打开您的应用时都进行登录（除非用户已退出帐号）
        GIDSignIn.sharedInstance.restorePreviousSignIn { user, error in
          if error != nil || user == nil {
            // Show the app's signed-out state.
          } else {
            // Show the app's signed-in state.
          }
        }
        
//        FirebaseApp.configure()

        //替换Bundle.main为自定义的MyBundle
//        object_setClass(Foundation.Bundle.main, MyBundle.self)
//        DMLangManager.shared.language = .English
//        if let lan = DMLangManager.currentLanguage() {
//            DMLangManager.shared.language = lan
//        }
    }
    private func setupKeyboard() {
        IQKeyboardManager.shared.enable = true
        IQKeyboardManager.shared.enableAutoToolbar = false
        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        IQKeyboardManager.shared.keyboardDistanceFromTextField = 40
    }
    private func arabianAdaptation() {
        if isArabian() == false {
            return
        }
        UIView.appearance().semanticContentAttribute = .forceRightToLeft
        UISearchBar.appearance().semanticContentAttribute = .forceRightToLeft
        UINavigationBar.appearance().semanticContentAttribute = .forceRightToLeft
    }
}
