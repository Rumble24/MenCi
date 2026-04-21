//
//  AppDelegate.swift
//  Fellow
//
//  Created by jingwei on 2024/3/4.
//

import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        setWindow()
        return true
    }

}

extension AppDelegate {
    func setWindow() {
        window = UIWindow.init(frame: UIScreen.main.bounds)
        window!.backgroundColor = UIColor.white
        window!.rootViewController = ViewController()
//        let isLogin = DMAccountManager.shared.isLogin()
//        let login = NavigationController.init(rootViewController: DMLoginController())
//        window!.rootViewController = isLogin ? TabBarController() : login
        window!.makeKeyAndVisible()
    }
}
