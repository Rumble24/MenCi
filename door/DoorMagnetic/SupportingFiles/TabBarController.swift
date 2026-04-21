//
//  TabBarController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/27.
//

import UIKit

class TabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()

        self.addChildControllers()
    }
    
    private lazy var bgImage = UIImageView(loacalImageStr: "bg_bottom_hallo")
    private lazy var bgView = UIView(bgColor: .black)
    
    func addChildControllers() {
        setupChildViewController(viewController: MainController(),
                                 image: "shouye",
                                 title: "tabbar_menci".localized)
        setupChildViewController(viewController: SceneController(),
                                 image: "qingjing",
                                 title: "tabbar_scene".localized)
        setupChildViewController(viewController: VoiceController(),
                                 image: "yuyin",
                                 title: "tabbar_yuyin".localized)
        setupChildViewController(viewController: MeController(),
                                 image: "wode",
                                 title: "tabbar_tongyong".localized)
        
        tabBar.tintColor = DM5390BC
        //tabBar.unselectedItemTintColor = .red
    }
    
    private func setupChildViewController(viewController: UIViewController, image: String, title: String) {
        
        let navVC = NavigationController.init(rootViewController: viewController)
        
        //navVC.tabBarItem.title = title
        navVC.tabBarItem.image = UIImage(named: image + "_normal")?.withRenderingMode(UIImage.RenderingMode.alwaysOriginal)
        navVC.tabBarItem.selectedImage = UIImage(named: image + "_selected")?.withRenderingMode(UIImage.RenderingMode.alwaysOriginal)
        
        // 修改标题和图片间距
//        if kAdaptTabHeight > 0 {
//            navVC.tabBarItem.titlePositionAdjustment = UIOffset.init(horizontal: 0, vertical: 1)
//        }
        navVC.tabBarItem.imageInsets = UIEdgeInsets(top: 6, left: 0, bottom: -6, right: 0)

//        if #available(iOS 13.0, *) {}
//        else {
//        }
        self.addChild(navVC)
    }

}
