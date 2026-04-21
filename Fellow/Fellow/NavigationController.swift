//
//  NavigationController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/27.
//

import UIKit

class NavigationController: UINavigationController {

    override func viewDidLoad() {
        super.viewDidLoad()

        if #available(iOS 13.0, *) {
            let appea1 = UINavigationBarAppearance()
            appea1.configureWithOpaqueBackground()
            appea1.backgroundColor = .white
            self.navigationBar.scrollEdgeAppearance = appea1
        } else {
            
        }
        
        //处理右滑返回手势
        let selector = NSSelectorFromString("interactivePopGestureRecognizer")
        if self.responds(to: selector){
            self.interactivePopGestureRecognizer?.delegate = self
            self.delegate  = self
        }
    }

    override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        if self.children.count > 0 {
            viewController.hidesBottomBarWhenPushed = true
        }
        //处理右滑返回手势
        let selector = NSSelectorFromString("interactivePopGestureRecognizer")
        if self.responds(to: selector){
            self.interactivePopGestureRecognizer?.isEnabled = false
        }
        super.pushViewController(viewController, animated: animated)
    }
}

extension NavigationController:UINavigationControllerDelegate,UIGestureRecognizerDelegate{
    //处理右滑返回手势
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        return true
    }
    //DZBaseViewController为项目中所有UIViewController的子类，也就是目前项目中所有的UIViewController都是用的DZBaseViewController，DZBaseViewController里可以添加一些基础属性，比如：    ///是否能右滑返回    var isCanGestureBack:Bool = true

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        let selector = NSSelectorFromString("interactivePopGestureRecognizer")
        let currentvc = self.topViewController
        if self.responds(to: selector){
            if gestureRecognizer == self.interactivePopGestureRecognizer{
                if self.viewControllers.count == 1{
                    return false
                } else {
                    return true
                }
            }
        }
        
        return false
    }
    
    public func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) {
        let selector = NSSelectorFromString("interactivePopGestureRecognizer")
        if self.responds(to: selector){
            self.interactivePopGestureRecognizer?.isEnabled = true;
        }
    }
    
}
